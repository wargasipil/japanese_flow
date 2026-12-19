package com.wargasipil.japanese_flow.widget

import java.util.Calendar
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetStateTest {
    private val jakarta = TimeZone.getTimeZone("Asia/Jakarta")

    private fun millis(day: Int, hour: Int, minute: Int): Long =
        Calendar.getInstance(jakarta).apply {
            clear()
            set(2026, Calendar.DECEMBER, day, hour, minute)
        }.timeInMillis

    @Test
    fun dayChangesAtLocalMidnight() {
        val evening = WidgetState.dayKey(millis(20, 23, 59), jakarta)
        val night = WidgetState.dayKey(millis(21, 0, 1), jakarta)
        assertNotEquals(evening, night)
        assertEquals(evening, WidgetState.dayKey(millis(20, 0, 0), jakarta))
        // 23:59 in Jakarta is still the 20th although UTC is on the same day 16:59.
        assertEquals(2026 * 1000 + 354, evening)
    }

    @Test
    fun answersCountAndTheScoreResetsOnANewDay() {
        val state = WidgetState(MapKeyValue(), 1)
        val today = 2026354
        state.show("ね", listOf("re", "ne", "wa"))
        assertEquals(-1, state.picked)
        assertEquals(true, state.answer(1, "ne", today))
        assertEquals(1 to 1, state.score(today))
        // Answered: another tap does not count again.
        assertNull(state.answer(0, "ne", today))
        assertEquals(1 to 1, state.score(today))

        state.show("れ", listOf("re", "ne", "wa"))
        assertEquals(false, state.answer(2, "re", today))
        assertEquals(1, state.score(today).first)
        assertEquals(2, state.score(today).second)

        // Tomorrow the footer starts at 0 of 0, and counts from there.
        val tomorrow = today + 1
        assertEquals(0 to 0, state.score(tomorrow))
        state.show("わ", listOf("re", "ne", "wa"))
        assertEquals(true, state.answer(2, "wa", tomorrow))
        assertEquals(1 to 1, state.score(tomorrow))
    }

    @Test
    fun outOfRangeAnswerIsIgnored() {
        val state = WidgetState(MapKeyValue(), 1)
        state.show("ね", listOf("re", "ne", "wa"))
        assertNull(state.answer(3, "ne", 1))
        assertEquals(-1, state.picked)
    }

    @Test
    fun newKanaHidesTheRomajiAgain() {
        val state = WidgetState(MapKeyValue(), 1)
        state.show("か", listOf("ka", "ki", "ku"))
        state.setRevealed(true)
        assertTrue(state.revealed)
        state.show("き", listOf("ka", "ki", "ku"))
        assertFalse(state.revealed)
    }

    @Test
    fun eachWidgetIdHasItsOwnState() {
        val store = MapKeyValue()
        val a = WidgetState(store, 7)
        val b = WidgetState(store, 17)
        a.show("か", listOf("ka", "ki", "ku"))
        a.setRevealed(true)
        b.show("ア", listOf("a", "i", "u"))
        b.answer(0, "a", 5)
        assertEquals("か", a.kana)
        assertTrue(a.revealed)
        assertEquals(0 to 0, a.score(5))
        assertEquals("ア", b.kana)
        assertFalse(b.revealed)
        assertEquals(1 to 1, b.score(5))

        // Removing widget 7 leaves 17 (and its "w17." keys) alone.
        a.clear()
        assertNull(a.kana)
        assertEquals("ア", b.kana)
        assertEquals(1 to 1, b.score(5))
    }
}
