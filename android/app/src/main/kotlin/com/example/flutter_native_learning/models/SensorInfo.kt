package com.example.flutter_native_learning.models

data class SensorInfo(
    val x: Double,
    val y: Double,
    val z: Double,
    val timestamp: Long
) {
    fun toMap(): Map<String, Any> = mapOf(
        "x" to x,
        "y" to y,
        "z" to z,
        "timestamp" to timestamp
    )
}
