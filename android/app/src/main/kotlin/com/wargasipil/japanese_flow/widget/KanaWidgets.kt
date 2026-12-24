package com.wargasipil.japanese_flow.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.util.Log

/** The widget kinds, by the names Flutter uses, and calls over all widgets. */
object KanaWidgets {
    const val KANA = "kana"
    const val WORD = "word"
    const val QUIZ = "quiz"
    const val PAIR = "pair"
    const val MIRIP = "mirip"
    const val TELL_APART = "tellApart"

    val providers: Map<String, Class<out BaseKanaWidget>> = linkedMapOf(
        KANA to KanaWidget::class.java,
        WORD to WordWidget::class.java,
        QUIZ to QuizWidget::class.java,
        PAIR to PairWidget::class.java,
        MIRIP to MiripWidget::class.java,
        TELL_APART to TellApartWidget::class.java,
    )

    private fun newProvider(kind: String): BaseKanaWidget? = when (kind) {
        KANA -> KanaWidget()
        WORD -> WordWidget()
        QUIZ -> QuizWidget()
        PAIR -> PairWidget()
        MIRIP -> MiripWidget()
        TELL_APART -> TellApartWidget()
        else -> null
    }

    /** The kind of widget [id], from its provider; null for an unknown id. */
    fun kindOf(context: Context, id: Int): String? {
        val provider = AppWidgetManager.getInstance(context).getAppWidgetInfo(id)?.provider
            ?: return null
        if (provider.packageName != context.packageName) return null
        return providers.entries.firstOrNull { it.value.name == provider.className }?.key
    }

    fun component(context: Context, kind: String): ComponentName? =
        providers[kind]?.let { ComponentName(context, it) }

    fun ids(context: Context, kind: String): IntArray =
        component(context, kind)?.let { AppWidgetManager.getInstance(context).getAppWidgetIds(it) }
            ?: IntArray(0)

    /** How many of each kind are on the home screen(s). */
    fun counts(context: Context): Map<String, Int> =
        providers.keys.associateWith { ids(context, it).size }

    /** Every widget id of the app. */
    fun allIds(context: Context): List<Int> = providers.keys.flatMap { ids(context, it).toList() }

    /** Redraws widgets (all when [ids] is null) from their files, same kana when still in the pool. */
    fun refresh(context: Context, ids: List<Int>? = null) = each(context, ids, advance = false)

    /** A new kana on every widget (the screen turned off). */
    fun advanceAll(context: Context) = each(context, null, advance = true)

    private fun each(context: Context, ids: List<Int>?, advance: Boolean) {
        val manager = AppWidgetManager.getInstance(context)
        for (id in ids ?: allIds(context)) {
            try {
                val kind = kindOf(context, id) ?: continue
                newProvider(kind)?.update(context, manager, id, advance)
            } catch (e: Exception) {
                Log.w("KanaWidgets", "Could not update widget $id", e)
            }
        }
    }
}
