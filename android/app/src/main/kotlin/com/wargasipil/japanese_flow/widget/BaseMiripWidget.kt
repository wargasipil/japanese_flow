package com.wargasipil.japanese_flow.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.Bitmap
import android.os.Bundle
import android.util.Log
import android.widget.RemoteViews

/** What a look-alike widget draws: its group (null without a pool file), state and texts. */
class MiripModel(
    val id: Int,
    val group: MiripEntry?,
    val state: WidgetState,
    val labels: WidgetLabels,
    /** Today, for the score ([WidgetState.dayKey]). */
    val day: Int,
)

/**
 * The shared part of widgets E and F: they show a look-alike group of the
 * widget's pool file ([WidgetPool.mirip]) instead of one kana, with
 * pictures Flutter drew ahead ([MiripArt]). Next = a new group; the answer
 * is a kana of the group.
 */
abstract class BaseMiripWidget : BaseKanaWidget() {
    /** The views of [model]; bitmaps set on them go into [pictures], recycled once sent. */
    abstract fun miripViews(context: Context, model: MiripModel, pictures: MutableList<Bitmap>): RemoteViews

    /** Not used: [update] builds [miripViews]. */
    override fun views(context: Context, model: WidgetModel, options: Bundle?): RemoteViews =
        throw UnsupportedOperationException("A look-alike widget draws groups")

    override fun update(context: Context, manager: AppWidgetManager, id: Int, advance: Boolean) {
        val pictures = mutableListOf<Bitmap>()
        try {
            val pool = WidgetFiles.pool(context, id)
            val state = WidgetFiles.state(context, id)
            val group = if (advance) {
                MiripPick.advance(state, pool.mirip)
            } else {
                MiripPick.current(state, pool.mirip)
            }
            val model = MiripModel(id, group, state, WidgetLabels(context, pool.labels), today())
            manager.updateAppWidget(id, miripViews(context, model, pictures))
        } catch (e: Exception) {
            Log.w("KanaWidgets", "Could not draw widget $id", e)
        } finally {
            // Sent (copied) with updateAppWidget: free them now.
            pictures.forEach { it.recycle() }
        }
    }

    override fun answer(context: Context, id: Int, choice: Int) {
        val state = WidgetFiles.state(context, id)
        val answer = state.kana ?: return
        state.answer(choice, answer, today())
    }
}
