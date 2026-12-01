package com.reelpet.detection

import android.graphics.Rect
import android.os.Build
import android.view.accessibility.AccessibilityEvent
import com.reelpet.validation.CandidateEvent
import kotlin.math.abs

internal class FeedPageCounter {
    private var lastSession = ""
    private var lastIndex = -1
    private var lastMotion = -1L
    private var sequence = 0L

    fun reset() {
        lastIndex = -1
        lastMotion = -1
    }

    fun advance(session: String, index: Int, time: Long): Long? {
        if (session != lastSession) {
            reset()
            lastSession = session
        }
        val newPage = if (index >= 0) {
            index != lastIndex
        } else {
            lastMotion < 0 || time - lastMotion > 180
        }
        lastMotion = time
        lastIndex = index
        return if (newPage) ++sequence else null
    }
}

internal fun DetectionAdapter.pageCandidate(
    event: AccessibilityEvent, session: String, counter: FeedPageCounter
): CandidateEvent? {
    val source = event.source ?: return null
    val id = source.viewIdResourceName.orEmpty().substringAfterLast('/').lowercase()
    val type = source.className.toString()
    val bounds = Rect().also(source::getBoundsInScreen)
    val display = android.content.res.Resources.getSystem().displayMetrics
    if (bounds.height() < display.heightPixels * 0.55 || bounds.width() < display.widthPixels * 0.75) return null
    if (listOf("comment", "reply", "sheet").any(id::contains)) return null
    val pager = type.contains("Pager") || listOf("pager", "clips", "reel", "shorts").any(id::contains)
    if (!pager && !type.contains("Recycler") && !type.contains("ListView")) return null
    if (Build.VERSION.SDK_INT >= 28 && abs(event.scrollDeltaX) > abs(event.scrollDeltaY)) return null
    val index = event.fromIndex.takeIf { it >= 0 && it == event.toIndex } ?: -1
    val sequence = counter.advance(session, index, event.eventTime) ?: return null
    return CandidateEvent(
        packageName = targetPackage, appName = appName, sessionId = session,
        adapterName = javaClass.simpleName, isContainerActive = true,
        hasContentSignatureChanged = true, isScrollSettled = true,
        contentSignature = "page:$session:$sequence"
    )
}
