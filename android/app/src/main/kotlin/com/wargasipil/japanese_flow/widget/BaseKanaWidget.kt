package com.wargasipil.japanese_flow.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.widget.RemoteViews
import com.wargasipil.japanese_flow.R

/** What a widget draws: its kana now, its pool, state and texts. */
class WidgetModel(
    val id: Int,
    val kana: WidgetKana,
    val pool: WidgetPool,
    val state: WidgetState,
    val labels: WidgetLabels,
    /** Today, for the quiz score ([WidgetState.dayKey]). */
    val day: Int,
)

/**
 * The shared part of the four widgets: taps (next, reveal, answer), the
 * periodic update, removal. A subclass only builds its [views].
 */
abstract class BaseKanaWidget : AppWidgetProvider() {
    abstract fun views(context: Context, model: WidgetModel, options: Bundle?): RemoteViews

    /**
     * A tap back to THIS provider. Never pass `javaClass` inside
     * `RemoteViews(...).apply {}`: there it is the RemoteViews class, the
     * broadcast has no receiver and the button silently does nothing.
     */
    protected fun tap(context: Context, id: Int, action: String, choice: Int = -1): PendingIntent =
        WidgetIntents.action(context, this::class.java, id, action, choice)

    /** Android's periodic update (30 min), boot and app update: a new kana. */
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, manager, it, advance = true) }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) {
        update(context, manager, id, advance = false)
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        ids.forEach { WidgetFiles.delete(context, it) }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        if (id == AppWidgetManager.INVALID_APPWIDGET_ID) return
        val manager = AppWidgetManager.getInstance(context)
        when (intent.action) {
            WidgetIntents.ACTION_NEXT -> update(context, manager, id, advance = true)
            WidgetIntents.ACTION_REVEAL -> {
                val state = WidgetFiles.state(context, id)
                state.setRevealed(!state.revealed)
                update(context, manager, id, advance = false)
            }
            WidgetIntents.ACTION_ANSWER -> {
                val pool = WidgetFiles.pool(context, id)
                val state = WidgetFiles.state(context, id)
                val kana = KanaPick.current(state, pool)
                state.answer(intent.getIntExtra(WidgetIntents.EXTRA_CHOICE, -1), kana.romaji, today())
                update(context, manager, id, advance = false)
            }
        }
    }

    /** The gear of every layout: this widget's kana setup screen. */
    protected fun RemoteViews.settingsButton(context: Context, model: WidgetModel) {
        setContentDescription(R.id.w_settings, model.labels["settings"])
        setOnClickPendingIntent(R.id.w_settings, WidgetIntents.settings(context, model.id))
    }

    /** Draws widget [id], on a new kana when [advance]. */
    fun update(context: Context, manager: AppWidgetManager, id: Int, advance: Boolean) {
        try {
            val pool = WidgetFiles.pool(context, id)
            val state = WidgetFiles.state(context, id)
            val kana = if (advance) KanaPick.advance(state, pool) else KanaPick.current(state, pool)
            val model = WidgetModel(id, kana, pool, state, WidgetLabels(context, pool.labels), today())
            manager.updateAppWidget(id, views(context, model, manager.getAppWidgetOptions(id)))
        } catch (e: Exception) {
            Log.w("KanaWidgets", "Could not draw widget $id", e)
        }
    }

    companion object {
        fun today() = WidgetState.dayKey(System.currentTimeMillis())

        /**
         * Sets a text color from a color resource. On Android 12+ the launcher
         * resolves it, so it follows a dark-mode switch without a redraw.
         */
        fun RemoteViews.textColor(context: Context, viewId: Int, color: Int) {
            if (Build.VERSION.SDK_INT >= 31) {
                setColor(viewId, "setTextColor", color)
            } else {
                setTextColor(viewId, context.getColor(color))
            }
        }
    }
}
