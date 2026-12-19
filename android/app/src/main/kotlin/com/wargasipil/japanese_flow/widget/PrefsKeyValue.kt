package com.wargasipil.japanese_flow.widget

import android.content.SharedPreferences

/** [KeyValue] on SharedPreferences (the `kana_widgets` file). */
class PrefsKeyValue(private val prefs: SharedPreferences) : KeyValue {
    override fun getString(key: String): String? = prefs.getString(key, null)
    override fun getInt(key: String, default: Int): Int = prefs.getInt(key, default)
    override fun getBoolean(key: String): Boolean = prefs.getBoolean(key, false)

    override fun edit(block: KeyValue.Editor.() -> Unit) {
        val editor = prefs.edit()
        object : KeyValue.Editor {
            override fun putString(key: String, value: String?) {
                editor.putString(key, value)
            }

            override fun putInt(key: String, value: Int) {
                editor.putInt(key, value)
            }

            override fun putBoolean(key: String, value: Boolean) {
                editor.putBoolean(key, value)
            }

            override fun removePrefix(prefix: String) {
                prefs.all.keys.filter { it.startsWith(prefix) }.forEach { editor.remove(it) }
            }
        }.block()
        // commit(): a broadcast may end right after, and the next tap reads it.
        editor.commit()
    }
}
