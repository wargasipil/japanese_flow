package com.wargasipil.japanese_flow.widget

import android.app.PendingIntent
import android.content.Context
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/**
 * Widget C "Kuis" (4x2): which romaji is this kana? Three choices; after a
 * pick the right one turns green with a check, a wrong pick red with an x,
 * the third fades, and "Kana berikutnya ->" asks the next question. The
 * footer counts today's answers (per widget, from local midnight).
 */
class QuizWidget : BaseKanaWidget() {
    private val chips = intArrayOf(R.id.w_chip0, R.id.w_chip1, R.id.w_chip2)
    private val texts = intArrayOf(R.id.w_choice0, R.id.w_choice1, R.id.w_choice2)
    private val oks = intArrayOf(R.id.w_ok0, R.id.w_ok1, R.id.w_ok2)
    private val bads = intArrayOf(R.id.w_bad0, R.id.w_bad1, R.id.w_bad2)

    override fun views(context: Context, model: WidgetModel, options: Bundle?): RemoteViews {
        val kana = model.kana
        val labels = model.labels
        val state = model.state
        val choices = state.choices
        val picked = state.picked
        val answered = picked in choices.indices
        val title = when {
            !answered -> labels["quizAsk"]
            choices[picked] == kana.romaji -> labels["quizRight"]
            else -> labels.format("quizWrong", "kana" to kana.kana, "romaji" to kana.romaji)
        }
        val (right, total) = state.score(model.day)
        return RemoteViews(context.packageName, R.layout.widget_quiz).apply {
            settingsButton(context, model)
            setTextViewText(R.id.w_kana, kana.kana)
            setContentDescription(R.id.w_kana, labels["open"])
            setOnClickPendingIntent(
                R.id.w_kana,
                WidgetIntents.openKana(context, model.id, 0, kana, WidgetIntents.TAB_WRITE),
            )
            setTextViewText(R.id.w_label, labels["quizTitle"])
            setTextViewText(R.id.w_title, title)
            for (i in chips.indices) {
                val choice = choices.getOrElse(i) { "" }
                val isRight = answered && choice == kana.romaji
                val isWrongPick = answered && i == picked && !isRight
                setTextViewText(texts[i], choice)
                setViewVisibility(oks[i], if (isRight) View.VISIBLE else View.GONE)
                setViewVisibility(bads[i], if (isWrongPick) View.VISIBLE else View.GONE)
                setInt(
                    chips[i],
                    "setBackgroundResource",
                    when {
                        isRight -> R.drawable.widget_chip_right
                        isWrongPick -> R.drawable.widget_chip_wrong
                        else -> R.drawable.widget_chip
                    },
                )
                textColor(
                    context,
                    texts[i],
                    when {
                        isRight -> R.color.widget_on_success
                        isWrongPick -> R.color.widget_error
                        answered -> R.color.widget_faded
                        else -> R.color.widget_ink
                    },
                )
                // Answered: the chips do nothing until the next question.
                val tap: PendingIntent? = if (answered) {
                    null
                } else {
                    tap(context, model.id, WidgetIntents.ACTION_ANSWER, i)
                }
                setOnClickPendingIntent(chips[i], tap)
            }
            setTextViewText(R.id.w_score, labels.format("quizScore", "right" to right, "total" to total))
            setViewVisibility(R.id.w_score, if (answered) View.GONE else View.VISIBLE)
            setTextViewText(R.id.w_next_text, labels["quizNext"])
            setViewVisibility(R.id.w_next, if (answered) View.VISIBLE else View.GONE)
            setOnClickPendingIntent(
                R.id.w_next,
                tap(context, model.id, WidgetIntents.ACTION_NEXT),
            )
        }
    }
}
