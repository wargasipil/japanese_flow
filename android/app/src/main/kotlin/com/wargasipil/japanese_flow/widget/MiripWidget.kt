package com.wargasipil.japanese_flow.widget

import android.content.Context
import android.graphics.Bitmap
import android.view.View
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/**
 * Widget E "Huruf mirip" (4x2): one look-alike group drawn the way it looks
 * alike (chain / same body / mirror / arrows, the difference in indigo),
 * its tip, and the arrow = another group. Tapping the drawing opens the
 * group's card in the app's Mirip tab. Changes like A-D: the arrow, each
 * screen-off while the lock-screen service runs, every 30 minutes.
 */
class MiripWidget : BaseMiripWidget() {
    override fun miripViews(context: Context, model: MiripModel, pictures: MutableList<Bitmap>): RemoteViews {
        val labels = model.labels
        val group = model.group
        return RemoteViews(context.packageName, R.layout.widget_mirip).apply {
            settingsButton(context, model.id, labels)
            setContentDescription(R.id.w_next, labels["miripNext"])
            setOnClickPendingIntent(R.id.w_next, tap(context, model.id, WidgetIntents.ACTION_NEXT))
            if (group == null) {
                // No pool file (rare): point to the gear.
                setTextViewText(R.id.w_label, labels["miripName"])
                setTextViewText(R.id.w_tip, labels["miripSetup"])
                setViewVisibility(R.id.w_art, View.GONE)
                setViewVisibility(R.id.w_text, View.GONE)
                setOnClickPendingIntent(R.id.w_tip, WidgetIntents.settings(context, model.id))
                return@apply
            }
            setTextViewText(R.id.w_label, "${labels["miripName"]} · ${group.kind}")
            setTextViewText(R.id.w_tip, group.tip)
            val art = MiripArt.set(context, this, R.id.w_art, group.id)
            if (art != null) pictures += art
            setViewVisibility(R.id.w_art, if (art != null) View.VISIBLE else View.GONE)
            // Without the picture (not drawn yet): the kana as text.
            setTextViewText(R.id.w_text, group.kana.joinToString("  ") { it.kana })
            setViewVisibility(R.id.w_text, if (art != null) View.GONE else View.VISIBLE)
            val open = WidgetIntents.openMirip(context, model.id, 0, group)
            setContentDescription(R.id.w_art, labels["miripOpen"])
            setOnClickPendingIntent(R.id.w_art, open)
            setOnClickPendingIntent(R.id.w_text, open)
        }
    }
}
