package com.wargasipil.japanese_flow.widget

/** [KeyValue] in a map, for tests. */
class MapKeyValue : KeyValue {
    val map = mutableMapOf<String, Any?>()

    override fun getString(key: String) = map[key] as String?
    override fun getInt(key: String, default: Int) = map[key] as Int? ?: default
    override fun getBoolean(key: String) = map[key] as Boolean? ?: false

    override fun edit(block: KeyValue.Editor.() -> Unit) {
        object : KeyValue.Editor {
            override fun putString(key: String, value: String?) {
                map[key] = value
            }

            override fun putInt(key: String, value: Int) {
                map[key] = value
            }

            override fun putBoolean(key: String, value: Boolean) {
                map[key] = value
            }

            override fun removePrefix(prefix: String) {
                map.keys.removeAll { it.startsWith(prefix) }
            }
        }.block()
    }
}
