package com.example.flutter_native_learning.native

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.Looper
import androidx.core.content.ContextCompat
import com.example.flutter_native_learning.models.LocationInfo

class LocationService(private val context: Context) {

    private var activeListener: LocationListener? = null
    private var activeCancellationSignal: CancellationSignal? = null

    private fun getLocationManager(): LocationManager =
        context.getSystemService(Context.LOCATION_SERVICE) as LocationManager

    fun hasLocationPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    @SuppressLint("MissingPermission")
    fun getCurrentLocation(
        onSuccess: (LocationInfo) -> Unit,
        onError: (String, String) -> Unit
    ) {
        if (!hasLocationPermission()) {
            onError("PERMISSION_DENIED", "Location permission is required.")
            return
        }

        val manager = getLocationManager()
        val provider = resolveBestProvider(manager)
        if (provider == null) {
            onError("LOCATION_DISABLED", "Location services (GPS/Network) are disabled.")
            return
        }

        val lastKnown = getBestLastKnownLocation(manager)
        if (lastKnown != null && (System.currentTimeMillis() - lastKnown.time) < 60_000L) {
            onSuccess(lastKnown.toLocationInfo())
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            activeCancellationSignal?.cancel()
            val signal = CancellationSignal()
            activeCancellationSignal = signal
            manager.getCurrentLocation(
                provider,
                signal,
                context.mainExecutor
            ) { location ->
                if (location != null) {
                    onSuccess(location.toLocationInfo())
                } else if (lastKnown != null) {
                    onSuccess(lastKnown.toLocationInfo())
                } else {
                    onError("LOCATION_UNAVAILABLE", "Unable to determine current location.")
                }
            }
        } else {
            if (lastKnown != null) {
                onSuccess(lastKnown.toLocationInfo())
            } else {
                val oneShotListener = object : LocationListener {
                    override fun onLocationChanged(location: Location) {
                        manager.removeUpdates(this)
                        onSuccess(location.toLocationInfo())
                    }

                    @Deprecated("Deprecated in Java")
                    override fun onStatusChanged(p: String?, status: Int, extras: Bundle?) {}
                }
                manager.requestLocationUpdates(
                    provider,
                    0L,
                    0f,
                    oneShotListener,
                    Looper.getMainLooper()
                )
            }
        }
    }

    @SuppressLint("MissingPermission")
    fun startLocationUpdates(
        minTimeMs: Long = 3000L,
        minDistanceM: Float = 2f,
        onUpdate: (LocationInfo) -> Unit,
        onError: (String, String) -> Unit
    ) {
        if (!hasLocationPermission()) {
            onError("PERMISSION_DENIED", "Location permission is required for live updates.")
            return
        }

        stopLocationUpdates()
        val manager = getLocationManager()

        val providers = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER
        ).filter { provider ->
            try {
                manager.isProviderEnabled(provider)
            } catch (_: Exception) {
                false
            }
        }

        if (providers.isEmpty()) {
            onError("LOCATION_DISABLED", "Please enable GPS or Network location services.")
            return
        }

        getBestLastKnownLocation(manager)?.let { onUpdate(it.toLocationInfo()) }

        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                onUpdate(location.toLocationInfo())
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }

        activeListener = listener
        providers.forEach { provider ->
            manager.requestLocationUpdates(
                provider,
                minTimeMs,
                minDistanceM,
                listener,
                Looper.getMainLooper()
            )
        }
    }

    fun stopLocationUpdates() {
        activeCancellationSignal?.cancel()
        activeCancellationSignal = null
        activeListener?.let { listener ->
            try {
                getLocationManager().removeUpdates(listener)
            } catch (_: Exception) {
            }
        }
        activeListener = null
    }

    private fun resolveBestProvider(manager: LocationManager): String? {
        return when {
            manager.isProviderEnabled(LocationManager.GPS_PROVIDER) ->
                LocationManager.GPS_PROVIDER
            manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) ->
                LocationManager.NETWORK_PROVIDER
            else -> null
        }
    }

    @SuppressLint("MissingPermission")
    private fun getBestLastKnownLocation(manager: LocationManager): Location? {
        val providers = manager.getProviders(true)
        var best: Location? = null
        for (provider in providers) {
            val candidate = manager.getLastKnownLocation(provider) ?: continue
            if (best == null || candidate.accuracy < best.accuracy) {
                best = candidate
            }
        }
        return best
    }

    private fun Location.toLocationInfo(): LocationInfo = LocationInfo(
        latitude = latitude,
        longitude = longitude,
        altitude = altitude,
        accuracy = accuracy.toDouble(),
        speed = speed.toDouble(),
        provider = provider ?: "unknown",
        timestamp = time
    )
}
