package com.reelpet.detection

import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.reelpet.validation.CandidateEvent

class TikTokAdapter : DetectionAdapter {

    override val targetPackage: String = "com.zhiliaoapp.musically"
    override val appName: String = "TikTok"

    private val pageCounter = FeedPageCounter()

    companion object {
        private val TIKTOK_CONTAINER_IDS = listOf(
            "com.zhiliaoapp.musically:id/viewpager",
            "com.zhiliaoapp.musically:id/feed_viewpager",
            "com.zhiliaoapp.musically:id/vertical_viewpager"
        )

    }

    override fun isShortVideoActive(rootNode: AccessibilityNodeInfo?): Boolean {
        if (rootNode == null) return false

        // Check for TikTok main vertical feed viewpager
        for (id in TIKTOK_CONTAINER_IDS) {
            val nodes = rootNode.findAccessibilityNodeInfosByViewId(id)
            if (nodes.isNotEmpty()) return true
        }

        // Check for presence of common feed interaction elements
        val likeNodes = rootNode.findAccessibilityNodeInfosByText("Like")
        val commentNodes = rootNode.findAccessibilityNodeInfosByText("Comment")
        val shareNodes = rootNode.findAccessibilityNodeInfosByText("Share")

        if (likeNodes.isNotEmpty() && (commentNodes.isNotEmpty() || shareNodes.isNotEmpty())) {
            return true
        }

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
            "TikTok utilizes custom OpenGL/Vulkan rendering surfaces that omit video overlays from standard View trees.",
            "Text captions and subtitles are burned into media stream textures on some Android builds.",
            "TikTok Live streams embed within the primary ViewPager feed and require secondary heuristic discrimination."
        )
    }
}

