package com.wargasipil.japanese_flow.widget

import kotlin.random.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Widgets E (Huruf mirip) and F (Bedakan): file reading, group picks, questions, score. */
class MiripPickTest {
    // Shaped like the "mirip" part lib/home_widgets/widget_pool_file.dart writes.
    private val file = """
        {"v":1,"kind":"tellApart","lang":"id","groups":["hiragana.basic"],
         "labels":{"tellApartAsk":"Mana yang {romaji}?"},
         "romaji":["a","o"],
         "kana":[{"k":"あ","r":"a","s":"h","o":"ア"},{"k":"お","r":"o","s":"h","o":"オ"}],
         "mirip":[
           {"id":"h0","s":"h","kind":"badan sama, beda di sini","tip":"お punya titik.",
            "kana":[{"k":"あ","r":"a"},{"k":"お","r":"o"}]},
           {"id":"h11","s":"h","kind":"badan sama, beda di sini","tip":"ね ikal.",
            "kana":[{"k":"ね","r":"ne"},{"k":"れ","r":"re"},{"k":"わ","r":"wa"}]},
           {"id":"k0","s":"k","kind":"arah goresan","tip":"シ naik.",
            "kana":[{"k":"シ","r":"shi"},{"k":"ン","r":"n"},{"k":"ツ","r":"tsu"},{"k":"ソ","r":"so"}]},
           {"id":"","kana":[]}
         ]}
    """.trimIndent()

    private val pool = WidgetPool.parse(file)!!
    private val groups = pool.mirip

    @Test
    fun readsTheGroupsOfThePoolFile() {
        assertEquals("tellApart", pool.kind)
        // The broken last entry is skipped.
        assertEquals(listOf("h0", "h11", "k0"), groups.map { it.id })
        val k0 = groups[2]
        assertTrue(k0.katakana)
        assertFalse(groups[0].katakana)
        assertEquals("arah goresan", k0.kind)
        assertEquals("シ naik.", k0.tip)
        assertEquals(listOf("shi", "n", "tsu", "so"), k0.kana.map { it.romaji })
    }

    @Test
    fun aFileWithoutGroupsHasNone() {
        val plain = WidgetPool.parse("""{"kind":"quiz","kana":[{"k":"あ","r":"a"}]}""")!!
        assertTrue(plain.mirip.isEmpty())
        val state = WidgetState(MapKeyValue(), 1)
        assertNull(MiripPick.current(state, plain.mirip))
    }

    @Test
    fun nextGroupNeverRepeatsAndReachesEveryGroup() {
        val random = Random(3)
        var current: String? = null
        val seen = mutableSetOf<String>()
        repeat(2000) {
            val next = MiripPick.next(groups, current, random)!!.id
            assertNotEquals(current, next)
            seen += next
            current = next
        }
        assertEquals(setOf("h0", "h11", "k0"), seen)
        assertEquals("h0", MiripPick.next(groups.take(1), "h0")!!.id)
        assertNull(MiripPick.next(emptyList(), null))
    }

    @Test
    fun theChoicesAreTheGroupsKanaWithTheAnswerAmongThem() {
        for (group in groups) {
            val answers = mutableSetOf<String>()
            repeat(300) {
                val (answer, choices) = MiripPick.question(group, Random(it))
                assertEquals(group.kana.map { k -> k.kana }.toSet(), choices.toSet())
                assertEquals(choices.size, choices.toSet().size)
                assertTrue(answer.kana in choices)
                assertTrue(answer in group.kana)
                answers += answer.kana
            }
            // Every kana of the group comes up as the answer.
            assertEquals(group.kana.map { it.kana }.toSet(), answers)
        }
    }

    @Test
    fun aGroupOfTwoGivesTwoChipsAndBigGroupsAtMostFour() {
        val two = MiripPick.question(groups[0], Random(1)).second
        assertEquals(2, two.size)
        val five = MiripEntry("x", false, "", "", "あいうえお".map { MiripKana(it.toString(), "") })
        repeat(100) {
            val (answer, choices) = MiripPick.question(five, Random(it))
            assertEquals(MiripPick.MAX_CHOICES, choices.size)
            assertTrue(answer.kana in choices)
        }
    }

    @Test
    fun advanceKeepsTheQuestionAndAnswersScorePerDay() {
        val store = MapKeyValue()
        val state = WidgetState(store, 9)
        val group = MiripPick.advance(state, groups, Random(5))!!
        assertEquals(group.id, state.group)
        // Not answered: the same group and question come back.
        val again = MiripPick.current(state, groups, Random(99))!!
        assertEquals(group.id, again.id)
        val answer = state.kana!!
        val right = state.choices.indexOf(answer)
        val wrong = state.choices.indices.first { it != right }

        assertEquals(true, state.answer(right, answer, 100))
        assertNull(state.answer(wrong, answer, 100))
        assertEquals(1 to 1, state.score(100))

        MiripPick.advance(state, groups, Random(6))
        val next = state.kana!!
        assertEquals(false, state.answer(state.choices.indices.first { state.choices[it] != next }, next, 100))
        assertEquals(1 to 2, state.score(100))
        // A new day starts at 0.
        assertEquals(0 to 0, state.score(101))
        // Other widgets keep their own state.
        assertNull(WidgetState(store, 10).group)
    }

    @Test
    fun aGroupThatLeftThePoolIsReplaced() {
        val state = WidgetState(MapKeyValue(), 2)
        state.showGroup("h5", "く", listOf("く", "へ"))
        val group = MiripPick.current(state, groups, Random(1))!!
        assertNotEquals("h5", group.id)
        assertTrue(group.kana.any { it.kana == state.kana })
    }
}
