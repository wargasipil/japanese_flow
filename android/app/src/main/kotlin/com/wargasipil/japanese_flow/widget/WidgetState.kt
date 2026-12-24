package com.wargasipil.japanese_flow.widget

import java.util.Calendar
import java.util.TimeZone

/** The few calls [WidgetState] needs; SharedPreferences on the phone, a map in tests. */
interface KeyValue {
    fun getString(key: String): String?
    fun getInt(key: String, default: Int): Int
    fun getBoolean(key: String): Boolean
    fun edit(block: Editor.() -> Unit)

    interface Editor {
        fun putString(key: String, value: String?)
        fun putInt(key: String, value: Int)
        fun putBoolean(key: String, value: Boolean)
        fun removePrefix(prefix: String)
    }
}

/**
 * What one widget shows now, kept per widget id: the kana, whether its
 * romaji is revealed (Kana), the quiz question and pick, and today's score.
 */
class WidgetState(private val store: KeyValue, val id: Int) {
    private fun key(name: String) = "w$id.$name"

    val kana: String? get() = store.getString(key("kana"))

    /** The look-alike group shown (widgets E and F), by its id (`h11`). */
    val group: String? get() = store.getString(key("group"))
    val revealed: Boolean get() = store.getBoolean(key("revealed"))
    val choices: List<String>
        get() = store.getString(key("choices"))?.split("|")?.filter { it.isNotEmpty() } ?: emptyList()

    /** The picked choice, or -1 while the question is open. */
    val picked: Int get() = store.getInt(key("picked"), -1)

    /** Right answers and answered questions today ([day] from [dayKey]). */
    fun score(day: Int): Pair<Int, Int> =
        if (store.getInt(key("day"), -1) == day) {
            store.getInt(key("right"), 0) to store.getInt(key("total"), 0)
        } else {
            0 to 0
        }

    /** Shows [kana]: romaji hidden, a new open question with [choices]. */
    fun show(kana: String, choices: List<String>) = store.edit {
        putString(key("kana"), kana)
        putBoolean(key("revealed"), false)
        putString(key("choices"), choices.joinToString("|"))
        putInt(key("picked"), -1)
    }

    /**
     * Shows look-alike group [group]: a new open question whose answer is
     * [kana] and whose [choices] are the group's kana.
     */
    fun showGroup(group: String, kana: String, choices: List<String>) = store.edit {
        putString(key("group"), group)
        putString(key("kana"), kana)
        putBoolean(key("revealed"), false)
        putString(key("choices"), choices.joinToString("|"))
        putInt(key("picked"), -1)
    }

    fun setRevealed(on: Boolean) = store.edit { putBoolean(key("revealed"), on) }

    /**
     * Answers the open question with choice [index]. Returns whether it was
     * right, or null when the question was already answered or [index] is
     * out of range. The score starts again at 0 on a new [day].
     */
    fun answer(index: Int, answer: String, day: Int): Boolean? {
        val choices = choices
        if (picked >= 0 || index !in choices.indices) return null
        val right = choices[index] == answer
        val (r, t) = score(day)
        store.edit {
            putInt(key("picked"), index)
            putInt(key("day"), day)
            putInt(key("right"), r + if (right) 1 else 0)
            putInt(key("total"), t + 1)
        }
        return right
    }

    /** Forgets this widget (it was removed from the home screen). */
    fun clear() = store.edit { removePrefix("w$id.") }

    companion object {
        /** The local calendar day of [millis], like 2026354; changes at local midnight. */
        fun dayKey(millis: Long, zone: TimeZone = TimeZone.getDefault()): Int {
            val c = Calendar.getInstance(zone)
            c.timeInMillis = millis
            return c.get(Calendar.YEAR) * 1000 + c.get(Calendar.DAY_OF_YEAR)
        }
    }
}
