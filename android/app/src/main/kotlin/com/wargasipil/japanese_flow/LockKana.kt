package com.wargasipil.japanese_flow

import android.app.WallpaperManager
import android.content.Context
import java.io.File

/** Where the lock-screen kana keeps its cards and whether it is on. */
object LockKana {
    const val CHANNEL = "com.wargasipil.japanese_flow/lock"
    private const val PREFS = "lock_kana"
    private const val ENABLED = "enabled"
    private const val TARGET = "target"

    /** Lock screen only (the default), or lock and home screen. */
    const val TARGET_LOCK = "lock"
    const val TARGET_BOTH = "both"

    /** Flutter writes the cards to `<base>/cards/<id>.png`. */
    fun baseDir(context: Context) = File(context.filesDir, "lock_kana")

    fun cardsDir(context: Context) = File(baseDir(context), "cards")

    /** Kept here, not in Flutter's preferences, so boot can read it without Flutter. */
    fun isEnabled(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(ENABLED, false)

    fun setEnabled(context: Context, on: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putBoolean(ENABLED, on).apply()
    }

    fun target(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(TARGET, TARGET_LOCK) ?: TARGET_LOCK

    fun setTarget(context: Context, target: String) {
        val value = if (target == TARGET_BOTH) TARGET_BOTH else TARGET_LOCK
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(TARGET, value).apply()
    }

    /** The WallpaperManager flags for [target]. */
    fun wallpaperFlags(target: String): Int =
        if (target == TARGET_BOTH) {
            WallpaperManager.FLAG_LOCK or WallpaperManager.FLAG_SYSTEM
        } else {
            WallpaperManager.FLAG_LOCK
        }
}
