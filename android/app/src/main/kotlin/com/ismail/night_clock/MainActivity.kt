package com.ismail.night_clock

import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val supported = Build.MANUFACTURER.equals("samsung", true) && Build.MODEL == "SM-T510"
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "night_clock/motion")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "supported" -> result.success(supported)
                    "rssi" -> result.success(
                        if (supported && Calendar.getInstance().get(Calendar.HOUR_OF_DAY) < 6)
                            runCatching { signal() }.getOrNull() else null
                    )
                    else -> result.notImplemented()
                }
            }
    }

    // The mounted Tab A runs Android 10. Only read the connected link.
    @Suppress("DEPRECATION")
    private fun signal(): Int? {
        val manager = getSystemService(ConnectivityManager::class.java)
        val network = manager.activeNetwork ?: return null
        val caps = manager.getNetworkCapabilities(network) ?: return null
        if (!caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) return null
        return applicationContext.getSystemService(WifiManager::class.java).connectionInfo?.rssi
    }
}
