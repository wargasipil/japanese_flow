package com.wargasipil.japanese_flow.widget

import android.content.Context
import com.wargasipil.japanese_flow.R

/**
 * The texts of a widget: from its pool file (Flutter wrote them from the ARB
 * files, in the app's language), else from the Android string resources.
 */
class WidgetLabels(private val context: Context, private val labels: Map<String, String>) {
    operator fun get(key: String): String =
        labels[key] ?: FALLBACK[key]?.let { context.getString(it) } ?: key

    /** [key]'s text with `{name}` placeholders filled in. */
    fun format(key: String, vararg values: Pair<String, Any>): String =
        values.fold(get(key)) { text, (name, value) -> text.replace("{$name}", value.toString()) }

    companion object {
        /** Label keys of the pool file and their Android string. */
        val FALLBACK = mapOf(
            "hiragana" to R.string.widget_hiragana,
            "katakana" to R.string.widget_katakana,
            "reveal" to R.string.widget_reveal,
            "example" to R.string.widget_example,
            "write" to R.string.widget_write,
            "more" to R.string.widget_more,
            "quizTitle" to R.string.widget_quiz_title,
            "quizAsk" to R.string.widget_quiz_ask,
            "quizRight" to R.string.widget_quiz_right,
            "quizWrong" to R.string.widget_quiz_wrong,
            "quizNext" to R.string.widget_quiz_next,
            "quizScore" to R.string.widget_quiz_score,
            "pair" to R.string.widget_pair_name,
            "shuffle" to R.string.widget_shuffle,
            "open" to R.string.widget_open,
            "settings" to R.string.widget_settings,
            "miripName" to R.string.widget_mirip_name,
            "miripSetup" to R.string.widget_mirip_setup,
            "tellApartName" to R.string.widget_tell_apart_name,
        )
    }
}
