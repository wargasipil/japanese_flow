package com.wargasipil.japanese_flow.widget

import android.content.Context
import android.os.Build
import android.util.Log
import java.io.File

/**
 * Where the widgets keep their data: Flutter writes `<filesDir>/widgets/<id>.json`
 * (one pool file per widget), Kotlin reads it. The per-widget state (current
 * kana, quiz, score) is in the `kana_widgets` preferences.
 */
object WidgetFiles {
    private const val TAG = "KanaWidgets"
    private const val PREFS = "kana_widgets"
    private const val WORDS_ASSET = "flutter_assets/assets/kana_words.json"

    @Volatile
    private var words: String? = null

    fun dir(context: Context) = File(context.filesDir, "widgets")

    fun file(context: Context, id: Int) = File(dir(context), "$id.json")

    /** The widget's pool, or Hiragana Dasar while it has no file. */
    fun pool(context: Context, id: Int): WidgetPool {
        val file = file(context, id)
        val parsed = if (file.isFile) {
            try {
                WidgetPool.parse(file.readText())
            } catch (e: Exception) {
                Log.w(TAG, "Could not read ${file.name}", e)
                null
            }
        } else {
            null
        }
        return parsed ?: WidgetPool.fallback(words(context), fallbackLanguage(context))
    }

    fun state(context: Context, id: Int) =
        WidgetState(PrefsKeyValue(context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)), id)

    /** Forgets a widget that left the home screen. */
    fun delete(context: Context, id: Int) {
        file(context, id).delete()
        state(context, id).clear()
    }

    /**
     * Makes the pool file Flutter prepared before pinning ([pending], inside
     * the widgets folder) the file of the new widget [id].
     */
    fun adopt(context: Context, pending: String, id: Int): Boolean {
        val from = File(pending).canonicalFile
        val dir = dir(context).canonicalFile
        if (!from.isFile || !from.path.startsWith(dir.path + File.separator)) return false
        val to = file(context, id)
        to.delete()
        return from.renameTo(to)
    }

    /** The app's example words, for the fallback pool. */
    private fun words(context: Context): String? = words ?: try {
        context.assets.open(WORDS_ASSET).bufferedReader().use { it.readText() }.also { words = it }
    } catch (e: Exception) {
        null
    }

    /** Like the app: English only when the phone prefers it to Indonesian. */
    private fun fallbackLanguage(context: Context): String {
        val config = context.resources.configuration
        val languages = if (Build.VERSION.SDK_INT >= 24) {
            (0 until config.locales.size()).map { config.locales[it].language }
        } else {
            @Suppress("DEPRECATION")
            listOf(config.locale.language)
        }
        return languages.firstOrNull { it == "en" || it == "id" || it == "in" }
            ?.let { if (it == "en") "en" else "id" }
            ?: "id"
    }
}
