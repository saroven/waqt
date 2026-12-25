package com.waqt.app.waqt

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val REQ_LOCATION = 4107
    }

    private var pendingLocationResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.waqt.app/widget"
        ).setMethodCallHandler { call, result ->
            if (call.method == "updateWidget") {
                val raw = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
                val stringMap = raw.entries.associate { (k, v) ->
                    k.toString() to (v?.toString() ?: "")
                }
                WaqtWidgetProvider.saveAndRefresh(this, stringMap)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.waqt.app/location"
        ).setMethodCallHandler { call, result ->
            if (call.method == "getCurrentLocation") {
                handleGetLocation(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun hasLocationPermission(): Boolean {
        val coarse = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val fine = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return coarse || fine
    }

    private fun handleGetLocation(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            pendingLocationResult = result
            ActivityCompat.requestPermissions(
                this,
                arrayOf(
                    Manifest.permission.ACCESS_COARSE_LOCATION,
                    Manifest.permission.ACCESS_FINE_LOCATION
                ),
                REQ_LOCATION
            )
            return
        }
        fetchLocation(result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_LOCATION) {
            val cb = pendingLocationResult ?: return
            pendingLocationResult = null
            if (hasLocationPermission()) {
                fetchLocation(cb)
            } else {
                cb.error("permission_denied", "Location permission denied", null)
            }
        }
    }

    @SuppressLint("MissingPermission")
    private fun fetchLocation(result: MethodChannel.Result) {
        val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val providers = listOf(
            LocationManager.NETWORK_PROVIDER,
            LocationManager.GPS_PROVIDER,
            LocationManager.PASSIVE_PROVIDER
        )

        var bestLast: Location? = null
        for (p in providers) {
            try {
                if (!manager.isProviderEnabled(p)) continue
                val loc = manager.getLastKnownLocation(p) ?: continue
                if (bestLast == null || loc.time > bestLast.time) {
                    bestLast = loc
                }
            } catch (_: Exception) {
            }
        }

        val nowMs = System.currentTimeMillis()
        if (bestLast != null && (nowMs - bestLast.time) < 30 * 60 * 1000L) {
            result.success(mapOf("lat" to bestLast.latitude, "lon" to bestLast.longitude))
            return
        }

        val activeProvider = when {
            manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) ->
                LocationManager.NETWORK_PROVIDER
            manager.isProviderEnabled(LocationManager.GPS_PROVIDER) ->
                LocationManager.GPS_PROVIDER
            else -> null
        }

        if (activeProvider == null) {
            if (bestLast != null) {
                result.success(mapOf("lat" to bestLast.latitude, "lon" to bestLast.longitude))
            } else {
                result.error("gps_disabled", "Location services are turned off", null)
            }
            return
        }

        var completed = false
        val handler = Handler(Looper.getMainLooper())
        val fallbackBest = bestLast

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            handler.postDelayed({
                if (!completed) {
                    completed = true
                    if (fallbackBest != null) {
                        result.success(
                            mapOf("lat" to fallbackBest.latitude, "lon" to fallbackBest.longitude)
                        )
                    } else {
                        result.error("timeout", "Could not get GPS fix", null)
                    }
                }
            }, 8000L)
            try {
                manager.getCurrentLocation(activeProvider, null, mainExecutor) { loc ->
                    if (completed) return@getCurrentLocation
                    completed = true
                    if (loc != null) {
                        result.success(mapOf("lat" to loc.latitude, "lon" to loc.longitude))
                    } else if (fallbackBest != null) {
                        result.success(
                            mapOf("lat" to fallbackBest.latitude, "lon" to fallbackBest.longitude)
                        )
                    } else {
                        result.error("unavailable", "Location unavailable", null)
                    }
                }
            } catch (e: Exception) {
                if (!completed) {
                    completed = true
                    result.error("error", e.message, null)
                }
            }
        } else {
            val listener = object : LocationListener {
                override fun onLocationChanged(loc: Location) {
                    if (completed) return
                    completed = true
                    try {
                        manager.removeUpdates(this)
                    } catch (_: Exception) {
                    }
                    result.success(mapOf("lat" to loc.latitude, "lon" to loc.longitude))
                }
                @Deprecated("Deprecated in Java")
                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
                override fun onProviderEnabled(provider: String) {}
                override fun onProviderDisabled(provider: String) {}
            }
            handler.postDelayed({
                if (!completed) {
                    completed = true
                    try {
                        manager.removeUpdates(listener)
                    } catch (_: Exception) {
                    }
                    if (fallbackBest != null) {
                        result.success(
                            mapOf("lat" to fallbackBest.latitude, "lon" to fallbackBest.longitude)
                        )
                    } else {
                        result.error("timeout", "Could not get GPS fix", null)
                    }
                }
            }, 8000L)
            try {
                manager.requestSingleUpdate(activeProvider, listener, Looper.getMainLooper())
            } catch (e: Exception) {
                if (!completed) {
                    completed = true
                    result.error("error", e.message, null)
                }
            }
        }
    }
}
