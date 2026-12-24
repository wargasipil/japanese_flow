package com.wargasipil.japanese_flow.widget

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Called when a widget pinned from Pengaturan lands on the home screen: the pool
 * file Flutter prepared becomes the new widget's file. (Pinned widgets do
 * not get the launcher's configure screen.)
 */
class WidgetPinReceiver : BroadcastReceiver() {
    companion object {
        const val EXTRA_PENDING = "pending"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        val pending = intent.getStringExtra(EXTRA_PENDING)
        if (id == AppWidgetManager.INVALID_APPWIDGET_ID || pending == null) return
        WidgetFiles.adopt(context, pending, id)
        KanaWidgets.refresh(context, listOf(id))
    }
}
