package com.reelpet.monitoring

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.view.accessibility.AccessibilityEvent
import com.reelpet.bridge.ReelPetBridge
import com.reelpet.detection.ReelDetectionEngine
import com.reelpet.storage.EventRepository
import java.util.UUID

class ReelAccessibilityService : AccessibilityService() {

    companion object {
        var isServiceActive: Boolean = false
            private set
    }

    private lateinit var detectionEngine: ReelDetectionEngine
    private lateinit var eventRepository: EventRepository
    private lateinit var usageMonitor: AppUsageMonitor

    private var currentPackage: String? = null
    private var currentSessionId: String = UUID.randomUUID().toString()

    override fun onServiceConnected() {
        super.onServiceConnected()
        isServiceActive = true

        detectionEngine = ReelDetectionEngine()
        eventRepository = EventRepository.getInstance(this)
        usageMonitor = AppUsageMonitor(this)

        // Configure accessibility service strictly for permitted packages and event types
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                    AccessibilityEvent.TYPE_VIEW_SCROLLED or
                    AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            notificationTimeout = 80
            packageNames = arrayOf(
                "com.instagram.android",
                "com.google.android.youtube",
                "com.zhiliaoapp.musically"
            )
            flags = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS or
                    AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS
        }
        serviceInfo = info

        ReelPetBridge.instance.sendServiceStatus(true)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        val pkgName = event.packageName?.toString() ?: return

        // 1. Strict package filtering
        if (!detectionEngine.isConfiguredPackage(pkgName)) return

        // 2. Session tracking on application switch
        if (pkgName != currentPackage) {
            currentPackage = pkgName
            currentSessionId = UUID.randomUUID().toString()
            ReelPetBridge.instance.sendAppSwitched(pkgName, currentSessionId)
        }

        if (event.eventType != AccessibilityEvent.TYPE_VIEW_SCROLLED) return
        val rootNode = rootInActiveWindow
        val verifiedForeground = usageMonitor.getCurrentForegroundPackage() ?: pkgName

        // 3. Evaluate via Detection Engine & Validators
        val record = detectionEngine.evaluateEvent(
            packageName = pkgName,
            event = event,
            rootNode = rootNode,
            sessionId = currentSessionId,
            currentForegroundApp = verifiedForeground
        )

        // 4. Record to persistent database
        if (record != null) {
            var nextCount: Int? = null
            if (record.detectionStatus == "CONFIRMED") {
                val confirmed = eventRepository.getTodaySummary().getValue("confirmedCount") as Int
                val budget = eventRepository.getPetState().getValue("dailyBudget") as Int
                nextCount = confirmed + 1
                if (confirmed >= budget) {
                    if (performGlobalAction(GLOBAL_ACTION_BACK)) {
                        android.widget.Toast.makeText(
                            this, "Daily reel limit reached ($budget).", android.widget.Toast.LENGTH_SHORT
                        ).show()
                    }
                    return
                }
            }
            val inserted = eventRepository.insertEvent(record)
            if (inserted) {
                nextCount?.let { count ->
                    val instagram = pkgName == "com.instagram.android"
                    val anchor = if (instagram) {
                        rootNode?.findAccessibilityNodeInfosByViewId("com.instagram.android:id/like_button")
                            ?.firstOrNull { it.isVisibleToUser }
                            ?.let { node -> android.graphics.Rect().also(node::getBoundsInScreen) }
                            ?.takeIf { it.left > resources.displayMetrics.widthPixels / 2 }
                    } else null
                    com.reelpet.overlay.FloatingPetService.updateReelCount(count, instagram, anchor)
                }
                // 5. Notify Flutter bridge in real time
                ReelPetBridge.instance.sendReelEvent(record)
            }
        }
    }

    override fun onInterrupt() {
        currentPackage = null
    }

    override fun onDestroy() {
        isServiceActive = false
        ReelPetBridge.instance.sendServiceStatus(false)
        super.onDestroy()
    }
}

