package com.wargasipil.japanese_flow.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/**
 * Widget D "Pasangan": hiragana | katakana | romaji of one sound. A 4x1
 * strip, or the square layout from 100dp high (2x2). Android 12+ picks the
 * layout by size itself; older ones redraw on a resize.
 */
class PairWidget : BaseKanaWidget() {
    override fun views(context: Context, model: WidgetModel, options: Bundle?): RemoteViews {
        if (Build.VERSION.SDK_INT >= 31) {
            return RemoteViews(
                mapOf(
                    SizeF(110f, 40f) to build(context, model, square = false),
                    SizeF(110f, 100f) to build(context, model, square = true),
                    SizeF(250f, 100f) to build(context, model, square = true),
                ),
            )
        }
        // Portrait: the widget is MIN_WIDTH wide and MAX_HEIGHT high.
        val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0) ?: 0
        return build(context, model, square = height >= SQUARE_FROM_DP)
    }

    private fun build(context: Context, model: WidgetModel, square: Boolean): RemoteViews {
        val kana = model.kana
        val layout = if (square) R.layout.widget_pair_square else R.layout.widget_pair_strip
        return RemoteViews(context.packageName, layout).apply {
            setTextViewText(R.id.w_label, model.labels["pair"])
            setTextViewText(R.id.w_hira, kana.hiragana)
            setTextViewText(R.id.w_kata, kana.katakanaText)
            setTextViewText(R.id.w_romaji, kana.romaji)
            setContentDescription(R.id.w_hira, model.labels["open"])
            setContentDescription(R.id.w_kata, model.labels["open"])
            setContentDescription(R.id.w_next, model.labels["shuffle"])
            settingsButton(context, model)
            setOnClickPendingIntent(
                R.id.w_next,
                tap(context, model.id, WidgetIntents.ACTION_NEXT),
            )
            setOnClickPendingIntent(
                R.id.w_hira,
                WidgetIntents.openKana(
                    context, model.id, 0, kana.hiragana, kana.romaji, false, WidgetIntents.TAB_WRITE,
                ),
            )
            setOnClickPendingIntent(
                R.id.w_kata,
                WidgetIntents.openKana(
                    context, model.id, 1, kana.katakanaText, kana.romaji, true, WidgetIntents.TAB_WRITE,
                ),
            )
        }
    }

    companion object {
        const val SQUARE_FROM_DP = 100
    }
}
