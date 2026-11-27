package com.example.flutter_native_learning.native

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import com.example.flutter_native_learning.models.SensorInfo

class SensorService(private val context: Context) {

    private val sensorManager: SensorManager
        get() = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager

    private var accelerometerListener: SensorEventListener? = null
    private var tiltListener: SensorEventListener? = null

    fun startAccelerometer(
        onUpdate: (SensorInfo) -> Unit,
        onError: (String, String) -> Unit
    ) {
        stopAccelerometer()
        val sensor = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        if (sensor == null) {
            onError("SENSOR_UNAVAILABLE", "Accelerometer sensor is not available on this device.")
            return
        }

        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                onUpdate(
                    SensorInfo(
                        x = event.values[0].toDouble(),
                        y = event.values[1].toDouble(),
                        z = event.values[2].toDouble(),
                        timestamp = System.currentTimeMillis()
                    )
                )
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }

        accelerometerListener = listener
        sensorManager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_UI)
    }

    fun stopAccelerometer() {
        accelerometerListener?.let { sensorManager.unregisterListener(it) }
        accelerometerListener = null
    }

    fun startTilt(onUpdate: (Double) -> Unit) {
        stopTilt()
        val sensor = sensorManager.getDefaultSensor(Sensor.TYPE_GRAVITY)
            ?: sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
            ?: return

        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                val ax = event.values[0]
                val tilt = (ax / 9.81).coerceIn(-1.0, 1.0)
                onUpdate(tilt)
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }

        tiltListener = listener
        sensorManager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_GAME)
    }

    fun stopTilt() {
        tiltListener?.let { sensorManager.unregisterListener(it) }
        tiltListener = null
    }

    fun stopAll() {
        stopAccelerometer()
        stopTilt()
    }
}
