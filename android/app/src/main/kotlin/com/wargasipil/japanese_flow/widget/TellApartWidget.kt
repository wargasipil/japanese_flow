package com.wargasipil.japanese_flow.widget

import android.app.PendingIntent
import android.content.Context
import android.graphics.Bitmap
import android.text.SpannableString
import android.text.Spanned
import android.text.style.ForegroundColorSpan
import android.view.View
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/**
 * Widget F "Bedakan" (4x2): "Mana yang ne?" with the romaji big in the left
 * block, and the look-alike group's kana as the choices (2-4 chips). A
 * pick marks the right one green with a check and a wrong pick red with an
 * x (status colors, like Kuis); the left block then shows the right kana's
 * drawing with its difference in indigo, the group's tip and
 * "Berikutnya ->". Footer "Hari ini: X benar dari Y" per widget.
 */
class TellApartWidget : BaseMiripWidget() {
    private val chips = intArrayOf(R.id.w_chip0, R.id.w_chip1, R.id.w_chip2, R.id.w_chip3)
    private val texts = intArrayOf(R.id.w_choice0, R.id.w_choice1, R.id.w_choice2, R.id.w_choice3)
    private val oks = intArrayOf(R.id.w_ok0, R.id.w_ok1, R.id.w_ok2, R.id.w_ok3)
    private val bads = intArrayOf(R.id.w_bad0, R.id.w_bad1, R.id.w_bad2, R.id.w_bad3)

    override fun miripViews(context: Context, model: MiripModel, pictures: MutableList<Bitmap>): RemoteViews {
        val labels = model.labels
        val group = model.group
        return RemoteViews(context.packageName, R.layout.widget_tell_apart).apply {
            settingsButton(context, model.id, labels)
            setTextViewText(R.id.w_label, labels["tellApartName"])
            setOnClickPendingIntent(R.id.w_next, tap(context, model.id, WidgetIntents.ACTION_NEXT))
            setTextViewText(R.id.w_next_text, labels["tellApartNext"])
            if (group == null) {
                setTextViewText(R.id.w_title, labels["miripSetup"])
                setOnClickPendingIntent(R.id.w_title, WidgetIntents.settings(context, model.id))
                chips.forEach { setViewVisibility(it, View.GONE) }
                setViewVisibility(R.id.w_score, View.GONE)
                return@apply
            }
            val state = model.state
            val answer = group.kana.firstOrNull { it.kana == state.kana } ?: group.kana.first()
            val choices = state.choices
            val picked = state.picked
            val answered = picked in choices.indices

            setTextViewText(
                R.id.w_title,
                when {
                    !answered -> ask(context, labels, answer.romaji)
                    choices[picked] == answer.kana -> labels["quizRight"]
                    else -> labels.format("quizWrong", "kana" to answer.kana, "romaji" to answer.romaji)
                },
            )

            // Left block: the romaji asked; after the answer, the right kana drawn.
            val art = if (answered) {
                MiripArt.set(context, this, R.id.w_art, "${group.id}_${group.kana.indexOf(answer)}")
            } else {
                null
            }
            if (art != null) pictures += art
            setViewVisibility(R.id.w_art, if (art != null) View.VISIBLE else View.GONE)
            setViewVisibility(R.id.w_prompt, if (art != null) View.GONE else View.VISIBLE)
            setTextViewText(R.id.w_big, if (answered) answer.kana else answer.romaji)
            setTextViewText(R.id.w_which, labels["tellApartWhich"])
            setViewVisibility(R.id.w_which, if (answered) View.GONE else View.VISIBLE)
            val open = WidgetIntents.openMirip(context, model.id, 0, group)
            setContentDescription(R.id.w_block, labels["miripOpen"])
            setOnClickPendingIntent(R.id.w_block, open)

            for (i in chips.indices) {
                val choice = choices.getOrNull(i)
                setViewVisibility(chips[i], if (choice == null) View.GONE else View.VISIBLE)
                if (choice == null) continue
                val isRight = answered && choice == answer.kana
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

            val (right, total) = state.score(model.day)
            setTextViewText(R.id.w_score, labels.format("quizScore", "right" to right, "total" to total))
            setViewVisibility(R.id.w_score, if (answered) View.GONE else View.VISIBLE)
            setTextViewText(R.id.w_tip, group.tip)
            setViewVisibility(R.id.w_after, if (answered) View.VISIBLE else View.GONE)
        }
    }

    /** "Mana yang ne?" with the romaji in the brand color. */
    private fun ask(context: Context, labels: WidgetLabels, romaji: String): CharSequence {
        val template = labels["tellApartAsk"]
        val at = template.indexOf("{romaji}")
        val text = SpannableString(template.replace("{romaji}", romaji))
        if (at >= 0) {
            text.setSpan(
                ForegroundColorSpan(context.getColor(R.color.widget_brand)),
                at,
                at + romaji.length,
                Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
            )
        }
        return text
    }
}
