package com.wargasipil.japanese_flow.widget

/**
 * One kana a home-screen widget can show, with everything the four widgets
 * need, texts already in the app's language (Flutter wrote them).
 */
data class WidgetKana(
    /** The kana in its own script. */
    val kana: String,
    val romaji: String,
    /** True for katakana. */
    val katakana: Boolean,
    /** The same sound in the other script (Pasangan). */
    val other: String,
    /** An example word, its romaji and its meaning; empty when there is none. */
    val word: String = "",
    val wordRomaji: String = "",
    val meaning: String = "",
) {
    val hiragana: String get() = if (katakana) other else kana
    val katakanaText: String get() = if (katakana) kana else other

    companion object {
        /** In Unicode every katakana sits 0x60 after its hiragana. */
        fun toKatakana(hiragana: String): String =
            String(hiragana.map { it + 0x60 }.toCharArray())
    }
}
