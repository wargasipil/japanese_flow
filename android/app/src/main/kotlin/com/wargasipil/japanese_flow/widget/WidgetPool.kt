package com.wargasipil.japanese_flow.widget

import org.json.JSONObject

/**
 * The kana of one widget, read from `files/widgets/<id>.json`. Flutter writes
 * that file (the single source of truth: groups, words, texts from the ARB
 * files); Kotlin only reads it and picks.
 *
 * File: `{"v":1, "kind":"quiz", "lang":"id", "groups":[...],
 * "labels":{key: text}, "romaji":[every romaji of the tables],
 * "kana":[{"k","r","s":"h|k","o","w","wr","m"}]}`, plus for the look-alike
 * widgets `"mirip":[{"id","s","kind","tip","kana":[{"k","r"}]}]`.
 */
class WidgetPool(
    val entries: List<WidgetKana>,
    /** Every romaji of the full table, for quiz choices of a small pool. */
    val allRomaji: List<String>,
    /** Texts by key; a missing key falls back to Android string resources. */
    val labels: Map<String, String> = emptyMap(),
    val kind: String? = null,
    val lang: String? = null,
    /** The look-alike groups (widgets E and F); empty for the others. */
    val mirip: List<MiripEntry> = emptyList(),
) {
    fun find(kana: String?): WidgetKana? = entries.firstOrNull { it.kana == kana }

    companion object {
        /** Null when the text is not a usable pool file (broken, or no kana). */
        fun parse(text: String): WidgetPool? = try {
            val json = JSONObject(text)
            val list = json.getJSONArray("kana")
            val entries = (0 until list.length()).map { i ->
                val e = list.getJSONObject(i)
                WidgetKana(
                    kana = e.getString("k"),
                    romaji = e.getString("r"),
                    katakana = e.optString("s") == "k",
                    other = e.optString("o"),
                    word = e.optString("w"),
                    wordRomaji = e.optString("wr"),
                    meaning = e.optString("m"),
                )
            }
            val romaji = json.optJSONArray("romaji")
            val labels = json.optJSONObject("labels")
            if (entries.isEmpty()) {
                null
            } else {
                WidgetPool(
                    entries = entries,
                    allRomaji = if (romaji == null) {
                        emptyList()
                    } else {
                        (0 until romaji.length()).map { romaji.getString(it) }
                    },
                    labels = labels?.keys()?.asSequence()
                        ?.associateWith { labels.getString(it) }
                        ?: emptyMap(),
                    kind = json.optString("kind").ifEmpty { null },
                    lang = json.optString("lang").ifEmpty { null },
                    mirip = json.optJSONArray("mirip")?.let { list ->
                        (0 until list.length()).mapNotNull { MiripEntry.parse(list.getJSONObject(it)) }
                    } ?: emptyList(),
                )
            }
        } catch (e: Exception) {
            null
        }

        /**
         * The pool of a widget with no file yet: Hiragana Dasar, words from
         * the app's `kana_words.json` (when given) in [lang], no labels.
         */
        fun fallback(wordsJson: String?, lang: String): WidgetPool {
            val words = wordsJson?.let { parseWords(it) } ?: emptyMap()
            val entries = DefaultKana.basic.map { (kana, romaji) ->
                val word = words[kana]
                WidgetKana(
                    kana = kana,
                    romaji = romaji,
                    katakana = false,
                    other = WidgetKana.toKatakana(kana),
                    word = word?.word ?: "",
                    wordRomaji = word?.reading ?: "",
                    meaning = (if (lang == "en") word?.en else word?.id) ?: "",
                )
            }
            return WidgetPool(entries, DefaultKana.basic.map { it.second }.distinct())
        }

        data class Word(val word: String, val reading: String, val id: String, val en: String)

        /** `assets/kana_words.json`: `{kana: {"w","r","id","en"}}`. */
        fun parseWords(text: String): Map<String, Word> = try {
            val json = JSONObject(text)
            json.keys().asSequence().associateWith { key ->
                val w = json.getJSONObject(key)
                Word(w.optString("w"), w.optString("r"), w.optString("id"), w.optString("en"))
            }
        } catch (e: Exception) {
            emptyMap()
        }
    }
}
