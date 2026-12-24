package com.wargasipil.japanese_flow.widget

import kotlin.random.Random

/** The random choices of the look-alike widgets (E Huruf mirip, F Bedakan). */
object MiripPick {
    /** F shows at most this many kana chips. */
    const val MAX_CHOICES = 4

    /**
     * A uniformly random group of [groups], never [current] again when there
     * is more than one. Null only when there are none.
     */
    fun next(groups: List<MiripEntry>, current: String?, random: Random = Random.Default): MiripEntry? {
        if (groups.isEmpty()) return null
        val others = groups.filter { it.id != current }
        val from = if (others.isEmpty()) groups else others
        return from[random.nextInt(from.size)]
    }

    /**
     * A Bedakan question on [group]: one of its kana is the answer, the
     * choices are the group's kana (each once, at most [MAX_CHOICES], the
     * answer always among them) in random order.
     */
    fun question(group: MiripEntry, random: Random = Random.Default): Pair<MiripKana, List<String>> {
        val members = group.kana.distinctBy { it.kana }
        val answer = members[random.nextInt(members.size)]
        val others = members.filter { it != answer }.shuffled(random).take(MAX_CHOICES - 1)
        return answer to (others + answer).map { it.kana }.shuffled(random)
    }

    /** Moves widget [state] to a new group of [groups] with a new open question. */
    fun advance(state: WidgetState, groups: List<MiripEntry>, random: Random = Random.Default): MiripEntry? {
        val group = next(groups, state.group, random) ?: return null
        val (answer, choices) = question(group, random)
        state.showGroup(group.id, answer.kana, choices)
        return group
    }

    /** The group the widget shows now; a new one when it left the pool or has no question. */
    fun current(state: WidgetState, groups: List<MiripEntry>, random: Random = Random.Default): MiripEntry? =
        groups.firstOrNull { it.id == state.group }
            ?.takeIf { group -> state.choices.isNotEmpty() && group.kana.any { it.kana == state.kana } }
            ?: advance(state, groups, random)
}
