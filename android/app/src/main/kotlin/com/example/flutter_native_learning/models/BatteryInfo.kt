package com.example.flutter_native_learning.models

data class BatteryInfo(
    val level: Int,
    val status: String,
    val chargingType: String,
    val health: String,
    val temperature: String,
    val voltage: String,
    val batteryCapacity: String,
    val realCapacity: String,
    val cycles: String,
    val timeLabel: String,
    val timeEstimate: String
) {
    fun toMap(): Map<String, Any> = mapOf(
        "level" to level,
        "status" to status,
        "chargingType" to chargingType,
        "health" to health,
        "temperature" to temperature,
        "voltage" to voltage,
        "batteryCapacity" to batteryCapacity,
        "realCapacity" to realCapacity,
        "cycles" to cycles,
        "timeLabel" to timeLabel,
        "timeEstimate" to timeEstimate
    )
}
