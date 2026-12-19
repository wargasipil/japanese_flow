package com.wargasipil.japanese_flow.widget

import kotlin.random.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class KanaPickTest {
    private fun kana(k: String, r: String) = WidgetKana(k, r, false, WidgetKana.toKatakana(k))

    private val basic = DefaultKana.basic.map { (k, r) -> kana(k, r) }

    @Test
    fun nextNeverRepeatsAndReachesEveryKana() {
        val random = Random(7)
        var current: String? = null
        val seen = mutableSetOf<String>()
        repeat(5000) {
            val next = KanaPick.next(basic, current, random)!!.kana
            assertNotEquals(current, next)
            seen += next
            current = next
        }
        assertEquals(46, seen.size)
    }

    @Test
    fun twoKanaAlternate() {
        val two = listOf(kana("あ", "a"), kana("い", "i"))
        var current: String? = "あ"
        repeat(20) {
            current = KanaPick.next(two, current, Random(it))!!.kana
            assertEquals(if (it % 2 == 0) "い" else "あ", current)
        }
    }

    @Test
    fun oneKanaStaysAndEmptyGivesNull() {
        val one = listOf(kana("あ", "a"))
        assertEquals("あ", KanaPick.next(one, "あ")!!.kana)
        assertNull(KanaPick.next(emptyList(), null))
    }

    @Test
    fun quizHasThreeDistinctChoicesWithTheAnswer() {
        val romaji = basic.map { it.romaji }
        repeat(500) {
            val choices = KanaPick.quizChoices("ne", romaji, romaji, Random(it))
            assertEquals(3, choices.size)
            assertEquals(3, choices.toSet().size)
            assertTrue("ne" in choices)
        }
    }

    @Test
    fun quizOfASmallPoolFillsUpFromTheTable() {
        val table = listOf("a", "i", "u", "e", "o", "ka")
        // One kana: both other choices come from the table.
        val one = KanaPick.quizChoices("ka", listOf("ka"), table, Random(1))
        assertEquals(3, one.toSet().size)
        assertTrue("ka" in one)
        // Two kana: the other kana of the pool is always one of the choices.
        repeat(100) {
            val two = KanaPick.quizChoices("ka", listOf("ka", "u"), table, Random(it))
            assertEquals(3, two.toSet().size)
            assertTrue("ka" in two && "u" in two)
        }
    }

    @Test
    fun quizSkipsTheSameReadingTwice() {
        // じ and ぢ are both "ji": the wrong choices are never "ji" again.
        repeat(200) {
            val choices = KanaPick.quizChoices("ji", listOf("ji", "ji", "zu", "zu", "da"), emptyList(), Random(it))
            assertEquals(listOf("da", "ji", "zu"), choices.sorted())
        }
    }

    @Test
    fun currentKeepsTheKanaUntilItLeavesThePool() {
        val state = WidgetState(MapKeyValue(), 3)
        val pool = WidgetPool(basic, basic.map { it.romaji })
        val first = KanaPick.current(state, pool, Random(1))
        assertEquals(first, KanaPick.current(state, pool, Random(2)))
        assertEquals(3, state.choices.size)
        assertTrue(first.romaji in state.choices)
        // The widget's groups changed: its kana is gone, a new one comes.
        val other = WidgetPool(listOf(kana("ア", "a")), listOf("a"))
        assertEquals("ア", KanaPick.current(state, other, Random(3)).kana)
    }
}
