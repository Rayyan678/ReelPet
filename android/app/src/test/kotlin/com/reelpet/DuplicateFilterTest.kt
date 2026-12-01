package com.reelpet

import com.reelpet.validation.DuplicateFilter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class DuplicateFilterTest {

    private lateinit var filter: DuplicateFilter

    @Before
    fun setUp() {
        filter = DuplicateFilter(debounceWindowMs = 800L)
    }

    @Test
    fun testFirstEventNotDuplicate() {
        val result = filter.isDuplicate(
            packageName = "com.instagram.android",
            signature = "author_anchor:12345;",
            timestamp = 1000L
        )
        assertFalse("First event should not be a duplicate", result)
        assertEquals(0, filter.getFilteredCount())
    }

    @Test
    fun testDebouncedFastEventIsDuplicate() {
        filter.isDuplicate(
            packageName = "com.instagram.android",
            signature = "sig_1",
            timestamp = 1000L
        )

        // Event arrives 200ms later (within 800ms debounce window)
        val isDup = filter.isDuplicate(
            packageName = "com.instagram.android",
            signature = "sig_2",
            timestamp = 1200L
        )

        assertTrue("Event within debounce window should be suppressed as duplicate", isDup)
        assertEquals(1, filter.getFilteredCount())
    }

    @Test
    fun testIdenticalSignatureIsDuplicateEvenAfterWindow() {
        filter.isDuplicate(
            packageName = "com.instagram.android",
            signature = "same_author_and_sound",
            timestamp = 1000L
        )

        // Arrives 2000ms later (outside debounce), but identical content signature
        val isDup = filter.isDuplicate(
            packageName = "com.instagram.android",
            signature = "same_author_and_sound",
            timestamp = 3000L
        )

        assertTrue("Identical content signature should be suppressed", isDup)
        assertEquals(1, filter.getFilteredCount())
    }

    @Test
    fun testDifferentPackagesDoNotCrossDebounce() {
        filter.isDuplicate(
            packageName = "com.instagram.android",
            signature = "sig_ig",
            timestamp = 1000L
        )

        val isYtDup = filter.isDuplicate(
            packageName = "com.google.android.youtube",
            signature = "sig_yt",
            timestamp = 1200L
        )

        assertFalse("Events from different apps should not block each other", isYtDup)
    }
}

