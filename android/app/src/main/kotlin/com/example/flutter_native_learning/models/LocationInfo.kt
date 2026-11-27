package com.example.flutter_native_learning.models

data class LocationInfo(
    val latitude: Double,
    val longitude: Double,
    val altitude: Double,
    val accuracy: Double,
    val speed: Double,
    val provider: String,
    val timestamp: Long
) {
    fun toMap(): Map<String, Any> = mapOf(
        "latitude" to latitude,
        "longitude" to longitude,
        "altitude" to altitude,
        "accuracy" to accuracy,
        "speed" to speed,
        "provider" to provider,
        "timestamp" to timestamp
    )
}
