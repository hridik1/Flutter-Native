package com.example.flutter_native_learning.channels

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import com.example.flutter_native_learning.native.FlashlightService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class FlashlightChannel(
    private val activity: Activity,
    private val flashlightService: FlashlightService = FlashlightService(activity)
) {
    companion object {
        const val METHOD_CHANNEL_NAME = "com.example.app/flashlight"
        const val CAMERA_PERMISSION_REQUEST_CODE = 2001
    }

    private var isRegistered = false
    private var methodChannel: MethodChannel? = null
    private var pendingDesiredState: Boolean? = null
    private var pendingResult: MethodChannel.Result? = null

    fun register(flutterEngine: FlutterEngine) {
        if (isRegistered) return
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        methodChannel = MethodChannel(messenger, METHOD_CHANNEL_NAME).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "isAvailable" -> result.success(flashlightService.isAvailable())
                    "turnOn" -> handleTorchRequest(true, result)
                    "turnOff" -> handleTorchRequest(false, result)
                    else -> result.notImplemented()
                }
            }
        }

        isRegistered = true
    }

    private fun handleTorchRequest(enable: Boolean, result: MethodChannel.Result) {
        if (!flashlightService.hasCameraPermission()) {
            pendingDesiredState = enable
            pendingResult = result
            ActivityCompat.requestPermissions(
                activity,
                arrayOf(Manifest.permission.CAMERA),
                CAMERA_PERMISSION_REQUEST_CODE
            )
            return
        }
        executeTorchChange(enable, result)
    }

    private fun executeTorchChange(enable: Boolean, result: MethodChannel.Result) {
        when (val response = flashlightService.setFlashlight(enable)) {
            is FlashlightService.FlashlightResult.Success -> result.success(response.isOn)
            is FlashlightService.FlashlightResult.Error ->
                result.error(response.code, response.message, null)
        }
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        grantResults: IntArray
    ): Boolean {
        if (requestCode != CAMERA_PERMISSION_REQUEST_CODE) return false

        val result = pendingResult
        val desiredState = pendingDesiredState
        pendingResult = null
        pendingDesiredState = null

        if (result == null || desiredState == null) return true

        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        if (granted) {
            executeTorchChange(desiredState, result)
        } else {
            result.error(
                "PERMISSION_DENIED",
                "Camera permission was denied by the user.",
                null
            )
        }
        return true
    }

    fun dispose() {
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        pendingResult = null
        pendingDesiredState = null
        isRegistered = false
    }
}
