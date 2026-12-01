package com.reelpet

import com.reelpet.detection.FeedPageCounter
import org.junit.Assert.*
import org.junit.Test

class FeedPageCounterTest {
    @Test fun indexedSwipesIncludeFastAndReverseTransitions() {
        val counter = FeedPageCounter()
        assertEquals(1L, counter.advance("feed", 6, 100))
        assertNull(counter.advance("feed", 6, 120000))
        assertEquals(2L, counter.advance("feed", 7, 120050))
        assertEquals(3L, counter.advance("feed", 6, 120110))
    }

    @Test fun mergesUnindexedScrollBurstsAndResetsOnFeedChange() {
        val counter = FeedPageCounter()
        assertEquals(1L, counter.advance("feed", -1, 100))
        assertNull(counter.advance("feed", -1, 140))
        assertEquals(2L, counter.advance("feed", -1, 60000))
        assertEquals(3L, counter.advance("other", -1, 60001))
    }
}
