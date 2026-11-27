package com.example.flutter_native_learning.channels

import android.content.Context
import com.example.flutter_native_learning.native.SensorService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class SensorChannel(
    context: Context,
    private val sensorService: SensorService = SensorService(context)
) {
    companion object {
        const val ACCELEROMETER_CHANNEL_NAME = "com.example.app/sensor"
        const val TILT_CHANNEL_NAME = "com.example.app/tilt_stream"
    }

    private var isRegistered = false
    private var accelerometerChannel: EventChannel? = null
    private var tiltChannel: EventChannel? = null

    fun register(flutterEngine: FlutterEngine) {
        if (isRegistered) return
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        accelerometerChannel = EventChannel(messenger, ACCELEROMETER_CHANNEL_NAME).apply {
            setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorService.startAccelerometer(
                        onUpdate = { info -> events?.success(info.toMap()) },
                        onError = { code, message -> events?.error(code, message, null) }
                    )
                }

                override fun onCancel(arguments: Any?) {
                    sensorService.stopAccelerometer()
                }
            })
        }

        tiltChannel = EventChannel(messenger, TILT_CHANNEL_NAME).apply {
            setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorService.startTilt { tilt ->
                        events?.success(tilt)
                    }
                }

                override fun onCancel(arguments: Any?) {
                    sensorService.stopTilt()
                }
            })
        }

        isRegistered = true
    }

    fun dispose() {
        sensorService.stopAll()
        accelerometerChannel?.setStreamHandler(null)
        tiltChannel?.setStreamHandler(null)
        accelerometerChannel = null
        tiltChannel = null
        isRegistered = false
    }
}
