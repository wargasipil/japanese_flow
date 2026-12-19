package com.wargasipil.japanese_flow

import android.content.Context
import java.io.File

/** Where the lock-screen kana keeps its cards and whether it is on. */
object LockKana {
    const val CHANNEL = "com.wargasipil.japanese_flow/lock"
    private const val PREFS = "lock_kana"
    private const val ENABLED = "enabled"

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
}
