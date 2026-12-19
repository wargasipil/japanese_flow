package com.wargasipil.japanese_flow

import java.io.File
import java.nio.file.Files
import kotlin.random.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CardPickerTest {
    private fun folder(vararg names: String): File {
        val dir = Files.createTempDirectory("cards").toFile()
        names.forEach { File(dir, it).writeText("x") }
        File(dir, "sub.png").mkdir()
        return dir
    }

    @Test
    fun listsOnlyPngFilesByName() {
        val dir = folder("h_ka.png", "h_a.png", "notes.txt", "k_ka.png.tmp")
        assertEquals(listOf("h_a.png", "h_ka.png"), CardPicker.list(dir).map { it.name })
    }

    @Test
    fun missingFolderHasNoCards() {
        assertTrue(CardPicker.list(File("/no/such/folder")).isEmpty())
        assertNull(CardPicker.pick(emptyList()))
    }

    @Test
    fun pickIsRandomOverAllCards() {
        val cards = CardPicker.list(folder("a.png", "b.png", "c.png"))
        val random = Random(42)
        val seen = (1..200).map { CardPicker.pick(cards, random)!!.name }.toSet()
        assertEquals(setOf("a.png", "b.png", "c.png"), seen)
    }
}
