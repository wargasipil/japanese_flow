package com.wargasipil.japanese_flow.widget

import kotlin.random.Random

/** The random choices of the widgets. */
object KanaPick {
    /**
     * A uniformly random kana of [pool], never [current] again when the pool
     * has more than one. Null only for an empty pool.
     */
    fun next(pool: List<WidgetKana>, current: String?, random: Random = Random.Default): WidgetKana? {
        if (pool.isEmpty()) return null
        val others = pool.filter { it.kana != current }
        val from = if (others.isEmpty()) pool else others
        return from[random.nextInt(from.size)]
    }

    /**
     * Three different romaji in random order: [answer] and two others, from
     * the widget's [poolRomaji] first, then from [allRomaji] (the full table)
     * when the pool has fewer than two other readings.
     */
    fun quizChoices(
        answer: String,
        poolRomaji: List<String>,
        allRomaji: List<String>,
        random: Random = Random.Default,
    ): List<String> {
        val fromPool = poolRomaji.distinct().filter { it != answer }.shuffled(random)
        val fromTable = allRomaji.distinct().filter { it != answer && it !in fromPool }.shuffled(random)
        return ((fromPool + fromTable).take(2) + answer).shuffled(random)
    }

    /** Moves widget [state] to a new kana of [pool] with a new open question. */
    fun advance(state: WidgetState, pool: WidgetPool, random: Random = Random.Default): WidgetKana {
        val kana = next(pool.entries, state.kana, random) ?: pool.entries.first()
        state.show(kana.kana, quizChoices(kana.romaji, pool.entries.map { it.romaji }, pool.allRomaji, random))
        return kana
    }

    /** The kana the widget shows now; a new one when its kana left the pool. */
    fun current(state: WidgetState, pool: WidgetPool, random: Random = Random.Default): WidgetKana =
        pool.find(state.kana)?.takeIf { state.choices.size == 3 } ?: advance(state, pool, random)
}
