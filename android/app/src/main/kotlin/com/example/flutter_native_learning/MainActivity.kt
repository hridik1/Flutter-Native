package com.example.flutter_native_learning

import com.example.flutter_native_learning.channels.ApiChannel
import com.example.flutter_native_learning.channels.BatteryChannel
import com.example.flutter_native_learning.channels.FlashlightChannel
import com.example.flutter_native_learning.channels.LocationChannel
import com.example.flutter_native_learning.channels.SensorChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private lateinit var batteryChannel: BatteryChannel
    private lateinit var flashlightChannel: FlashlightChannel
    private lateinit var locationChannel: LocationChannel
    private lateinit var sensorChannel: SensorChannel
    private lateinit var apiChannel: ApiChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        batteryChannel = BatteryChannel(this).also { it.register(flutterEngine) }
        flashlightChannel = FlashlightChannel(this).also { it.register(flutterEngine) }
        locationChannel = LocationChannel(this).also { it.register(flutterEngine) }
        sensorChannel = SensorChannel(this).also { it.register(flutterEngine) }
        apiChannel = ApiChannel(this).also { it.register(flutterEngine) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        if (::batteryChannel.isInitialized) batteryChannel.dispose()
        if (::flashlightChannel.isInitialized) flashlightChannel.dispose()
        if (::locationChannel.isInitialized) locationChannel.dispose()
        if (::sensorChannel.isInitialized) sensorChannel.dispose()
        if (::apiChannel.isInitialized) apiChannel.dispose()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        if (::flashlightChannel.isInitialized &&
            flashlightChannel.onRequestPermissionsResult(requestCode, grantResults)
        ) {
            return
        }
        if (::locationChannel.isInitialized &&
            locationChannel.onRequestPermissionsResult(requestCode, grantResults)
        ) {
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }
}
