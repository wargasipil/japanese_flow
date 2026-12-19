package com.wargasipil.japanese_flow

import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import com.wargasipil.japanese_flow.widget.KanaWidgets
import com.wargasipil.japanese_flow.widget.WidgetChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * The kana-groups screen of a home-screen widget: when the widget is added
 * from the launcher, and from its long-press "Setelan" (Android 12+). It is
 * the Flutter app on the route `/widget-config?id=&kind=`, so it has the
 * app's theme and texts; Dart writes the widget's pool file, then says done.
 */
class WidgetConfigActivity : FlutterActivity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        widgetId = intent?.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        // Back or close before saving: the launcher drops a new widget.
        setResult(RESULT_CANCELED, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
        super.onCreate(savedInstanceState)
        if (KanaWidgets.kindOf(this, widgetId) == null) finish()
    }

    override fun getInitialRoute(): String {
        val id = intent?.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        return "/widget-config?id=$id&kind=${KanaWidgets.kindOf(this, id) ?: ""}"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        WidgetChannel(
            this,
            flutterEngine.dartExecutor.binaryMessenger,
            onConfigDone = { id ->
                setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id))
                finish()
            },
            onConfigCancel = { finish() },
        )
    }
}
