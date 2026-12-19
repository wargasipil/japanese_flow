package com.wargasipil.japanese_flow.widget

import android.content.Context
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/**
 * Widget B "Kata" (4x2): the kana and one example word with its romaji and
 * meaning. Tulis opens the kana's "Coba tulis" tab, Lagi = next kana.
 */
class WordWidget : BaseKanaWidget() {
    override fun views(context: Context, model: WidgetModel, options: Bundle?): RemoteViews {
        val kana = model.kana
        val labels = model.labels
        val hasWord = kana.word.isNotEmpty()
        val shown = if (hasWord) View.VISIBLE else View.GONE
        return RemoteViews(context.packageName, R.layout.widget_word).apply {
            setTextViewText(R.id.w_kana, kana.kana)
            setContentDescription(R.id.w_kana, labels["open"])
            setTextViewText(R.id.w_label, labels["example"])
            setTextViewText(R.id.w_word, kana.word)
            setTextViewText(R.id.w_word_romaji, if (hasWord) kana.wordRomaji else kana.romaji)
            setTextViewText(R.id.w_meaning, kana.meaning)
            setViewVisibility(R.id.w_label, shown)
            setViewVisibility(R.id.w_word, shown)
            setViewVisibility(R.id.w_meaning, shown)
            setTextViewText(R.id.w_write_text, labels["write"])
            settingsButton(context, model)
            setTextViewText(R.id.w_more_text, labels["more"])
            setOnClickPendingIntent(
                R.id.w_kana,
                WidgetIntents.openKana(context, model.id, 0, kana, WidgetIntents.TAB_WRITE),
            )
            setOnClickPendingIntent(
                R.id.w_write,
                WidgetIntents.openKana(context, model.id, 1, kana, WidgetIntents.TAB_TRACE),
            )
            setOnClickPendingIntent(
                R.id.w_more,
                tap(context, model.id, WidgetIntents.ACTION_NEXT),
            )
        }
    }
}
