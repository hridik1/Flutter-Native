package com.example.flutter_native_learning.native

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import com.example.flutter_native_learning.models.BatteryInfo
import java.io.File
import java.util.Locale
import kotlin.math.abs
import kotlin.math.roundToInt

class BatteryManagerService(private val context: Context) {

    private var activeReceiver: BroadcastReceiver? = null

    fun getBatteryLevel(): Int {
        val batteryManager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return batteryManager
            .getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
            .coerceIn(0, 100)
    }

    fun getCurrentBatteryInfo(): BatteryInfo {
        val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        return extractBatteryInfo(intent)
    }

    fun startListening(onUpdate: (BatteryInfo) -> Unit) {
        stopListening()
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(ctx: Context?, intent: Intent?) {
                onUpdate(extractBatteryInfo(intent))
            }
        }
        activeReceiver = receiver
        context.registerReceiver(receiver, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
    }

    fun stopListening() {
        activeReceiver?.let { receiver ->
            try {
                context.unregisterReceiver(receiver)
            } catch (_: IllegalArgumentException) {
            }
        }
        activeReceiver = null
    }

    private fun extractBatteryInfo(intent: Intent?): BatteryInfo {
        val batteryManager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val fallbackLevel = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)

        val rawLevel = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val level = if (rawLevel >= 0 && scale > 0) {
            (rawLevel * 100) / scale
        } else {
            fallbackLevel.coerceIn(0, 100)
        }

        val statusInt = intent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val plugged = intent?.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) ?: 0
        val isCharging = statusInt == BatteryManager.BATTERY_STATUS_CHARGING ||
            statusInt == BatteryManager.BATTERY_STATUS_FULL ||
            plugged != 0

        val status = if (isCharging) "Charging" else "Disconnected"

        val chargingType = when (plugged) {
            BatteryManager.BATTERY_PLUGGED_AC -> "AC"
            BatteryManager.BATTERY_PLUGGED_USB -> "USB"
            BatteryManager.BATTERY_PLUGGED_WIRELESS -> "Wireless"
            8 -> "Dock"
            else -> "None"
        }

        val healthInt = intent?.getIntExtra(
            BatteryManager.EXTRA_HEALTH,
            BatteryManager.BATTERY_HEALTH_UNKNOWN
        ) ?: BatteryManager.BATTERY_HEALTH_UNKNOWN
        val health = when (healthInt) {
            BatteryManager.BATTERY_HEALTH_GOOD -> "Good"
            BatteryManager.BATTERY_HEALTH_OVERHEAT -> "Overheat"
            BatteryManager.BATTERY_HEALTH_DEAD -> "Dead"
            BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "Over Voltage"
            BatteryManager.BATTERY_HEALTH_COLD -> "Cold"
            BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE -> "Failure"
            else -> "Unknown"
        }

        val tempTenths = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
            ?: Int.MIN_VALUE
        val temperature = if (tempTenths != Int.MIN_VALUE && tempTenths > -500) {
            String.format(Locale.US, "%.1f°C", tempTenths / 10.0)
        } else {
            "--"
        }

        val voltageMv = intent?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1) ?: -1
        val voltage = if (voltageMv > 0) {
            val volts = if (voltageMv > 100) voltageMv / 1000.0 else voltageMv.toDouble()
            String.format(Locale.US, "%.2f V", volts)
        } else {
            "--"
        }

        val chargeCounterUah = batteryManager.getIntProperty(
            BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER
        )
        val estimatedRealCapacityMah = if (chargeCounterUah > 0 && level > 0) {
            ((chargeCounterUah / 1000.0) * 100.0 / level).roundToInt()
        } else {
            null
        }

        val designCapacityMah = getDesignBatteryCapacityMah()
        val batteryCapacity = when {
            designCapacityMah != null -> "$designCapacityMah mAh"
            estimatedRealCapacityMah != null -> "$estimatedRealCapacityMah mAh"
            else -> "N/A"
        }

        val realCapacity = if (estimatedRealCapacityMah != null) {
            "$estimatedRealCapacityMah mAh"
        } else {
            "N/A"
        }

        val cycles = getBatteryCycleCount(intent)?.toString() ?: "N/A"

        val timeLabel = if (isCharging) "Time to full" else "Time to empty"
        val timeEstimate = computeTimeEstimate(
            batteryManager = batteryManager,
            isCharging = isCharging,
            statusInt = statusInt,
            level = level,
            chargeCounterUah = chargeCounterUah
        )

        return BatteryInfo(
            level = level,
            status = status,
            chargingType = chargingType,
            health = health,
            temperature = temperature,
            voltage = voltage,
            batteryCapacity = batteryCapacity,
            realCapacity = realCapacity,
            cycles = cycles,
            timeLabel = timeLabel,
            timeEstimate = timeEstimate
        )
    }

    private fun computeTimeEstimate(
        batteryManager: BatteryManager,
        isCharging: Boolean,
        statusInt: Int,
        level: Int,
        chargeCounterUah: Int
    ): String {
        if (isCharging) {
            if (statusInt == BatteryManager.BATTERY_STATUS_FULL || level >= 100) {
                return "Full"
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val remainingMs = batteryManager.computeChargeTimeRemaining()
                if (remainingMs > 0L) {
                    return formatDurationMillis(remainingMs)
                }
            }
            return "--"
        }

        if (chargeCounterUah > 0) {
            val avgCurrentUa = batteryManager.getIntProperty(
                BatteryManager.BATTERY_PROPERTY_CURRENT_AVERAGE
            )
            val nowCurrentUa = batteryManager.getIntProperty(
                BatteryManager.BATTERY_PROPERTY_CURRENT_NOW
            )
            val currentUa = when {
                abs(avgCurrentUa) in 1000..10_000_000 -> abs(avgCurrentUa)
                abs(nowCurrentUa) in 1000..10_000_000 -> abs(nowCurrentUa)
                else -> 0
            }
            if (currentUa > 0) {
                val hours = chargeCounterUah.toDouble() / currentUa.toDouble()
                if (hours in 0.05..200.0) {
                    return formatDurationMillis((hours * 3600_000.0).toLong())
                }
            }
        }
        return "--"
    }

    private fun getDesignBatteryCapacityMah(): Int? {
        try {
            val powerProfileClass = Class.forName("com.android.internal.os.PowerProfile")
            val powerProfile = powerProfileClass
                .getConstructor(Context::class.java)
                .newInstance(context)
            val capacity = powerProfileClass
                .getMethod("getBatteryCapacity")
                .invoke(powerProfile) as? Double
            if (capacity != null && capacity > 0) {
                return capacity.roundToInt()
            }
        } catch (_: Exception) {
        }
        return null
    }

    private fun getBatteryCycleCount(intent: Intent?): Int? {
        if (intent != null) {
            val extraCycles = intent.getIntExtra("android.os.extra.CYCLE_COUNT", -1)
            if (extraCycles >= 0) {
                return extraCycles
            }
        }
        try {
            val file = File("/sys/class/power_supply/battery/cycle_count")
            if (file.exists() && file.canRead()) {
                val parsed = file.readText().trim().toIntOrNull()
                if (parsed != null && parsed >= 0) {
                    return parsed
                }
            }
        } catch (_: Exception) {
        }
        return null
    }

    private fun formatDurationMillis(millis: Long): String {
        if (millis <= 0L) return "--"
        val totalMinutes = (millis / 60000L).toInt()
        val hours = totalMinutes / 60
        val minutes = totalMinutes % 60
        return if (hours > 0) "~ $hours h $minutes m" else "~ $minutes m"
    }
}
