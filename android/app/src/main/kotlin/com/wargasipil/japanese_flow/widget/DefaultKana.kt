package com.wargasipil.japanese_flow.widget

/**
 * Hiragana Dasar (46), the pool of a widget before Flutter wrote its file.
 * Same order and romaji as `KanaTable.basic` in lib/kana.dart.
 */
object DefaultKana {
    val basic: List<Pair<String, String>> = run {
        val kana = "あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわをん"
        val romaji = (
            "a i u e o ka ki ku ke ko sa shi su se so ta chi tsu te to " +
                "na ni nu ne no ha hi fu he ho ma mi mu me mo ya yu yo " +
                "ra ri ru re ro wa wo n"
            ).split(" ")
        kana.map { it.toString() }.zip(romaji)
    }
}
