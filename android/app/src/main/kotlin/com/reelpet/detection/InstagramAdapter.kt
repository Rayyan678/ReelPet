package com.reelpet.detection

import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.reelpet.validation.CandidateEvent

class InstagramAdapter : DetectionAdapter {

    override val targetPackage: String = "com.instagram.android"
    override val appName: String = "Instagram Reels"

    private val pageCounter = FeedPageCounter()

    companion object {
        private val REEL_CONTAINER_IDS = listOf(
            "com.instagram.android:id/reel_viewer",
            "com.instagram.android:id/layout_clips_viewer",
            "com.instagram.android:id/clips_viewer",
            "com.instagram.android:id/clips_video_container",
            "com.instagram.android:id/clips_swipe_refresh_layout"
        )

    }

    override fun isShortVideoActive(rootNode: AccessibilityNodeInfo?): Boolean {
        if (rootNode == null) return false

        // Check for specific Reel container IDs
        for (id in REEL_CONTAINER_IDS) {
            val nodes = rootNode.findAccessibilityNodeInfosByViewId(id)
            if (nodes.isNotEmpty()) return true
        }

        // Secondary check: presence of "Original audio" or "Remix with" metadata
        val audioNodes = rootNode.findAccessibilityNodeInfosByText("Original audio")
        if (audioNodes.isNotEmpty()) return true

        val remixNodes = rootNode.findAccessibilityNodeInfosByText("Remix")
        if (remixNodes.isNotEmpty()) return true

        return false
    }

    override fun processEvent(
        event: AccessibilityEvent,
        rootNode: AccessibilityNodeInfo?,
        sessionId: String
    ): CandidateEvent? {
        if (event.eventType != AccessibilityEvent.TYPE_VIEW_SCROLLED) return null
        if (!isShortVideoActive(rootNode)) {
            pageCounter.reset()
            return null
        }
        return pageCandidate(event, sessionId, pageCounter)
    }

    override fun getTechnicalLimitations(): List<String> {
        return listOf(
            "Instagram aggressively obfuscates and changes resource IDs across weekly app releases.",
            "Accessibility tree updates are sometimes throttled by Instagram during fast fling gestures.",
            "Audio track title text is localized, requiring multi-lingual signature matching in global rollouts."
        )
    }
}

