package com.wargasipil.japanese_flow.widget

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import java.io.File

/**
 * The pictures of the look-alike widgets. RemoteViews can't draw strokes,
 * so Flutter draws them ahead (`lib/home_widgets/mirip_widget_art.dart`)
 * into `<filesDir>/widgets/mirip/<light|dark>/`: `<group>.png` (E) and
 * `<group>_<n>.png` (F, one kana). Kotlin only loads and sets them.
 */
object MiripArt {
    fun dir(context: Context) = File(WidgetFiles.dir(context), "mirip")

    fun file(context: Context, dark: Boolean, name: String) =
        File(dir(context), "${if (dark) "dark" else "light"}/$name.png")

    private fun decode(file: File): Bitmap? = try {
        if (file.isFile) BitmapFactory.decodeFile(file.path) else null
    } catch (e: Exception) {
        Log.w("KanaWidgets", "Could not read ${file.name}", e)
        null
    }

    /**
     * Puts picture [name] on [viewId]: on Android 12+ both themes (the
     * launcher picks one, so a dark-mode switch needs no redraw), before that
     * the phone's current one. Returns the bitmaps to recycle once the views
     * are sent, or null when the picture is missing (the widget then shows
     * text).
     */
    fun set(context: Context, views: RemoteViews, viewId: Int, name: String): List<Bitmap>? {
        if (Build.VERSION.SDK_INT >= 31) {
            val light = decode(file(context, false, name))
            val dark = decode(file(context, true, name))
            if (light == null || dark == null) {
                light?.recycle()
                dark?.recycle()
                return null
            }
            views.setIcon(viewId, "setImageIcon", Icon.createWithBitmap(light), Icon.createWithBitmap(dark))
            return listOf(light, dark)
        }
        val night = (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        val bitmap = decode(file(context, night, name)) ?: return null
        views.setImageViewBitmap(viewId, bitmap)
        return listOf(bitmap)
    }
}
