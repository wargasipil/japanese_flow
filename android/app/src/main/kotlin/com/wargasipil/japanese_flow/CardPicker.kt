package com.wargasipil.japanese_flow

import java.io.File
import kotlin.random.Random

/** Picks the next lock-screen card: purely random from the folder (San's choice). */
object CardPicker {
    /** The finished card PNGs in [dir], by name; empty when there are none. */
    fun list(dir: File): List<File> =
        dir.listFiles { f -> f.isFile && f.name.endsWith(".png") }
            ?.sortedBy { it.name }
            ?: emptyList()

    fun pick(cards: List<File>, random: Random = Random.Default): File? =
        if (cards.isEmpty()) null else cards[random.nextInt(cards.size)]
}
