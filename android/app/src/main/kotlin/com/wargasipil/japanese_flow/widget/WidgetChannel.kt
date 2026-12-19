package com.wargasipil.japanese_flow.widget

import android.app.Activity
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The widgets' side of `com.wargasipil.japanese_flow/widgets` (Dart:
 * lib/home_widgets/home_widget_channel.dart). Used by MainActivity and by
 * WidgetConfigActivity; [onConfigDone]/[onConfigCancel] are the config
 * screen's.
 */
class WidgetChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
    private val onConfigDone: ((Int) -> Unit)? = null,
    private val onConfigCancel: (() -> Unit)? = null,
) {
    companion object {
        const val NAME = "com.wargasipil.japanese_flow/widgets"
    }

    private val channel = MethodChannel(messenger, NAME)

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "folder" -> result.success(WidgetFiles.dir(activity).apply { mkdirs() }.absolutePath)
                "refresh" -> {
                    val ids = (call.arguments as? List<*>)?.mapNotNull { (it as? Number)?.toInt() }
                    KanaWidgets.refresh(activity, ids)
                    result.success(null)
                }
                "counts" -> result.success(KanaWidgets.counts(activity))
                "pin" -> result.success(
                    pin(call.argument<String>("kind") ?: "", call.argument<String>("pending") ?: ""),
                )
                "initialLink" -> {
                    val link = WidgetIntents.link(activity.intent)
                    WidgetIntents.clearLink(activity.intent)
                    result.success(link)
                }
                "configDone" -> {
                    val id = (call.arguments as? Number)?.toInt() ?: AppWidgetManager.INVALID_APPWIDGET_ID
                    KanaWidgets.refresh(activity, listOf(id))
                    result.success(null)
                    onConfigDone?.invoke(id)
                }
                "configCancel" -> {
                    result.success(null)
                    onConfigCancel?.invoke()
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Flutter opens this kana's sheet (a widget tap while the app runs). */
    fun sendLink(link: Map<String, Any>) = channel.invokeMethod("openKana", link)

    /**
     * Asks the launcher to pin a widget of [kind]. When it is added,
     * [WidgetPinReceiver] makes [pending] (the pool file Flutter prepared)
     * the new widget's file. False when the launcher can't pin.
     */
    private fun pin(kind: String, pending: String): Boolean {
        if (Build.VERSION.SDK_INT < 26) return false
        val manager = activity.getSystemService(AppWidgetManager::class.java) ?: return false
        val component = KanaWidgets.component(activity, kind) ?: return false
        if (!manager.isRequestPinAppWidgetSupported) return false
        // Mutable: Android adds the new widget's id to this intent.
        val mutable = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
        val callback = PendingIntent.getBroadcast(
            activity,
            pending.hashCode(),
            Intent(activity, WidgetPinReceiver::class.java)
                .putExtra(WidgetPinReceiver.EXTRA_PENDING, pending),
            PendingIntent.FLAG_UPDATE_CURRENT or mutable,
        )
        return try {
            manager.requestPinAppWidget(component, null, callback)
        } catch (e: IllegalStateException) {
            false
        }
    }
}
