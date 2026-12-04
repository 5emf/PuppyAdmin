package com.pupdates.app

import org.junit.Assert.assertEquals
import org.junit.Test

/** The same groups and colours as the desktop's looks.py (LookTest). */
class LooksTest {
    @Test fun groupsAndOrder() {
        val phone = listOf("compose", "bot", "status", "updates", "tags", "games", "pet", "whitelist", "moderation", "settings")
        assertEquals(listOf("compose", "updates", "bot", "status", "moderation", "whitelist", "tags", "games", "pet", "settings"), Looks.ordered(phone))
        assertEquals(listOf("Post", "Discord", "Puppy Admin", "Play", "App"), Looks.grouped(phone).map { it.first })
        assertEquals("Discord", Looks.groupOf("moderation"))
        assertEquals(listOf("compose", "extra"), Looks.ordered(listOf("extra", "compose")))
    }

    @Test fun palettes() {
        assertEquals(Looks.KH_PALETTE, Looks.palette("Kingdom Hearts"))
        assertEquals(Looks.SAO, Looks.palette("Sword Art Online"))
        assertEquals(Looks.SAO, Looks.palette(""))
        assertEquals(0xFF0C1860.toInt(), Looks.KH_PALETTE.card)            // looks.KH["CARD"] on the desktop
        // red 150,18,28 x (160,175,225) = 94,12,24
        assertEquals(0xFF5E0C18.toInt(), Looks.shade(Looks.KH_SELECT))
    }
}
