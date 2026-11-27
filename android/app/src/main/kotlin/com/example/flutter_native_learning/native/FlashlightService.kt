package com.example.flutter_native_learning.native

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import androidx.core.content.ContextCompat

class FlashlightService(private val context: Context) {

    sealed class FlashlightResult {
        data class Success(val isOn: Boolean) : FlashlightResult()
        data class Error(val code: String, val message: String) : FlashlightResult()
    }

    private fun getCameraManager(): CameraManager =
        context.getSystemService(Context.CAMERA_SERVICE) as CameraManager

    fun hasCameraPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.CAMERA
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun isAvailable(): Boolean {
        return try {
            findFlashCameraId() != null
        } catch (_: Exception) {
            false
        }
    }

    fun setFlashlight(enabled: Boolean): FlashlightResult {
        if (!hasCameraPermission()) {
            return FlashlightResult.Error(
                code = "PERMISSION_DENIED",
                message = "Camera permission is required to control the flashlight."
            )
        }

        return try {
            val cameraManager = getCameraManager()
            val cameraId = findFlashCameraId()
                ?: return FlashlightResult.Error(
                    code = "NO_FLASH",
                    message = "Flashlight hardware is not available on this device."
                )

            cameraManager.setTorchMode(cameraId, enabled)
            FlashlightResult.Success(enabled)
        } catch (e: CameraAccessException) {
            FlashlightResult.Error(
                code = "CAMERA_IN_USE",
                message = e.message ?: "Camera is unavailable or currently in use."
            )
        } catch (e: SecurityException) {
            FlashlightResult.Error(
                code = "PERMISSION_DENIED",
                message = e.message ?: "Camera permission denied."
            )
        } catch (e: Exception) {
            FlashlightResult.Error(
                code = "FLASH_ERROR",
                message = e.message ?: "Unexpected flashlight error."
            )
        }
    }

    private fun findFlashCameraId(): String? {
        val cameraManager = getCameraManager()
        return cameraManager.cameraIdList.firstOrNull { id ->
            val characteristics = cameraManager.getCameraCharacteristics(id)
            characteristics.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
        }
    }
}
