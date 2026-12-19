package com.wargasipil.japanese_flow.widget

import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetPoolTest {
    // Shaped like the file lib/home_widgets/widget_pool_file.dart writes.
    private val file = """
        {"v":1,"kind":"word","lang":"en","groups":["katakana.basic"],
         "labels":{"reveal":"Show reading","quizWrong":"Almost! {kana} = {romaji}"},
         "romaji":["a","i","ka"],
         "kana":[
           {"k":"ア","r":"a","s":"k","o":"あ","w":"アイス","wr":"aisu","m":"ice cream"},
           {"k":"カ","r":"ka","s":"k","o":"か","w":"カメラ","wr":"kamera","m":"camera"}
         ]}
    """.trimIndent()

    @Test
    fun readsEntriesLabelsAndRomaji() {
        val pool = WidgetPool.parse(file)!!
        assertEquals("word", pool.kind)
        assertEquals("en", pool.lang)
        assertEquals(listOf("ア", "カ"), pool.entries.map { it.kana })
        val ka = pool.find("カ")!!
        assertTrue(ka.katakana)
        assertEquals("か", ka.hiragana)
        assertEquals("カ", ka.katakanaText)
        assertEquals("カメラ", ka.word)
        assertEquals("kamera", ka.wordRomaji)
        assertEquals("camera", ka.meaning)
        assertEquals(listOf("a", "i", "ka"), pool.allRomaji)
        assertEquals("Show reading", pool.labels["reveal"])
        assertNull(pool.find("サ"))
    }

    @Test
    fun brokenOrEmptyFilesAreNotPools() {
        assertNull(WidgetPool.parse("not json"))
        assertNull(WidgetPool.parse("""{"kana":[]}"""))
        assertNull(WidgetPool.parse("""{"labels":{}}"""))
    }

    @Test
    fun fallbackIsHiraganaDasarWithWords() {
        val words = File("../../assets/kana_words.json").readText()
        val id = WidgetPool.fallback(words, "id")
        assertEquals(46, id.entries.size)
        assertEquals(46, id.allRomaji.size)
        assertFalse(id.entries.any { it.katakana })
        val ka = id.find("か")!!
        assertEquals("ka", ka.romaji)
        assertEquals("カ", ka.other)
        assertEquals("かさ", ka.word)
        assertEquals("payung", ka.meaning)
        assertEquals("umbrella", WidgetPool.fallback(words, "en").find("か")!!.meaning)
        assertTrue(id.labels.isEmpty())
        // Without the words file the kana still work.
        assertEquals("", WidgetPool.fallback(null, "id").find("か")!!.word)
    }

    @Test
    fun defaultKanaMatchTheTable() {
        assertEquals(46, DefaultKana.basic.size)
        assertEquals("ん" to "n", DefaultKana.basic.last())
        assertEquals("を" to "wo", DefaultKana.basic[44])
        assertEquals(46, DefaultKana.basic.map { it.second }.toSet().size)
    }
}
