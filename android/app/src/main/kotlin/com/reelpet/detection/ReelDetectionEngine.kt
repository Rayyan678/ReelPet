package com.reelpet.detection

import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.reelpet.storage.ReelRecord
import com.reelpet.validation.EventValidator

class ReelDetectionEngine(
    val validator: EventValidator = EventValidator(com.reelpet.validation.DuplicateFilter(debounceWindowMs = 0))
) {
    val instagramAdapter = InstagramAdapter()
    val youtubeAdapter = YouTubeAdapter()
    val tiktokAdapter = TikTokAdapter()

    private val adapters = mapOf(
        instagramAdapter.targetPackage to instagramAdapter,
        youtubeAdapter.targetPackage to youtubeAdapter,
        tiktokAdapter.targetPackage to tiktokAdapter
    )

    fun getAdapterForPackage(packageName: String): DetectionAdapter? {
        return adapters[packageName]
    }

    fun isConfiguredPackage(packageName: String?): Boolean {
        if (packageName == null) return false
        return adapters.containsKey(packageName)
    }

    fun evaluateEvent(
        packageName: String,
        event: AccessibilityEvent,
        rootNode: AccessibilityNodeInfo?,
        sessionId: String,
        currentForegroundApp: String?
    ): ReelRecord? {
        val adapter = adapters[packageName] ?: return null

        val candidate = adapter.processEvent(event, rootNode, sessionId) ?: return null

        // Pass candidate event through EventValidator
        return validator.validate(candidate, currentForegroundApp)
    }

    fun getAllTechnicalLimitations(): Map<String, List<String>> {
        return mapOf(
            instagramAdapter.appName to instagramAdapter.getTechnicalLimitations(),
            youtubeAdapter.appName to youtubeAdapter.getTechnicalLimitations(),
            tiktokAdapter.appName to tiktokAdapter.getTechnicalLimitations()
        )
    }
}

