package com.reelpet.validation

import java.util.concurrent.atomic.AtomicInteger

class DuplicateFilter(
    private val debounceWindowMs: Long = 850L
) {
    private val totalFilteredDuplicates = AtomicInteger(0)

    private val lastSeenTimestamps = mutableMapOf<String, Long>()
    private val lastSeenSignatures = mutableMapOf<String, String>()

    @Synchronized
    fun isDuplicate(packageName: String, signature: String, timestamp: Long): Boolean {
        val lastTs = lastSeenTimestamps[packageName] ?: 0L
        val lastSig = lastSeenSignatures[packageName]

        // 1. Debounce check: too fast transition for human swipe & video render
        if (timestamp - lastTs < debounceWindowMs) {
            totalFilteredDuplicates.incrementAndGet()
            return true
        }

        // 2. Exact signature check: if signature is non-empty and matches previous item
        if (signature.isNotEmpty() && lastSig != null && signature == lastSig) {
            totalFilteredDuplicates.incrementAndGet()
            return true
        }

        // Valid new event: update last seen
        lastSeenTimestamps[packageName] = timestamp
        if (signature.isNotEmpty()) {
            lastSeenSignatures[packageName] = signature
        }
        return false
    }

    fun getFilteredCount(): Int {
        return totalFilteredDuplicates.get()
    }

    @Synchronized
    fun reset() {
        totalFilteredDuplicates.set(0)
        lastSeenTimestamps.clear()
        lastSeenSignatures.clear()
    }
}

