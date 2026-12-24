package com.wargasipil.japanese_flow.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import com.wargasipil.japanese_flow.MainActivity
import com.wargasipil.japanese_flow.WidgetConfigActivity

/** The taps of the widgets: actions back to the provider, and opening the app on a kana. */
object WidgetIntents {
    const val ACTION_NEXT = "com.wargasipil.japanese_flow.widget.NEXT"
    const val ACTION_REVEAL = "com.wargasipil.japanese_flow.widget.REVEAL"
    const val ACTION_ANSWER = "com.wargasipil.japanese_flow.widget.ANSWER"
    const val EXTRA_CHOICE = "choice"

    /** MainActivity extras: open this kana's sheet on [EXTRA_TAB] (`write` or `trace`). */
    const val EXTRA_KANA = "jf_kana"
    const val EXTRA_ROMAJI = "jf_romaji"
    const val EXTRA_KATAKANA = "jf_katakana"
    const val EXTRA_TAB = "jf_tab"
    const val TAB_WRITE = "write"
    const val TAB_TRACE = "trace"

    /** MainActivity extra of the look-alike widgets: show this Mirip group's card instead. */
    const val EXTRA_MIRIP = "jf_mirip"

    /** A broadcast to [provider] for widget [id]; the data URI keeps each one distinct. */
    fun action(
        context: Context,
        provider: Class<*>,
        id: Int,
        action: String,
        choice: Int = -1,
    ): PendingIntent {
        val intent = Intent(context, provider)
            .setAction(action)
            .setData(Uri.parse("jfwidget://$id/${action.substringAfterLast('.')}/$choice"))
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
            .putExtra(EXTRA_CHOICE, choice)
        return PendingIntent.getBroadcast(
            context,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    /**
     * Opens the app on [kana]'s sheet. No data URI here: Flutter would read
     * it as a route. [slot] keeps the PendingIntents of one widget apart.
     */
    fun openKana(context: Context, id: Int, slot: Int, kana: String, romaji: String, katakana: Boolean, tab: String): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_KANA, kana)
            .putExtra(EXTRA_ROMAJI, romaji)
            .putExtra(EXTRA_KATAKANA, katakana)
            .putExtra(EXTRA_TAB, tab)
        return PendingIntent.getActivity(
            context,
            id * 8 + slot,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    /**
     * The gear: widget [id]'s kana setup screen. Launchers without a
     * long-press "settings" (Oppo ColorOS) need it. Its own task, cleared, so
     * a second gear opens the right widget.
     */
    fun settings(context: Context, id: Int): PendingIntent {
        val intent = Intent(context, WidgetConfigActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
        return PendingIntent.getActivity(
            context,
            id * 8 + SLOT_SETTINGS,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    /**
     * Opens the app on look-alike [group]'s card in the Mirip tab (its
     * first kana's sheet on an app without that tab).
     */
    fun openMirip(context: Context, id: Int, slot: Int, group: MiripEntry): PendingIntent {
        val first = group.kana.first()
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_KANA, first.kana)
            .putExtra(EXTRA_ROMAJI, first.romaji)
            .putExtra(EXTRA_KATAKANA, group.katakana)
            .putExtra(EXTRA_TAB, TAB_WRITE)
            .putExtra(EXTRA_MIRIP, group.id)
        return PendingIntent.getActivity(
            context,
            id * 8 + slot,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    /** [openKana] slots are 0-1; the gear's request code uses this one. */
    private const val SLOT_SETTINGS = 7

    fun openKana(context: Context, id: Int, slot: Int, kana: WidgetKana, tab: String) =
        openKana(context, id, slot, kana.kana, kana.romaji, kana.katakana, tab)

    /** The kana link of an intent from [openKana], for Flutter; null when it has none. */
    fun link(intent: Intent?): Map<String, Any>? {
        val kana = intent?.getStringExtra(EXTRA_KANA) ?: return null
        return mapOf(
            "kana" to kana,
            "romaji" to (intent.getStringExtra(EXTRA_ROMAJI) ?: ""),
            "katakana" to intent.getBooleanExtra(EXTRA_KATAKANA, false),
            "tab" to (intent.getStringExtra(EXTRA_TAB) ?: TAB_WRITE),
            "mirip" to (intent.getStringExtra(EXTRA_MIRIP) ?: ""),
        )
    }

    /** Forgets the link, so a rotation or a return does not open it again. */
    fun clearLink(intent: Intent?) {
        intent?.removeExtra(EXTRA_KANA)
        intent?.removeExtra(EXTRA_MIRIP)
    }
}
