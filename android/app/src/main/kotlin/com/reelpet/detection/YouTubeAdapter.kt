package com.reelpet.detection

import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.reelpet.validation.CandidateEvent

class YouTubeAdapter : DetectionAdapter {

    override val targetPackage: String = "com.google.android.youtube"
    override val appName: String = "YouTube Shorts"

    private val pageCounter = FeedPageCounter()

    companion object {
        private val SHORTS_CONTAINER_IDS = listOf(
            "com.google.android.youtube:id/reel_player_page",
            "com.google.android.youtube:id/shorts_container",
            "com.google.android.youtube:id/reel_recycler",
            "com.google.android.youtube:id/reel_player",
            "com.google.android.youtube:id/shorts_player_fragment"
        )

    }

    override fun isShortVideoActive(rootNode: AccessibilityNodeInfo?): Boolean {
        if (rootNode == null) return false

        // Check for verified Shorts container IDs
        for (id in SHORTS_CONTAINER_IDS) {
            val nodes = rootNode.findAccessibilityNodeInfosByViewId(id)
            if (nodes.isNotEmpty()) return true
        }

        // Check for active Shorts bottom navigation button
        val shortsButtons = rootNode.findAccessibilityNodeInfosByText("Shorts")
        for (btn in shortsButtons) {
            if (btn.isSelected || btn.isFocused) return true
        }

        // Secondary check: presence of Shorts-specific action buttons
        val soundNodes = rootNode.findAccessibilityNodeInfosByText("sound")
        val remixNodes = rootNode.findAccessibilityNodeInfosByText("Remix")
        if (soundNodes.isNotEmpty() && remixNodes.isNotEmpty()) return true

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
            "YouTube runs dynamic A/B test variants altering Shorts layout containers.",
            "Scrolling rapidly through pre-cached Shorts may emit scroll events before child views update.",
            "Picture-in-picture (PiP) background playback leaves residual accessibility nodes requiring exclusion."
        )
    }
}

