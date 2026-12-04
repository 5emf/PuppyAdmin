package com.pupdates.app

/**
 * Pupdates' two looks and how its sections are grouped: the same as the desktop's looks.py.
 * "Sword Art Online" = the original look (white card, round icons); "Kingdom Hearts" = the menu look
 * of Puppy Admin's and the companion's KH style (original, shapes only): dark navy, a MENU capsule,
 * the sections as dark slabs under group captions, the chosen one red with the glove, framed panels,
 * KH Menu / KH Gummi fonts. Pure data, no Android calls.
 */
object Looks {
    val STYLES = listOf("Sword Art Online", "Kingdom Hearts")
    const val KH = "Kingdom Hearts"

    val GROUPS = listOf(
        "Post" to listOf("compose", "updates"),
        "Discord" to listOf("bot", "status", "moderation", "whitelist"),
        "Puppy Admin" to listOf("tags"),
        "Play" to listOf("games", "pet"),
        "App" to listOf("settings"))

    fun grouped(available: Collection<String>): List<Pair<String, List<String>>> =
        GROUPS.map { (g, s) -> g to s.filter { it in available } }.filter { it.second.isNotEmpty() }

    fun ordered(available: Collection<String>): List<String> {
        val seen = grouped(available).flatMap { it.second }
        return seen + available.filter { it !in seen }
    }

    fun groupOf(section: String): String = GROUPS.firstOrNull { section in it.second }?.first ?: ""

    /** the colours MainActivity draws with */
    data class Palette(val card: Int, val field: Int, val line: Int, val strip: Int, val ink: Int, val dim: Int,
                       val accent: Int, val accentDark: Int, val good: Int, val bad: Int, val button: Int, val disabled: Int,
                       val hint: Int, val bg: Int)

    private fun c(v: Long) = v.toInt()

    val SAO = Palette(card = c(0xFFFBFBFB), field = c(0xFFFFFFFF), line = c(0xFFC8CCD4), strip = c(0xFFE6E7EA), ink = c(0xFF464646),
        dim = c(0xFF8A8D96), accent = c(0xFFF59B28), accentDark = c(0xFFD98618), good = c(0xFF3F9B56), bad = c(0xFFD0453A),
        button = c(0xFFF1F2F4), disabled = c(0xFFEEEEEF), hint = c(0xFFB4B7BE), bg = 0)

    // Puppy Admin's "Kingdom Hearts" theme preset; accent (selections) = the style's red
    val KH_PALETTE = Palette(card = c(0xFF0C1860), field = c(0xFF060A28), line = c(0xFF2858F0), strip = c(0xFF0A1450), ink = c(0xFFFFFFFF),
        dim = c(0xFFAABEF0), accent = c(0xFFB4202C), accentDark = c(0xFF96121C), good = c(0xFF5AE05A), bad = c(0xFFFF6B6B),
        button = c(0xFF1B2A80), disabled = c(0xFF101A50), hint = c(0xFF6070A8), bg = c(0xFF060A28))

    val KH_ACCENT = c(0xFF3C82FF)
    val KH_TITLE = c(0xFFFF8C28)
    val KH_GOLD = c(0xFFFFC828)
    val KH_CYAN = c(0xFF5AC8FF)
    val KH_DESC = c(0xFF82C8FF)
    val KH_SELECT = c(0xFF96121C)
    val KH_SELECT_EDGE = c(0xFFFF3C3C)

    fun palette(style: String) = if (style == KH) KH_PALETTE else SAO

    /** a colour times BUTTON_SHADE (160,175,225): the bottom of KH buttons */
    fun shade(color: Int): Int {
        val a = color ushr 24 and 0xFF
        val r = (color shr 16 and 0xFF) * 160 / 255
        val g = (color shr 8 and 0xFF) * 175 / 255
        val b = (color and 0xFF) * 225 / 255
        return (a shl 24) or (r shl 16) or (g shl 8) or b
    }
}
