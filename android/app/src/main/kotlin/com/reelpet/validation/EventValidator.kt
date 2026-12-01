package com.reelpet.validation

import com.reelpet.storage.ReelRecord
import java.util.UUID
import java.util.concurrent.atomic.AtomicInteger

data class CandidateEvent(
    val packageName: String,
    val appName: String,
    val timestamp: Long = System.currentTimeMillis(),
    val sessionId: String,
    val adapterName: String,
    val isContainerActive: Boolean,
    val hasContentSignatureChanged: Boolean,
    val contentSignature: String,
    val isScrollSettled: Boolean,
    val rawNodeCount: Int = 0
)

class EventValidator(
    private val duplicateFilter: DuplicateFilter = DuplicateFilter()
) {
    private val totalRejected = AtomicInteger(0)

    fun getDuplicateFilter(): DuplicateFilter = duplicateFilter
    fun getRejectedCount(): Int = totalRejected.get()

    fun validate(candidate: CandidateEvent, currentForegroundPackage: String?): ReelRecord {
        val eventId = UUID.randomUUID().toString()

        // 1. Foreground Application Verification
        if (currentForegroundPackage != null && currentForegroundPackage != candidate.packageName) {
            totalRejected.incrementAndGet()
            return ReelRecord(
                eventId = eventId,
                packageName = candidate.packageName,
                appName = candidate.appName,
                timestamp = candidate.timestamp,
                detectionStatus = "REJECTED",
                confidence = "ZERO",
                detectionAdapter = candidate.adapterName,
                sessionId = candidate.sessionId,
                contentSignature = candidate.contentSignature,
                rejectionReason = "Foreground application mismatch (Current: $currentForegroundPackage, Expected: ${candidate.packageName})"
            )
        }

        // 2. Short Video Viewport Container Verification
        if (!candidate.isContainerActive) {
            totalRejected.incrementAndGet()
            return ReelRecord(
                eventId = eventId,
                packageName = candidate.packageName,
                appName = candidate.appName,
                timestamp = candidate.timestamp,
                detectionStatus = "REJECTED",
                confidence = "ZERO",
                detectionAdapter = candidate.adapterName,
                sessionId = candidate.sessionId,
                contentSignature = candidate.contentSignature,
                rejectionReason = "Event occurred outside verified short-form video viewport"
            )
        }

        // 3. Duplicate and Debounce Filter
        if (duplicateFilter.isDuplicate(candidate.packageName, candidate.contentSignature, candidate.timestamp)) {
            totalRejected.incrementAndGet()
            return ReelRecord(
                eventId = eventId,
                packageName = candidate.packageName,
                appName = candidate.appName,
                timestamp = candidate.timestamp,
                detectionStatus = "REJECTED",
                confidence = "ZERO",
                detectionAdapter = candidate.adapterName,
                sessionId = candidate.sessionId,
                contentSignature = candidate.contentSignature,
                rejectionReason = "Debounced duplicate event suppressed"
            )
        }

        // 4. Corroborated Confidence Classification
        return when {
            candidate.hasContentSignatureChanged && candidate.isScrollSettled -> {
                ReelRecord(
                    eventId = eventId,
                    packageName = candidate.packageName,
                    appName = candidate.appName,
                    timestamp = candidate.timestamp,
                    detectionStatus = "CONFIRMED",
                    confidence = "HIGH",
                    detectionAdapter = candidate.adapterName,
                    sessionId = candidate.sessionId,
                    contentSignature = candidate.contentSignature,
                    rejectionReason = null
                )
            }
            candidate.hasContentSignatureChanged -> {
                ReelRecord(
                    eventId = eventId,
                    packageName = candidate.packageName,
                    appName = candidate.appName,
                    timestamp = candidate.timestamp,
                    detectionStatus = "PROBABLE",
                    confidence = "MEDIUM",
                    detectionAdapter = candidate.adapterName,
                    sessionId = candidate.sessionId,
                    contentSignature = candidate.contentSignature,
                    rejectionReason = "Content signature updated but scroll settle event uncorroborated"
                )
            }
            candidate.isScrollSettled -> {
                ReelRecord(
                    eventId = eventId,
                    packageName = candidate.packageName,
                    appName = candidate.appName,
                    timestamp = candidate.timestamp,
                    detectionStatus = "PROBABLE",
                    confidence = "LOW",
                    detectionAdapter = candidate.adapterName,
                    sessionId = candidate.sessionId,
                    contentSignature = candidate.contentSignature,
                    rejectionReason = "Scroll settled but distinct content metadata remained unchanged"
                )
            }
            else -> {
                ReelRecord(
                    eventId = eventId,
                    packageName = candidate.packageName,
                    appName = candidate.appName,
                    timestamp = candidate.timestamp,
                    detectionStatus = "UNCLASSIFIED",
                    confidence = "ZERO",
                    detectionAdapter = candidate.adapterName,
                    sessionId = candidate.sessionId,
                    contentSignature = candidate.contentSignature,
                    rejectionReason = "Insufficient corroboration signals"
                )
            }
        }
    }

    fun reset() {
        totalRejected.set(0)
        duplicateFilter.reset()
    }
}

