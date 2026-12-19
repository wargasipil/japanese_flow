package com.wargasipil.japanese_flow

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import com.wargasipil.japanese_flow.widget.WidgetChannel
import com.wargasipil.japanese_flow.widget.WidgetIntents
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** The home-screen widgets: pool files, pinning, and taps that open a kana. */
    private var widgets: WidgetChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        widgets = WidgetChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        // The lock-screen kana: Flutter draws the cards to PNGs, the service
        // shows them. See lib/lock/lock_channel.dart for the Dart side.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LockKana.CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "cardsFolder" -> result.success(LockKana.baseDir(this).absolutePath)
                    "start" -> {
                        LockKana.setEnabled(this, true)
                        LockKanaService.start(this)
                        result.success(true)
                    }
                    "stop" -> {
                        LockKana.setEnabled(this, false)
                        stopService(Intent(this, LockKanaService::class.java))
                        result.success(null)
                    }
                    "isRunning" -> result.success(LockKanaService.running)
                    "setTarget" -> {
                        LockKana.setTarget(this, call.arguments as? String ?: LockKana.TARGET_LOCK)
                        result.success(null)
                    }
                    "openBatterySettings" -> result.success(openBatterySettings())
                    "openAppSettings" -> result.success(openAppSettings())
                    else -> result.notImplemented()
                }
            }
    }

    /** A widget tap while the app runs: Flutter opens that kana's sheet. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val link = WidgetIntents.link(intent) ?: return
        WidgetIntents.clearLink(intent)
        widgets?.sendLink(link)
    }

    /** Asks to run without battery limits, or opens the list when already allowed. */
    private fun openBatterySettings(): Boolean {
        val power = getSystemService(PowerManager::class.java)
        val intent = if (power?.isIgnoringBatteryOptimizations(packageName) == false) {
            Intent(
                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                Uri.parse("package:$packageName"),
            )
        } else {
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        }
        return launch(intent)
    }

    /** The app's page in Settings, where Oppo keeps "Battery usage". */
    private fun openAppSettings(): Boolean = launch(
        Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:$packageName"),
        ),
    )

    private fun launch(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (e: ActivityNotFoundException) {
        false
    } catch (e: SecurityException) {
        false
    }
}
