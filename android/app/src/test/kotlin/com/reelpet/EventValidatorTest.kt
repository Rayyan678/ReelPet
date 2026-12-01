package com.reelpet

import com.reelpet.validation.CandidateEvent
import com.reelpet.validation.DuplicateFilter
import com.reelpet.validation.EventValidator
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertNotNull
import org.junit.Before
import org.junit.Test

class EventValidatorTest {

    private lateinit var validator: EventValidator

    @Before
    fun setUp() {
        validator = EventValidator(DuplicateFilter(debounceWindowMs = 500L))
    }

    @Test
    fun testForegroundMismatchRejection() {
        val candidate = CandidateEvent(
            packageName = "com.instagram.android",
            appName = "Instagram Reels",
            timestamp = 1000L,
            sessionId = "sess_1",
            adapterName = "InstagramAdapter",
            isContainerActive = true,
            hasContentSignatureChanged = true,
            contentSignature = "sig_1",
            isScrollSettled = true
        )

        // Active foreground app is YouTube, but candidate claims Instagram
        val record = validator.validate(candidate, currentForegroundPackage = "com.google.android.youtube")

        assertEquals("REJECTED", record.detectionStatus)
        assertEquals("ZERO", record.confidence)
        assertNotNull(record.rejectionReason)
        assertEquals(1, validator.getRejectedCount())
    }

    @Test
    fun testOutsideContainerRejection() {
        val candidate = CandidateEvent(
            packageName = "com.instagram.android",
            appName = "Instagram Reels",
            timestamp = 1000L,
            sessionId = "sess_1",
            adapterName = "InstagramAdapter",
            isContainerActive = false, // Not in reels viewport
            hasContentSignatureChanged = true,
            contentSignature = "sig_1",
            isScrollSettled = true
        )

        val record = validator.validate(candidate, currentForegroundPackage = "com.instagram.android")

        assertEquals("REJECTED", record.detectionStatus)
        assertEquals(1, validator.getRejectedCount())
    }

    @Test
    fun testConfirmedStatusWhenCorroborated() {
        val candidate = CandidateEvent(
            packageName = "com.instagram.android",
            appName = "Instagram Reels",
            timestamp = 1000L,
            sessionId = "sess_1",
            adapterName = "InstagramAdapter",
            isContainerActive = true,
            hasContentSignatureChanged = true,
            contentSignature = "sig_author_A",
            isScrollSettled = true
        )

        val record = validator.validate(candidate, currentForegroundPackage = "com.instagram.android")

        assertEquals("CONFIRMED", record.detectionStatus)
        assertEquals("HIGH", record.confidence)
        assertNull("Confirmed event should have no rejection reason", record.rejectionReason)
    }

    @Test
    fun testProbableStatusWhenScrollSettledOnly() {
        val candidate = CandidateEvent(
            packageName = "com.google.android.youtube",
            appName = "YouTube Shorts",
            timestamp = 2000L,
            sessionId = "sess_2",
            adapterName = "YouTubeAdapter",
            isContainerActive = true,
            hasContentSignatureChanged = false, // Signature hasn't changed
            contentSignature = "same_sig",
            isScrollSettled = true
        )

        val record = validator.validate(candidate, currentForegroundPackage = "com.google.android.youtube")

        assertEquals("PROBABLE", record.detectionStatus)
        assertEquals("LOW", record.confidence)
    }

    @Test
    fun testProbableStatusWhenSignatureChangedOnly() {
        val candidate = CandidateEvent(
            packageName = "com.zhiliaoapp.musically",
            appName = "TikTok",
            timestamp = 3000L,
            sessionId = "sess_3",
            adapterName = "TikTokAdapter",
            isContainerActive = true,
            hasContentSignatureChanged = true,
            contentSignature = "new_sound_sig",
            isScrollSettled = false // Scroll not settled yet
        )

        val record = validator.validate(candidate, currentForegroundPackage = "com.zhiliaoapp.musically")

        assertEquals("PROBABLE", record.detectionStatus)
        assertEquals("MEDIUM", record.confidence)
    }

    @Test
    fun testUnclassifiedWhenNoSignalsCorroborated() {
        val candidate = CandidateEvent(
            packageName = "com.instagram.android",
            appName = "Instagram Reels",
            timestamp = 4000L,
            sessionId = "sess_4",
            adapterName = "InstagramAdapter",
            isContainerActive = true,
            hasContentSignatureChanged = false,
            contentSignature = "",
            isScrollSettled = false
        )

        val record = validator.validate(candidate, currentForegroundPackage = "com.instagram.android")

        assertEquals("UNCLASSIFIED", record.detectionStatus)
        assertEquals("ZERO", record.confidence)
    }
}

