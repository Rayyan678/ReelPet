package com.reelpet.detection

import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.reelpet.validation.CandidateEvent

interface DetectionAdapter {
    val targetPackage: String
    val appName: String

    /**
     * Inspects the view hierarchy to determine if the user is in a dedicated short-form video feed.
     */
    fun isShortVideoActive(rootNode: AccessibilityNodeInfo?): Boolean

    /**
     * Processes an accessibility event and produces a CandidateEvent if sufficient signals exist.
     */
    fun processEvent(
        event: AccessibilityEvent,
        rootNode: AccessibilityNodeInfo?,
        sessionId: String
    ): CandidateEvent?

    /**
     * Technical limitations and known interface challenges for this adapter.
     */
    fun getTechnicalLimitations(): List<String>
}

