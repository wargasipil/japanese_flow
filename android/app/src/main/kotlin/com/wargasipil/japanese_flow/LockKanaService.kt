package com.wargasipil.japanese_flow

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.WallpaperManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import android.os.IBinder
import android.util.Log
import com.wargasipil.japanese_flow.widget.KanaWidgets
import java.util.concurrent.Executors

/**
 * Puts a random kana card on the lock screen each time the screen turns off.
 * SCREEN_OFF only reaches a receiver registered by running code, so this is a
 * quiet foreground service. It draws nothing: Flutter already made the PNGs.
 * The home screen changes too only when the user picked "lock + home".
 * After showing a card it picks and decodes the next one, so the next
 * screen-off only hands a ready bitmap to Android.
 * The app never asks for the notification permission (San's choice), so on
 * Android 13+ the service runs with no visible notification; Android lists it
 * under Active apps. Its channel is the lowest importance for older Androids.
 */
class LockKanaService : Service() {
    companion object {
        private const val TAG = "LockKana"
        private const val NOTIFICATION_CHANNEL = "lock_kana_quiet"
        private const val OLD_CHANNEL = "lock_kana"
        private const val NOTIFICATION_ID = 1101

        @Volatile
        var running = false
            private set

        fun start(context: Context) {
            val intent = Intent(context, LockKanaService::class.java)
            if (Build.VERSION.SDK_INT >= 26) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }
    }

    private val worker = Executors.newSingleThreadExecutor()

    /** Only touched on [worker]. */
    private var next: NextCard<Bitmap>? = null

    private val screenOff = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_OFF) {
                worker.execute { showRandomCard() }
                // The home-screen widgets change at the same moment.
                worker.execute { advanceWidgets() }
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        goForeground()
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(screenOff, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(screenOff, filter)
        }
        running = true
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Every startForegroundService() must be answered with startForeground().
        goForeground()
        return START_STICKY
    }

    override fun onDestroy() {
        running = false
        unregisterReceiver(screenOff)
        worker.execute { dropNext() }
        worker.shutdown()
        super.onDestroy()
    }

    private fun showRandomCard() {
        if (Build.VERSION.SDK_INT < 24) return
        val ready = next?.takeIf { it.isFresh() }
        if (ready == null) dropNext() else next = null
        val card = ready ?: pickAndDecode() ?: return
        try {
            WallpaperManager.getInstance(this).setBitmap(
                card.value,
                null,
                true,
                LockKana.wallpaperFlags(LockKana.target(this)),
            )
        } catch (e: Exception) {
            Log.w(TAG, "Could not set the kana card ${card.file.name}", e)
        } finally {
            card.value.recycle()
        }
        // Ready for the next screen-off: only setBitmap is left to do then.
        next = pickAndDecode()
    }

    private fun advanceWidgets() {
        try {
            KanaWidgets.advanceAll(this)
        } catch (e: Exception) {
            Log.w(TAG, "Could not change the widgets", e)
        }
    }

    private fun pickAndDecode(): NextCard<Bitmap>? {
        val file = CardPicker.pick(CardPicker.list(LockKana.cardsDir(this))) ?: return null
        val bitmap = BitmapFactory.decodeFile(file.path) ?: return null
        return NextCard.of(file, bitmap)
    }

    private fun dropNext() {
        next?.value?.recycle()
        next = null
    }

    private fun goForeground() {
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            // A channel's importance can't be lowered once made: the first
            // version used "lock_kana" at LOW, so make a new MIN one.
            manager.deleteNotificationChannel(OLD_CHANNEL)
            val channel = NotificationChannel(
                NOTIFICATION_CHANNEL,
                getString(R.string.lock_channel_name),
                NotificationManager.IMPORTANCE_MIN,
            ).apply {
                setShowBadge(false)
                setSound(null, null)
                enableVibration(false)
            }
            manager.createNotificationChannel(channel)
        }
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(this, NOTIFICATION_CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_stat_kana)
            .setContentTitle(getString(R.string.lock_notification_title))
            .setContentText(getString(R.string.lock_notification_text))
            .setContentIntent(open)
            .setOngoing(true)
            .setShowWhen(false)
            .build()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }
}
