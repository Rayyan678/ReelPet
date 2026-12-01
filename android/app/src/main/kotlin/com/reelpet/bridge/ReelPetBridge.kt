package com.reelpet.bridge

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import com.reelpet.MainActivity
import com.reelpet.R
import com.reelpet.detection.ReelDetectionEngine
import com.reelpet.monitoring.AppUsageMonitor
import com.reelpet.monitoring.ReelAccessibilityService
import com.reelpet.overlay.FloatingPetService
import com.reelpet.storage.EventRepository
import com.reelpet.storage.ReelRecord
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class ReelPetBridge private constructor() : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL = "com.reelpet/bridge"
        const val EVENT_CHANNEL = "com.reelpet/events"

        val instance: ReelPetBridge by lazy { ReelPetBridge() }
    }

    private var context: Context? = null
    private var methodChannel: MethodChannel? = null
    private var eventSink: EventChannel.EventSink? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    fun attach(context: Context, methodChannel: MethodChannel, eventChannel: EventChannel) {
        this.context = context.applicationContext
        this.methodChannel = methodChannel
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    fun detach() {
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        eventSink = null
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val ctx = context ?: run {
            result.error("NO_CONTEXT", "Android context is null", null)
            return
        }

        val repository = EventRepository.getInstance(ctx)
        val usageMonitor = AppUsageMonitor(ctx)

        when (call.method) {
            "getMonitoringStatus" -> {
                val accessibilityEnabled = isAccessibilityServiceEnabled(ctx)
                val usageGranted = usageMonitor.isUsagePermissionGranted()

                val installedMap = mapOf(
                    "com.instagram.android" to isAppInstalled(ctx, "com.instagram.android"),
                    "com.google.android.youtube" to isAppInstalled(ctx, "com.google.android.youtube"),
                    "com.zhiliaoapp.musically" to isAppInstalled(ctx, "com.zhiliaoapp.musically")
                )

                val payload = mapOf(
                    "isAccessibilityEnabled" to accessibilityEnabled,
                    "isUsageAccessGranted" to usageGranted,
                    "installedApps" to installedMap
                )
                result.success(payload)
            }

            "getTodaySummary" -> {
                val summary = repository.getTodaySummary()
                val usageMap = usageMonitor.getTodayUsageSeconds()
                var totalUsageSec = 0L
                for (v in usageMap.values) totalUsageSec += v

                val mutable = HashMap(summary)
                mutable["totalMonitoredSeconds"] = totalUsageSec
                mutable["currentForegroundApp"] = usageMonitor.getCurrentForegroundPackage() ?: "None"
                result.success(mutable)
            }

            "getRecentEvents" -> {
                val limit = call.argument<Int>("limit") ?: 50
                val events = repository.getRecentEvents(limit)
                result.success(events)
            }

            "getAppBreakdown" -> {
                val breakdown = repository.getAppBreakdown()
                result.success(breakdown)
            }

            "recordGroundTruth" -> {
                val sessionId = call.argument<String>("sessionId") ?: "manual_${System.currentTimeMillis()}"
                val packageName = call.argument<String>("packageName") ?: "com.instagram.android"
                val manualCount = call.argument<Int>("manualCount") ?: 0

                val evaluation = repository.recordGroundTruth(sessionId, packageName, manualCount)
                result.success(
                    mapOf(
                        "sessionId" to evaluation.sessionId,
                        "packageName" to evaluation.packageName,
                        "manualCount" to evaluation.manualCount,
                        "confirmedCount" to evaluation.confirmedCount,
                        "probableCount" to evaluation.probableCount,
                        "falsePositives" to evaluation.falsePositives,
                        "missedDetections" to evaluation.missedDetections,
                        "precision" to evaluation.precision,
                        "recall" to evaluation.recall
                    )
                )
            }

            "getGroundTruthReport" -> {
                val report = repository.getGroundTruthReport()
                result.success(report)
            }

            "exportEventsCsv" -> {
                val csv = repository.exportEventsAsCsv()
                result.success(csv)
            }

            "clearAllData" -> {
                repository.clearAllData()
                result.success(true)
            }

            "getTechnicalLimitations" -> {
                val engine = ReelDetectionEngine()
                result.success(engine.getAllTechnicalLimitations())
            }

            "getDailyHistory" -> {
                val days = call.argument<Int>("days") ?: 7
                val history = repository.getDailyHistory(days)
                result.success(history)
            }

            "getSessionHistory" -> {
                val limit = call.argument<Int>("limit") ?: 20
                val sessions = repository.getSessionHistory(limit)
                result.success(sessions)
            }

            "checkOverlayPermission" -> {
                val canDraw = Settings.canDrawOverlays(ctx)
                result.success(canDraw)
            }

            "requestOverlayPermission" -> {
                try {
                    val intent = Intent(
                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:${ctx.packageName}")
                    ).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    ctx.startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    try {
                        val fallback = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        ctx.startActivity(fallback)
                        result.success(true)
                    } catch (e2: Exception) {
                        result.error("OVERLAY_ERROR", e2.localizedMessage, null)
                    }
                }
            }

            "startFloatingPet" -> {
                if (!Settings.canDrawOverlays(ctx)) {
                    result.success(false)
                    return
                }
                val intent = Intent(ctx, FloatingPetService::class.java).apply {
                    action = FloatingPetService.ACTION_START
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    ctx.startForegroundService(intent)
                } else {
                    ctx.startService(intent)
                }
                result.success(true)
            }

            "stopFloatingPet" -> {
                val intent = Intent(ctx, FloatingPetService::class.java).apply {
                    action = FloatingPetService.ACTION_STOP
                }
                ctx.stopService(intent)
                result.success(true)
            }

            "isFloatingPetRunning" -> {
                result.success(FloatingPetService.isRunning)
            }

            "updateFloatingPetState" -> {
                val mood = call.argument<String>("mood") ?: "HAPPY"
                val count = call.argument<Int>("reelCount") ?: 0
                val energy = call.argument<Int>("energy") ?: 100
                FloatingPetService.updateState(ctx, mood, count, energy)
                result.success(true)
            }

            "openAppInfoSettings" -> {
                try {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:${ctx.packageName}")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    ctx.startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("INTENT_ERROR", e.localizedMessage, null)
                }
            }

            "checkNotificationPermission" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    val granted = ctx.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) ==
                            PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                } else {
                    result.success(true)
                }
            }

            "showBreakReminderNotification" -> {
                val title = call.argument<String>("title") ?: "Mindful Pause"
                val message = call.argument<String>("message") ?: "Lumi is feeling tired! Take a gentle break from reels."
                showNotification(ctx, title, message)
                result.success(true)
            }

            "requestAccessibility" -> {
                try {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    ctx.startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("INTENT_ERROR", e.localizedMessage, null)
                }
            }

            "requestUsageAccess" -> {
                try {
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    ctx.startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("INTENT_ERROR", e.localizedMessage, null)
                }
            }

            "injectSimulatedEvent" -> {
                // Allows developer testing of pipeline directly on device/emulator
                val pkg = call.argument<String>("packageName") ?: "com.instagram.android"
                val app = call.argument<String>("appName") ?: "Instagram Reels"
                val status = call.argument<String>("status") ?: "CONFIRMED"
                val conf = call.argument<String>("confidence") ?: "HIGH"
                val adapter = call.argument<String>("adapter") ?: "InstagramAdapter"
                val sess = call.argument<String>("sessionId") ?: "sim_session"

                val simulated = ReelRecord(
                    eventId = java.util.UUID.randomUUID().toString(),
                    packageName = pkg,
                    appName = app,
                    timestamp = System.currentTimeMillis(),
                    detectionStatus = status,
                    confidence = conf,
                    detectionAdapter = adapter,
                    sessionId = sess,
                    contentSignature = "sim_sig_${System.currentTimeMillis()}"
                )
                val ok = repository.insertEvent(simulated)
                if (ok) {
                    sendReelEvent(simulated)
                }
                result.success(ok)
            }

            // --- Phase 2: Virtual Pet System Methods ---

            "getPetState" -> {
                result.success(repository.getPetState())
            }

            "savePetState" -> {
                val state = call.argument<Map<String, Any>>("state") ?: emptyMap()
                result.success(repository.savePetState(state))
            }

            "getFoodInventory" -> {
                result.success(repository.getFoodInventory())
            }

            "setFoodItemCount" -> {
                val foodId = call.argument<String>("foodId") ?: ""
                val count = call.argument<Int>("count") ?: 0
                result.success(repository.setFoodItemCount(foodId, count))
            }

            "addCoinTransaction" -> {
                val id = call.argument<String>("id") ?: java.util.UUID.randomUUID().toString()
                val amount = call.argument<Int>("amount") ?: 0
                val reason = call.argument<String>("reason") ?: ""
                val type = call.argument<String>("type") ?: "EARNED"
                val ts = (call.argument<Number>("timestamp"))?.toLong() ?: System.currentTimeMillis()
                result.success(repository.addCoinTransaction(id, amount, reason, type, ts))
            }

            "getCoinTransactions" -> {
                val limit = call.argument<Int>("limit") ?: 50
                result.success(repository.getCoinTransactions(limit))
            }

            "getDailyQuests" -> {
                val dateStr = call.argument<String>("dateStr") ?: ""
                result.success(repository.getDailyQuests(dateStr))
            }

            "saveDailyQuests" -> {
                val quests = call.argument<List<Map<String, Any>>>("quests") ?: emptyList()
                result.success(repository.saveDailyQuests(quests))
            }

            "updateQuestProgress" -> {
                val questId = call.argument<String>("questId") ?: ""
                val dateStr = call.argument<String>("dateStr") ?: ""
                val progress = call.argument<Int>("progress") ?: 0
                val isCompleted = call.argument<Boolean>("isCompleted") ?: false
                result.success(repository.updateQuestProgress(questId, dateStr, progress, isCompleted))
            }

            "claimQuest" -> {
                val questId = call.argument<String>("questId") ?: ""
                val dateStr = call.argument<String>("dateStr") ?: ""
                result.success(repository.claimQuest(questId, dateStr))
            }

            "getAchievements" -> {
                result.success(repository.getAchievements())
            }

            "saveAchievements" -> {
                val list = call.argument<List<Map<String, Any>>>("achievements") ?: emptyList()
                result.success(repository.saveAchievements(list))
            }

            "unlockAchievement" -> {
                val id = call.argument<String>("achievementId") ?: ""
                val ts = (call.argument<Number>("timestamp"))?.toLong() ?: System.currentTimeMillis()
                result.success(repository.unlockAchievement(id, ts))
            }

            "getPurchasedItems" -> {
                result.success(repository.getPurchasedItems())
            }

            "recordPurchasedItem" -> {
                val itemId = call.argument<String>("itemId") ?: ""
                val category = call.argument<String>("category") ?: ""
                val ts = (call.argument<Number>("timestamp"))?.toLong() ?: System.currentTimeMillis()
                result.success(repository.recordPurchasedItem(itemId, category, ts))
            }

            "recordSleepSession" -> {
                val sessId = call.argument<String>("sessionId") ?: java.util.UUID.randomUUID().toString()
                val start = (call.argument<Number>("startTime"))?.toLong() ?: System.currentTimeMillis()
                val end = (call.argument<Number>("endTime"))?.toLong() ?: System.currentTimeMillis()
                val dur = (call.argument<Number>("durationSeconds"))?.toLong() ?: 0L
                val restored = call.argument<Int>("energyRestored") ?: 0
                result.success(repository.recordSleepSession(sessId, start, end, dur, restored))
            }

            "getSleepSessions" -> {
                val limit = call.argument<Int>("limit") ?: 20
                result.success(repository.getSleepSessions(limit))
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        this.eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun sendReelEvent(record: ReelRecord) {
        val payload = mapOf(
            "type" to "reel_event",
            "eventId" to record.eventId,
            "packageName" to record.packageName,
            "appName" to record.appName,
            "timestamp" to record.timestamp,
            "detectionStatus" to record.detectionStatus,
            "confidence" to record.confidence,
            "detectionAdapter" to record.detectionAdapter,
            "sessionId" to record.sessionId,
            "contentSignature" to record.contentSignature,
            "rejectionReason" to record.rejectionReason
        )
        postEvent(payload)
    }

    fun sendServiceStatus(isActive: Boolean) {
        postEvent(
            mapOf(
                "type" to "service_status",
                "isActive" to isActive
            )
        )
    }

    fun sendAppSwitched(packageName: String, sessionId: String) {
        postEvent(
            mapOf(
                "type" to "app_switched",
                "packageName" to packageName,
                "sessionId" to sessionId
            )
        )
    }

    private fun postEvent(data: Map<String, Any?>) {
        mainHandler.post {
            try {
                eventSink?.success(data)
            } catch (_: Exception) {}
        }
    }

    private fun isAccessibilityServiceEnabled(context: Context): Boolean {
        if (ReelAccessibilityService.isServiceActive) return true

        val expected = "${context.packageName}/${context.packageName}.monitoring.ReelAccessibilityService"
        val enabledServices = Settings.Secure.getString(
            context.contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        return enabledServices.contains(expected) ||
                enabledServices.contains("${context.packageName}/.monitoring.ReelAccessibilityService") ||
                enabledServices.contains("ReelAccessibilityService")
    }

    private fun isAppInstalled(context: Context, packageName: String): Boolean {
        val pm = context.packageManager
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getApplicationInfo(packageName, PackageManager.ApplicationInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                pm.getApplicationInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun showNotification(context: Context, title: String, message: String) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val channelId = "reelpet_reminders"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "ReelPet Reminders",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Break reminders and focus interventions"
                enableVibration(true)
            }
            nm.createNotificationChannel(channel)
        }

        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, channelId)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        val notification = builder
            .setContentTitle(title)
            .setContentText(message)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()

        nm.notify((System.currentTimeMillis() % 100000).toInt(), notification)
    }
}

