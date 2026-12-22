package com.devilteo911.budgetti.budgetti

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var feel: FeelPlayer? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android fades its splash out over the app's first frames. The first of
        // them is the very same picture (LaunchCoin), already about to move: cut.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val player = FeelPlayer(this, window.decorView).also { feel = it }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "budgetti/feel")
            .setMethodCallHandler { call, result ->
                if (call.method == "play") {
                    player.play(
                        call.argument<Int>("feel") ?: 0,
                        call.argument<Boolean>("haptic") ?: true,
                        call.argument<Boolean>("sound") ?: true,
                        (call.argument<Double>("pitch") ?: 1.0).toFloat(),
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "budgetti/notifications")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isAccessEnabled" -> result.success(isAccessEnabled())
                    "openSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    }
                    // Budgetti's own page in the system settings, where the permission
                    // to notify is given back once it was refused for good.
                    "openAppNotificationSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        feel?.release()
        super.onDestroy()
    }

    private fun isAccessEnabled(): Boolean =
        NotificationManagerCompat.getEnabledListenerPackages(this).contains(packageName)
}
