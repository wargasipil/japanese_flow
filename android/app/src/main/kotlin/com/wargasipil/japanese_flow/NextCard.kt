package com.wargasipil.japanese_flow

import java.io.File

/**
 * The card picked ahead for the next screen-off. It is only used while its
 * file is unchanged: Flutter swaps in a whole new cards folder when the
 * settings change, and an old pick must not come back after that.
 */
class NextCard<T>(val file: File, private val stamp: Long, val value: T) {
    companion object {
        fun <T> of(file: File, value: T) = NextCard(file, file.lastModified(), value)
    }

    fun isFresh(): Boolean = file.isFile && file.lastModified() == stamp
}
