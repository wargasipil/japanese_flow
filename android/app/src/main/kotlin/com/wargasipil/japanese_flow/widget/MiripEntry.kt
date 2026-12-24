package com.wargasipil.japanese_flow.widget

import org.json.JSONObject

/** One kana of a look-alike group. */
data class MiripKana(val kana: String, val romaji: String)

/**
 * A group of look-alike kana for widgets E and F, as Flutter wrote it in
 * the widget's pool file (`lib/mirip/`: the Mirip tab's groups). [kind] and
 * [tip] are already in the app's language; the drawing is a picture Flutter
 * made ahead ([MiripArt]).
 */
data class MiripEntry(
    /** `h0`..`h12`, `k0`..`k10`: also the picture's file name. */
    val id: String,
    val katakana: Boolean,
    /** How they look alike, lower case ("tambah goresan"). */
    val kind: String,
    val tip: String,
    val kana: List<MiripKana>,
) {
    companion object {
        /** Null for an entry without an id or kana. */
        fun parse(json: JSONObject): MiripEntry? {
            val id = json.optString("id")
            val list = json.optJSONArray("kana") ?: return null
            val kana = (0 until list.length()).map {
                val k = list.getJSONObject(it)
                MiripKana(k.getString("k"), k.optString("r"))
            }
            if (id.isEmpty() || kana.isEmpty()) return null
            return MiripEntry(
                id = id,
                katakana = json.optString("s") == "k",
                kind = json.optString("kind"),
                tip = json.optString("tip"),
                kana = kana,
            )
        }
    }
}
