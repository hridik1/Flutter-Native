package com.example.flutter_native_learning.channels

import android.content.Context
import com.example.flutter_native_learning.native.BatteryManagerService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class BatteryChannel(
    context: Context,
    private val batteryService: BatteryManagerService = BatteryManagerService(context)
) {
    companion object {
        const val METHOD_CHANNEL_NAME = "com.example.app/battery"
        const val EVENT_CHANNEL_NAME = "com.example.app/battery_stream"
    }

    private var isRegistered = false
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null

    fun register(flutterEngine: FlutterEngine) {
        if (isRegistered) return
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        methodChannel = MethodChannel(messenger, METHOD_CHANNEL_NAME).apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "getBatteryLevel" -> result.success(batteryService.getBatteryLevel())
                        "getBatteryInfo" -> result.success(batteryService.getCurrentBatteryInfo().toMap())
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error(
                        "BATTERY_ERROR",
                        e.message ?: "Failed to read battery information",
                        null
                    )
                }
            }
        }

        eventChannel = EventChannel(messenger, EVENT_CHANNEL_NAME).apply {
            setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    batteryService.startListening { info ->
                        events?.success(info.toMap())
                    }
                }

                override fun onCancel(arguments: Any?) {
                    batteryService.stopListening()
                }
            })
        }

        isRegistered = true
    }

    fun dispose() {
        batteryService.stopListening()
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        methodChannel = null
        eventChannel = null
        isRegistered = false
    }
}
