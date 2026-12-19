package com.wargasipil.japanese_flow.widget

import android.content.Context
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/**
 * Widget A "Kana" (2x2): the kana big, "Lihat bacaan" reveals the romaji
 * (per widget), shuffle = next kana, tap the kana = its writing sheet.
 */
class KanaWidget : BaseKanaWidget() {
    override fun views(context: Context, model: WidgetModel, options: Bundle?): RemoteViews {
        val kana = model.kana
        val labels = model.labels
        val revealed = model.state.revealed
        val reveal = tap(context, model.id, WidgetIntents.ACTION_REVEAL)
        return RemoteViews(context.packageName, R.layout.widget_kana).apply {
            setTextViewText(R.id.w_label, labels[if (kana.katakana) "katakana" else "hiragana"])
            setTextViewText(R.id.w_kana, kana.kana)
            setContentDescription(R.id.w_kana, labels["open"])
            setTextViewText(R.id.w_reveal_text, labels["reveal"])
            setTextViewText(R.id.w_romaji, kana.romaji)
            setViewVisibility(R.id.w_reveal, if (revealed) View.GONE else View.VISIBLE)
            setViewVisibility(R.id.w_romaji, if (revealed) View.VISIBLE else View.GONE)
            setContentDescription(R.id.w_shuffle, labels["shuffle"])
            settingsButton(context, model)
            setOnClickPendingIntent(
                R.id.w_shuffle,
                tap(context, model.id, WidgetIntents.ACTION_NEXT),
            )
            setOnClickPendingIntent(R.id.w_reveal, reveal)
            setOnClickPendingIntent(R.id.w_romaji, reveal)
            setOnClickPendingIntent(
                R.id.w_kana,
                WidgetIntents.openKana(context, model.id, 0, kana, WidgetIntents.TAB_WRITE),
            )
        }
    }
}
