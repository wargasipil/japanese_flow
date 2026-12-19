package com.wargasipil.japanese_flow

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Starts the lock-screen kana again after a reboot or an app update, when it is on. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED ->
                if (LockKana.isEnabled(context)) LockKanaService.start(context)
        }
    }
}
