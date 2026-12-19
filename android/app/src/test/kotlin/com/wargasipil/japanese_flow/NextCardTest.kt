package com.wargasipil.japanese_flow

import java.nio.file.Files
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class NextCardTest {
    @Test
    fun freshWhileTheFileIsUnchanged() {
        val dir = Files.createTempDirectory("cards").toFile()
        val file = java.io.File(dir, "h_ka.png").apply { writeText("x") }
        val next = NextCard.of(file, "bitmap")
        assertTrue(next.isFresh())
        file.setLastModified(file.lastModified() + 5_000)
        assertFalse(next.isFresh())
    }

    @Test
    fun staleOnceTheCardsAreRedrawn() {
        val dir = Files.createTempDirectory("cards").toFile()
        val file = java.io.File(dir, "h_ka.png").apply { writeText("x") }
        val next = NextCard.of(file, "bitmap")
        dir.deleteRecursively()
        assertFalse(next.isFresh())
    }
}
