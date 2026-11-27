package com.example.flutter_native_learning.channels

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import com.example.flutter_native_learning.native.LocationService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class LocationChannel(
    private val activity: Activity,
    private val locationService: LocationService = LocationService(activity)
) {
    companion object {
        const val METHOD_CHANNEL_NAME = "com.example.app/location"
        const val EVENT_CHANNEL_NAME = "com.example.app/location_stream"
        const val LOCATION_PERMISSION_REQUEST_CODE = 2002
    }

    private var isRegistered = false
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var pendingMethodResult: MethodChannel.Result? = null
    private var pendingMethodName: String? = null

    fun register(flutterEngine: FlutterEngine) {
        if (isRegistered) return
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        methodChannel = MethodChannel(messenger, METHOD_CHANNEL_NAME).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestPermission" -> {
                        if (locationService.hasLocationPermission()) {
                            result.success(true)
                        } else {
                            requestPermission("requestPermission", result)
                        }
                    }

                    "getCurrentLocation" -> {
                        if (!locationService.hasLocationPermission()) {
                            requestPermission("getCurrentLocation", result)
                        } else {
                            fetchCurrentLocation(result)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
        }

        eventChannel = EventChannel(messenger, EVENT_CHANNEL_NAME).apply {
            setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    locationService.startLocationUpdates(
                        onUpdate = { info -> events?.success(info.toMap()) },
                        onError = { code, message -> events?.error(code, message, null) }
                    )
                }

                override fun onCancel(arguments: Any?) {
                    locationService.stopLocationUpdates()
                }
            })
        }

        isRegistered = true
    }

    private fun requestPermission(methodName: String, result: MethodChannel.Result) {
        pendingMethodName = methodName
        pendingMethodResult = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION
            ),
            LOCATION_PERMISSION_REQUEST_CODE
        )
    }

    private fun fetchCurrentLocation(result: MethodChannel.Result) {
        locationService.getCurrentLocation(
            onSuccess = { info -> result.success(info.toMap()) },
            onError = { code, message -> result.error(code, message, null) }
        )
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        grantResults: IntArray
    ): Boolean {
        if (requestCode != LOCATION_PERMISSION_REQUEST_CODE) return false

        val result = pendingMethodResult
        val method = pendingMethodName
        pendingMethodResult = null
        pendingMethodName = null

        if (result == null || method == null) return true

        val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
        if (method == "requestPermission") {
            result.success(granted)
        } else if (granted) {
            fetchCurrentLocation(result)
        } else {
            result.error("PERMISSION_DENIED", "Location permission denied by user.", null)
        }
        return true
    }

    fun dispose() {
        locationService.stopLocationUpdates()
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        methodChannel = null
        eventChannel = null
        pendingMethodResult = null
        pendingMethodName = null
        isRegistered = false
    }
}
