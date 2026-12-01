package com.reelpet.storage

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.util.Log
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

data class ReelRecord(
    val eventId: String,
    val packageName: String,
    val appName: String,
    val timestamp: Long,
    val detectionStatus: String, // CONFIRMED, PROBABLE, UNCLASSIFIED, REJECTED
    val confidence: String,       // HIGH, MEDIUM, LOW, ZERO
    val detectionAdapter: String, // InstagramAdapter, YouTubeAdapter, TikTokAdapter
    val sessionId: String,
    val contentSignature: String = "",
    val rejectionReason: String? = null
)

data class GroundTruthEvaluation(
    val sessionId: String,
    val packageName: String,
    val manualCount: Int,
    val confirmedCount: Int,
    val probableCount: Int,
    val falsePositives: Int,
    val missedDetections: Int,
    val precision: Double,
    val recall: Double
)

class EventRepository private constructor(context: Context) :
    SQLiteOpenHelper(context.applicationContext, DATABASE_NAME, null, DATABASE_VERSION) {

    companion object {
        const val DATABASE_NAME = "reelpet_events.db"
        const val DATABASE_VERSION = 2

        const val TABLE_EVENTS = "events"
        const val COL_EVENT_ID = "event_id"
        const val COL_PACKAGE_NAME = "package_name"
        const val COL_APP_NAME = "app_name"
        const val COL_TIMESTAMP = "timestamp"
        const val COL_STATUS = "detection_status"
        const val COL_CONFIDENCE = "confidence"
        const val COL_ADAPTER = "detection_adapter"
        const val COL_SESSION_ID = "session_id"
        const val COL_SIGNATURE = "content_signature"
        const val COL_REJECTION_REASON = "rejection_reason"

        const val TABLE_GROUND_TRUTH = "ground_truth_sessions"
        const val COL_GT_SESSION_ID = "session_id"
        const val COL_GT_PACKAGE = "package_name"
        const val COL_GT_TIMESTAMP = "timestamp"
        const val COL_GT_MANUAL = "manual_count"
        const val COL_GT_CONFIRMED = "confirmed_count"
        const val COL_GT_PROBABLE = "probable_count"

        // Virtual Pet System Tables (Phase 2)
        const val TABLE_PET_STATE = "pet_state"
        const val TABLE_FOOD_INVENTORY = "food_inventory"
        const val TABLE_COIN_TRANSACTIONS = "coin_transactions"
        const val TABLE_DAILY_QUESTS = "daily_quests"
        const val TABLE_ACHIEVEMENTS = "achievements"
        const val TABLE_PURCHASED_ITEMS = "purchased_items"
        const val TABLE_SLEEP_SESSIONS = "sleep_sessions"
        private const val TAG = "EventRepository"

        @Volatile
        private var instance: EventRepository? = null

        fun getInstance(context: Context): EventRepository {
            return instance ?: synchronized(this) {
                instance ?: EventRepository(context).also { instance = it }
            }
        }
    }

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE $TABLE_EVENTS (
                $COL_EVENT_ID TEXT PRIMARY KEY,
                $COL_PACKAGE_NAME TEXT NOT NULL,
                $COL_APP_NAME TEXT NOT NULL,
                $COL_TIMESTAMP INTEGER NOT NULL,
                $COL_STATUS TEXT NOT NULL,
                $COL_CONFIDENCE TEXT NOT NULL,
                $COL_ADAPTER TEXT NOT NULL,
                $COL_SESSION_ID TEXT NOT NULL,
                $COL_SIGNATURE TEXT,
                $COL_REJECTION_REASON TEXT
            )
            """.trimIndent()
        )

        db.execSQL(
            "CREATE INDEX idx_events_timestamp ON $TABLE_EVENTS ($COL_TIMESTAMP)"
        )
        db.execSQL(
            "CREATE INDEX idx_events_package ON $TABLE_EVENTS ($COL_PACKAGE_NAME)"
        )
        db.execSQL(
            "CREATE INDEX idx_events_session ON $TABLE_EVENTS ($COL_SESSION_ID)"
        )

        db.execSQL(
            """
            CREATE TABLE $TABLE_GROUND_TRUTH (
                $COL_GT_SESSION_ID TEXT PRIMARY KEY,
                $COL_GT_PACKAGE TEXT NOT NULL,
                $COL_GT_TIMESTAMP INTEGER NOT NULL,
                $COL_GT_MANUAL INTEGER NOT NULL,
                $COL_GT_CONFIRMED INTEGER NOT NULL,
                $COL_GT_PROBABLE INTEGER NOT NULL
            )
            """.trimIndent()
        )

        createPetTables(db)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 2) {
            createPetTables(db)
        }
        try {
            db.execSQL("ALTER TABLE $TABLE_PET_STATE ADD COLUMN daily_budget INTEGER NOT NULL DEFAULT 50")
        } catch (_: Exception) {}
    }

    private fun createPetTables(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_PET_STATE (
                id INTEGER PRIMARY KEY,
                happiness INTEGER NOT NULL DEFAULT 95,
                energy INTEGER NOT NULL DEFAULT 100,
                hunger INTEGER NOT NULL DEFAULT 80,
                friendship INTEGER NOT NULL DEFAULT 50,
                xp INTEGER NOT NULL DEFAULT 0,
                level INTEGER NOT NULL DEFAULT 1,
                coins INTEGER NOT NULL DEFAULT 100,
                daily_budget INTEGER NOT NULL DEFAULT 50,
                is_sleeping INTEGER NOT NULL DEFAULT 0,
                sleep_start_time INTEGER NOT NULL DEFAULT 0,
                equipped_hat TEXT NOT NULL DEFAULT 'None',
                equipped_glasses TEXT NOT NULL DEFAULT 'None',
                equipped_neck TEXT NOT NULL DEFAULT 'None',
                equipped_charm TEXT NOT NULL DEFAULT 'Amulet of Dawn',
                equipped_effect TEXT NOT NULL DEFAULT 'None',
                equipped_background TEXT NOT NULL DEFAULT 'Cozy Chamber',
                last_interaction_time INTEGER NOT NULL DEFAULT 0,
                last_hunger_tick INTEGER NOT NULL DEFAULT 0
            )
            """.trimIndent()
        )

        db.execSQL(
            """
            INSERT OR IGNORE INTO $TABLE_PET_STATE (
                id, happiness, energy, hunger, friendship, xp, level, coins, daily_budget, is_sleeping, sleep_start_time,
                equipped_hat, equipped_glasses, equipped_neck, equipped_charm, equipped_effect, equipped_background,
                last_interaction_time, last_hunger_tick
            ) VALUES (1, 95, 100, 80, 50, 0, 1, 100, 50, 0, 0, 'None', 'None', 'None', 'Amulet of Dawn', 'None', 'Cozy Chamber', 0, 0)
            """.trimIndent()
        )

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_FOOD_INVENTORY (
                food_id TEXT PRIMARY KEY,
                count INTEGER NOT NULL DEFAULT 0
            )
            """.trimIndent()
        )

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_COIN_TRANSACTIONS (
                id TEXT PRIMARY KEY,
                amount INTEGER NOT NULL,
                reason TEXT NOT NULL,
                type TEXT NOT NULL,
                timestamp INTEGER NOT NULL
            )
            """.trimIndent()
        )
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_trans_time ON $TABLE_COIN_TRANSACTIONS (timestamp)")

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_DAILY_QUESTS (
                quest_id TEXT NOT NULL,
                quest_date TEXT NOT NULL,
                title TEXT NOT NULL,
                description TEXT NOT NULL,
                target_value INTEGER NOT NULL,
                current_value INTEGER NOT NULL DEFAULT 0,
                is_completed INTEGER NOT NULL DEFAULT 0,
                is_claimed INTEGER NOT NULL DEFAULT 0,
                reward_coins INTEGER NOT NULL,
                reward_xp INTEGER NOT NULL,
                PRIMARY KEY (quest_id, quest_date)
            )
            """.trimIndent()
        )

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_ACHIEVEMENTS (
                achievement_id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                description TEXT NOT NULL,
                icon TEXT NOT NULL,
                is_unlocked INTEGER NOT NULL DEFAULT 0,
                unlocked_timestamp INTEGER NOT NULL DEFAULT 0,
                reward_coins INTEGER NOT NULL,
                reward_xp INTEGER NOT NULL
            )
            """.trimIndent()
        )

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_PURCHASED_ITEMS (
                item_id TEXT PRIMARY KEY,
                category TEXT NOT NULL,
                purchased_timestamp INTEGER NOT NULL
            )
            """.trimIndent()
        )

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_SLEEP_SESSIONS (
                session_id TEXT PRIMARY KEY,
                start_time INTEGER NOT NULL,
                end_time INTEGER NOT NULL,
                duration_seconds INTEGER NOT NULL,
                energy_restored INTEGER NOT NULL
            )
            """.trimIndent()
        )
    }

    @Synchronized
    fun insertEvent(event: ReelRecord): Boolean {
        val db = writableDatabase
        val cv = ContentValues().apply {
            put(COL_EVENT_ID, event.eventId)
            put(COL_PACKAGE_NAME, event.packageName)
            put(COL_APP_NAME, event.appName)
            put(COL_TIMESTAMP, event.timestamp)
            put(COL_STATUS, event.detectionStatus)
            put(COL_CONFIDENCE, event.confidence)
            put(COL_ADAPTER, event.detectionAdapter)
            put(COL_SESSION_ID, event.sessionId)
            put(COL_SIGNATURE, event.contentSignature)
            put(COL_REJECTION_REASON, event.rejectionReason)
        }

        // SQLite conflict algorithm: IGNORE duplicate IDs
        val rowId = db.insertWithOnConflict(TABLE_EVENTS, null, cv, SQLiteDatabase.CONFLICT_IGNORE)
        return rowId != -1L
    }

    @Synchronized
    fun getTodayStartTimestamp(): Long {
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return cal.timeInMillis
    }

    @Synchronized
    fun getTodaySummary(): Map<String, Any> {
        val db = readableDatabase
        val startOfToday = getTodayStartTimestamp()

        var confirmedCount = 0
        var probableCount = 0
        var unclassifiedCount = 0
        var rejectedCount = 0

        val cursor = db.rawQuery(
            """
            SELECT $COL_STATUS, COUNT(*) as cnt 
            FROM $TABLE_EVENTS 
            WHERE $COL_TIMESTAMP >= ? 
            GROUP BY $COL_STATUS
            """.trimIndent(),
            arrayOf(startOfToday.toString())
        )

        cursor.use {
            while (it.moveToNext()) {
                val status = it.getString(0)
                val count = it.getInt(1)
                when (status) {
                    "CONFIRMED" -> confirmedCount = count
                    "PROBABLE" -> probableCount = count
                    "UNCLASSIFIED" -> unclassifiedCount = count
                    "REJECTED" -> rejectedCount = count
                }
            }
        }

        return mapOf(
            "confirmedCount" to confirmedCount,
            "probableCount" to probableCount,
            "unclassifiedCount" to unclassifiedCount,
            "rejectedCount" to rejectedCount
        )
    }

    @Synchronized
    fun getRecentEvents(limit: Int = 50): List<Map<String, Any?>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any?>>()

        val cursor = db.rawQuery(
            """
            SELECT $COL_EVENT_ID, $COL_PACKAGE_NAME, $COL_APP_NAME, $COL_TIMESTAMP,
                   $COL_STATUS, $COL_CONFIDENCE, $COL_ADAPTER, $COL_SESSION_ID,
                   $COL_SIGNATURE, $COL_REJECTION_REASON
            FROM $TABLE_EVENTS
            ORDER BY $COL_TIMESTAMP DESC
            LIMIT ?
            """.trimIndent(),
            arrayOf(limit.toString())
        )

        cursor.use {
            while (it.moveToNext()) {
                list.add(
                    mapOf(
                        "eventId" to it.getString(0),
                        "packageName" to it.getString(1),
                        "appName" to it.getString(2),
                        "timestamp" to it.getLong(3),
                        "detectionStatus" to it.getString(4),
                        "confidence" to it.getString(5),
                        "detectionAdapter" to it.getString(6),
                        "sessionId" to it.getString(7),
                        "contentSignature" to it.getString(8),
                        "rejectionReason" to it.getString(9)
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun getAppBreakdown(): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()
        val startOfToday = getTodayStartTimestamp()

        val cursor = db.rawQuery(
            """
            SELECT $COL_PACKAGE_NAME, $COL_APP_NAME,
                   SUM(CASE WHEN $COL_STATUS = 'CONFIRMED' THEN 1 ELSE 0 END) as confirmed,
                   SUM(CASE WHEN $COL_STATUS = 'PROBABLE' THEN 1 ELSE 0 END) as probable,
                   SUM(CASE WHEN $COL_STATUS = 'REJECTED' THEN 1 ELSE 0 END) as rejected
            FROM $TABLE_EVENTS
            WHERE $COL_TIMESTAMP >= ?
            GROUP BY $COL_PACKAGE_NAME, $COL_APP_NAME
            """.trimIndent(),
            arrayOf(startOfToday.toString())
        )

        cursor.use {
            while (it.moveToNext()) {
                val conf = it.getInt(2)
                val prob = it.getInt(3)
                val total = conf + prob
                val estSec = total * 30L
                list.add(
                    mapOf(
                        "packageName" to it.getString(0),
                        "appName" to it.getString(1),
                        "confirmed" to conf,
                        "probable" to prob,
                        "rejected" to it.getInt(4),
                        "totalReels" to total,
                        "estimatedSeconds" to estSec
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun getDailyHistory(days: Int = 7): List<Map<String, Any>> {
        val db = readableDatabase
        val result = mutableListOf<Map<String, Any>>()
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }

        val sdfDay = SimpleDateFormat("EEE, MMM d", Locale.US)
        val sdfDate = SimpleDateFormat("yyyy-MM-dd", Locale.US)

        for (i in (days - 1) downTo 0) {
            val dayCal = (cal.clone() as Calendar).apply {
                add(Calendar.DAY_OF_YEAR, -i)
            }
            val dayStart = dayCal.timeInMillis
            val dayEnd = dayStart + (24 * 60 * 60 * 1000L) - 1L

            var confirmed = 0
            var probable = 0

            val cursor = db.rawQuery(
                """
                SELECT $COL_STATUS, COUNT(*) 
                FROM $TABLE_EVENTS 
                WHERE $COL_TIMESTAMP >= ? AND $COL_TIMESTAMP <= ?
                GROUP BY $COL_STATUS
                """.trimIndent(),
                arrayOf(dayStart.toString(), dayEnd.toString())
            )
            cursor.use {
                while (it.moveToNext()) {
                    val st = it.getString(0)
                    val cnt = it.getInt(1)
                    if (st == "CONFIRMED") confirmed = cnt
                    if (st == "PROBABLE") probable = cnt
                }
            }

            val totalReels = confirmed + probable
            val estimatedSec = totalReels * 30L

            result.add(
                mapOf(
                    "dateStr" to sdfDate.format(dayCal.time),
                    "displayLabel" to if (i == 0) "Today" else sdfDay.format(dayCal.time),
                    "startTimestamp" to dayStart,
                    "confirmedCount" to confirmed,
                    "probableCount" to probable,
                    "totalReels" to totalReels,
                    "estimatedSeconds" to estimatedSec
                )
            )
        }
        return result
    }

    @Synchronized
    fun getSessionHistory(limit: Int = 20): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()
        val cursor = db.rawQuery(
            """
            SELECT $COL_SESSION_ID, $COL_PACKAGE_NAME, $COL_APP_NAME,
                   MIN($COL_TIMESTAMP) as start_time,
                   MAX($COL_TIMESTAMP) as end_time,
                   SUM(CASE WHEN $COL_STATUS = 'CONFIRMED' THEN 1 ELSE 0 END) as confirmed,
                   SUM(CASE WHEN $COL_STATUS = 'PROBABLE' THEN 1 ELSE 0 END) as probable
            FROM $TABLE_EVENTS
            GROUP BY $COL_SESSION_ID, $COL_PACKAGE_NAME, $COL_APP_NAME
            ORDER BY start_time DESC
            LIMIT ?
            """.trimIndent(),
            arrayOf(limit.toString())
        )

        cursor.use {
            while (it.moveToNext()) {
                val sessId = it.getString(0)
                val pkg = it.getString(1)
                val app = it.getString(2)
                val startTs = it.getLong(3)
                val endTs = it.getLong(4)
                val conf = it.getInt(5)
                val prob = it.getInt(6)
                val total = conf + prob
                val durationSec = Math.max(15L, (endTs - startTs) / 1000L)

                list.add(
                    mapOf(
                        "sessionId" to sessId,
                        "packageName" to pkg,
                        "appName" to app,
                        "startTime" to startTs,
                        "endTime" to endTs,
                        "durationSeconds" to durationSec,
                        "confirmedCount" to conf,
                        "probableCount" to prob,
                        "totalReels" to total
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun recordGroundTruth(
        sessionId: String,
        packageName: String,
        manualCount: Int
    ): GroundTruthEvaluation {
        val db = writableDatabase

        // Count confirmed and probable in this session
        var confirmed = 0
        var probable = 0

        val cursor = db.rawQuery(
            """
            SELECT $COL_STATUS, COUNT(*)
            FROM $TABLE_EVENTS
            WHERE $COL_SESSION_ID = ?
            GROUP BY $COL_STATUS
            """.trimIndent(),
            arrayOf(sessionId)
        )

        cursor.use {
            while (it.moveToNext()) {
                val status = it.getString(0)
                val count = it.getInt(1)
                if (status == "CONFIRMED") confirmed = count
                if (status == "PROBABLE") probable = count
            }
        }

        val cv = ContentValues().apply {
            put(COL_GT_SESSION_ID, sessionId)
            put(COL_GT_PACKAGE, packageName)
            put(COL_GT_TIMESTAMP, System.currentTimeMillis())
            put(COL_GT_MANUAL, manualCount)
            put(COL_GT_CONFIRMED, confirmed)
            put(COL_GT_PROBABLE, probable)
        }
        db.insertWithOnConflict(TABLE_GROUND_TRUTH, null, cv, SQLiteDatabase.CONFLICT_REPLACE)

        // Precision & Recall Calculations:
        // True Positives (TP) = Min(confirmed, manualCount)
        // False Positives (FP) = Max(0, confirmed - manualCount)
        // False Negatives / Missed (FN) = Max(0, manualCount - confirmed)
        val truePositives = Math.min(confirmed, manualCount)
        val falsePositives = Math.max(0, confirmed - manualCount)
        val missedDetections = Math.max(0, manualCount - confirmed)

        val precision = if (confirmed > 0) (truePositives.toDouble() / confirmed) * 100.0 else 0.0
        val recall = if (manualCount > 0) (truePositives.toDouble() / manualCount) * 100.0 else 0.0

        return GroundTruthEvaluation(
            sessionId = sessionId,
            packageName = packageName,
            manualCount = manualCount,
            confirmedCount = confirmed,
            probableCount = probable,
            falsePositives = falsePositives,
            missedDetections = missedDetections,
            precision = precision,
            recall = recall
        )
    }

    @Synchronized
    fun getGroundTruthReport(): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()

        val cursor = db.rawQuery(
            """
            SELECT $COL_GT_SESSION_ID, $COL_GT_PACKAGE, $COL_GT_TIMESTAMP,
                   $COL_GT_MANUAL, $COL_GT_CONFIRMED, $COL_GT_PROBABLE
            FROM $TABLE_GROUND_TRUTH
            ORDER BY $COL_GT_TIMESTAMP DESC
            """.trimIndent(),
            null
        )

        cursor.use {
            while (it.moveToNext()) {
                val sId = it.getString(0)
                val pkg = it.getString(1)
                val ts = it.getLong(2)
                val manual = it.getInt(3)
                val conf = it.getInt(4)
                val prob = it.getInt(5)

                val tp = Math.min(conf, manual)
                val fp = Math.max(0, conf - manual)
                val fn = Math.max(0, manual - conf)
                val precision = if (conf > 0) (tp.toDouble() / conf) * 100.0 else 0.0
                val recall = if (manual > 0) (tp.toDouble() / manual) * 100.0 else 0.0

                list.add(
                    mapOf(
                        "sessionId" to sId,
                        "packageName" to pkg,
                        "timestamp" to ts,
                        "manualCount" to manual,
                        "confirmedCount" to conf,
                        "probableCount" to prob,
                        "falsePositives" to fp,
                        "missedDetections" to fn,
                        "precision" to precision,
                        "recall" to recall
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun exportEventsAsCsv(): String {
        val db = readableDatabase
        val sb = StringBuilder()
        sb.append("event_id,package_name,app_name,timestamp_iso,timestamp_ms,detection_status,confidence,detection_adapter,session_id,content_signature,rejection_reason\n")

        val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)

        val cursor = db.rawQuery(
            "SELECT * FROM $TABLE_EVENTS ORDER BY $COL_TIMESTAMP ASC",
            null
        )

        cursor.use {
            while (it.moveToNext()) {
                val id = it.getString(it.getColumnIndexOrThrow(COL_EVENT_ID))
                val pkg = it.getString(it.getColumnIndexOrThrow(COL_PACKAGE_NAME))
                val app = it.getString(it.getColumnIndexOrThrow(COL_APP_NAME))
                val ts = it.getLong(it.getColumnIndexOrThrow(COL_TIMESTAMP))
                val status = it.getString(it.getColumnIndexOrThrow(COL_STATUS))
                val conf = it.getString(it.getColumnIndexOrThrow(COL_CONFIDENCE))
                val adapter = it.getString(it.getColumnIndexOrThrow(COL_ADAPTER))
                val sess = it.getString(it.getColumnIndexOrThrow(COL_SESSION_ID))
                val sig = it.getString(it.getColumnIndexOrThrow(COL_SIGNATURE)) ?: ""
                val reason = it.getString(it.getColumnIndexOrThrow(COL_REJECTION_REASON)) ?: ""

                sb.append("\"$id\",")
                sb.append("\"$pkg\",")
                sb.append("\"$app\",")
                sb.append("\"${sdf.format(Date(ts))}\",")
                sb.append("$ts,")
                sb.append("\"$status\",")
                sb.append("\"$conf\",")
                sb.append("\"$adapter\",")
                sb.append("\"$sess\",")
                sb.append("\"$sig\",")
                sb.append("\"$reason\"\n")
            }
        }
        return sb.toString()
    }

    @Synchronized
    fun clearAllData() {
        val db = writableDatabase
        db.execSQL("DELETE FROM $TABLE_EVENTS")
        db.execSQL("DELETE FROM $TABLE_GROUND_TRUTH")
        db.execSQL("DELETE FROM $TABLE_COIN_TRANSACTIONS")
        db.execSQL("DELETE FROM $TABLE_SLEEP_SESSIONS")
        // Reset pet state to default
        db.execSQL("DELETE FROM $TABLE_PET_STATE")
        db.execSQL(
            """
            INSERT INTO $TABLE_PET_STATE (
                id, happiness, energy, hunger, friendship, xp, level, coins, daily_budget, is_sleeping, sleep_start_time,
                equipped_hat, equipped_glasses, equipped_neck, equipped_charm, equipped_effect, equipped_background,
                last_interaction_time, last_hunger_tick
            ) VALUES (1, 95, 100, 80, 50, 0, 1, 100, 50, 0, 0, 'None', 'None', 'None', 'Amulet of Dawn', 'None', 'Cozy Chamber', 0, 0)
            """.trimIndent()
        )
    }

    // --- Virtual Pet Storage Methods (Phase 2) ---

    @Synchronized
    fun getPetState(): Map<String, Any> {
        val db = readableDatabase
        val defaultState = mutableMapOf<String, Any>(
            "happiness" to 95,
            "energy" to 100,
            "hunger" to 80,
            "friendship" to 50,
            "xp" to 0,
            "level" to 1,
            "coins" to 100,
            "dailyBudget" to 50,
            "isSleeping" to false,
            "sleepStartTime" to 0L,
            "equippedHat" to "None",
            "equippedGlasses" to "None",
            "equippedNeck" to "None",
            "equippedCharm" to "Amulet of Dawn",
            "equippedEffect" to "None",
            "equippedBackground" to "Cozy Chamber",
            "lastInteractionTime" to 0L,
            "lastHungerTick" to 0L
        )

        try {
            val cursor = db.rawQuery("SELECT * FROM $TABLE_PET_STATE WHERE id = 1 LIMIT 1", null)
            cursor.use {
                if (it.moveToFirst()) {
                    defaultState["happiness"] = it.getInt(it.getColumnIndexOrThrow("happiness"))
                    defaultState["energy"] = it.getInt(it.getColumnIndexOrThrow("energy"))
                    defaultState["hunger"] = it.getInt(it.getColumnIndexOrThrow("hunger"))
                    defaultState["friendship"] = it.getInt(it.getColumnIndexOrThrow("friendship"))
                    defaultState["xp"] = it.getInt(it.getColumnIndexOrThrow("xp"))
                    defaultState["level"] = it.getInt(it.getColumnIndexOrThrow("level"))
                    defaultState["coins"] = it.getInt(it.getColumnIndexOrThrow("coins"))
                    val budgetIdx = it.getColumnIndex("daily_budget")
                    if (budgetIdx != -1) {
                        defaultState["dailyBudget"] = it.getInt(budgetIdx)
                    }
                    defaultState["isSleeping"] = it.getInt(it.getColumnIndexOrThrow("is_sleeping")) == 1
                    defaultState["sleepStartTime"] = it.getLong(it.getColumnIndexOrThrow("sleep_start_time"))
                    defaultState["equippedHat"] = it.getString(it.getColumnIndexOrThrow("equipped_hat")) ?: "None"
                    defaultState["equippedGlasses"] = it.getString(it.getColumnIndexOrThrow("equipped_glasses")) ?: "None"
                    defaultState["equippedNeck"] = it.getString(it.getColumnIndexOrThrow("equipped_neck")) ?: "None"
                    defaultState["equippedCharm"] = it.getString(it.getColumnIndexOrThrow("equipped_charm")) ?: "Amulet of Dawn"
                    defaultState["equippedEffect"] = it.getString(it.getColumnIndexOrThrow("equipped_effect")) ?: "None"
                    defaultState["equippedBackground"] = it.getString(it.getColumnIndexOrThrow("equipped_background")) ?: "Cozy Chamber"
                    defaultState["lastInteractionTime"] = it.getLong(it.getColumnIndexOrThrow("last_interaction_time"))
                    defaultState["lastHungerTick"] = it.getLong(it.getColumnIndexOrThrow("last_hunger_tick"))
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "getPetState error", e)
        }
        return defaultState
    }

    @Synchronized
    fun savePetState(state: Map<String, Any>): Boolean {
        return try {
            val db = writableDatabase
            val cv = ContentValues().apply {
                put("id", 1)
                (state["happiness"] as? Number)?.toInt()?.let { put("happiness", it) }
                (state["energy"] as? Number)?.toInt()?.let { put("energy", it) }
                (state["hunger"] as? Number)?.toInt()?.let { put("hunger", it) }
                (state["friendship"] as? Number)?.toInt()?.let { put("friendship", it) }
                (state["xp"] as? Number)?.toInt()?.let { put("xp", it) }
                (state["level"] as? Number)?.toInt()?.let { put("level", it) }
                (state["coins"] as? Number)?.toInt()?.let { put("coins", it) }
                (state["dailyBudget"] as? Number)?.toInt()?.let { put("daily_budget", it) }
                (state["isSleeping"] as? Boolean)?.let { put("is_sleeping", if (it) 1 else 0) }
                (state["sleepStartTime"] as? Number)?.toLong()?.let { put("sleep_start_time", it) }
                (state["equippedHat"] as? String)?.let { put("equipped_hat", it) }
                (state["equippedGlasses"] as? String)?.let { put("equipped_glasses", it) }
                (state["equippedNeck"] as? String)?.let { put("equipped_neck", it) }
                (state["equippedCharm"] as? String)?.let { put("equipped_charm", it) }
                (state["equippedEffect"] as? String)?.let { put("equipped_effect", it) }
                (state["equippedBackground"] as? String)?.let { put("equipped_background", it) }
                (state["lastInteractionTime"] as? Number)?.toLong()?.let { put("last_interaction_time", it) }
                (state["lastHungerTick"] as? Number)?.toLong()?.let { put("last_hunger_tick", it) }
            }
            val rows = db.insertWithOnConflict(TABLE_PET_STATE, null, cv, SQLiteDatabase.CONFLICT_REPLACE)
            rows != -1L
        } catch (e: Exception) {
            Log.e(TAG, "savePetState error", e)
            false
        }
    }

    @Synchronized
    fun getFoodInventory(): Map<String, Int> {
        val db = readableDatabase
        val inventory = mutableMapOf<String, Int>()
        val cursor = db.rawQuery("SELECT food_id, count FROM $TABLE_FOOD_INVENTORY", null)
        cursor.use {
            while (it.moveToNext()) {
                val foodId = it.getString(0)
                val count = it.getInt(1)
                inventory[foodId] = count
            }
        }
        return inventory
    }

    @Synchronized
    fun setFoodItemCount(foodId: String, count: Int): Boolean {
        return try {
            val db = writableDatabase
            val cv = ContentValues().apply {
                put("food_id", foodId)
                put("count", count)
            }
            val rows = db.insertWithOnConflict(TABLE_FOOD_INVENTORY, null, cv, SQLiteDatabase.CONFLICT_REPLACE)
            rows != -1L
        } catch (e: Exception) {
            Log.e(TAG, "setFoodItemCount error", e)
            false
        }
    }

    @Synchronized
    fun addCoinTransaction(id: String, amount: Int, reason: String, type: String, timestamp: Long): Boolean {
        return try {
            val db = writableDatabase
            val cv = ContentValues().apply {
                put("id", id)
                put("amount", amount)
                put("reason", reason)
                put("type", type)
                put("timestamp", timestamp)
            }
            val rowId = db.insertWithOnConflict(TABLE_COIN_TRANSACTIONS, null, cv, SQLiteDatabase.CONFLICT_IGNORE)
            rowId != -1L
        } catch (e: Exception) {
            Log.e(TAG, "addCoinTransaction error", e)
            false
        }
    }

    @Synchronized
    fun getCoinTransactions(limit: Int = 50): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()
        val cursor = db.rawQuery(
            "SELECT id, amount, reason, type, timestamp FROM $TABLE_COIN_TRANSACTIONS ORDER BY timestamp DESC LIMIT ?",
            arrayOf(limit.toString())
        )
        cursor.use {
            while (it.moveToNext()) {
                list.add(
                    mapOf(
                        "id" to it.getString(0),
                        "amount" to it.getInt(1),
                        "reason" to it.getString(2),
                        "type" to it.getString(3),
                        "timestamp" to it.getLong(4)
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun getDailyQuests(dateStr: String): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()
        val cursor = db.rawQuery(
            """
            SELECT quest_id, quest_date, title, description, target_value, current_value, is_completed, is_claimed, reward_coins, reward_xp
            FROM $TABLE_DAILY_QUESTS
            WHERE quest_date = ?
            """.trimIndent(),
            arrayOf(dateStr)
        )
        cursor.use {
            while (it.moveToNext()) {
                list.add(
                    mapOf(
                        "questId" to it.getString(0),
                        "questDate" to it.getString(1),
                        "title" to it.getString(2),
                        "description" to it.getString(3),
                        "targetValue" to it.getInt(4),
                        "currentValue" to it.getInt(5),
                        "isCompleted" to (it.getInt(6) == 1),
                        "isClaimed" to (it.getInt(7) == 1),
                        "rewardCoins" to it.getInt(8),
                        "rewardXp" to it.getInt(9)
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun saveDailyQuests(quests: List<Map<String, Any>>): Boolean {
        val db = writableDatabase
        db.beginTransaction()
        try {
            for (q in quests) {
                val cv = ContentValues().apply {
                    put("quest_id", q["questId"]?.toString() ?: "")
                    put("quest_date", q["questDate"]?.toString() ?: "")
                    put("title", q["title"]?.toString() ?: "")
                    put("description", q["description"]?.toString() ?: "")
                    put("target_value", (q["targetValue"] as? Number)?.toInt() ?: 1)
                    put("current_value", (q["currentValue"] as? Number)?.toInt() ?: 0)
                    put("is_completed", if (q["isCompleted"] == true) 1 else 0)
                    put("is_claimed", if (q["isClaimed"] == true) 1 else 0)
                    put("reward_coins", (q["rewardCoins"] as? Number)?.toInt() ?: 10)
                    put("reward_xp", (q["rewardXp"] as? Number)?.toInt() ?: 10)
                }
                db.insertWithOnConflict(TABLE_DAILY_QUESTS, null, cv, SQLiteDatabase.CONFLICT_REPLACE)
            }
            db.setTransactionSuccessful()
            return true
        } finally {
            db.endTransaction()
        }
    }

    @Synchronized
    fun updateQuestProgress(questId: String, dateStr: String, progress: Int, isCompleted: Boolean): Boolean {
        val db = writableDatabase
        val cv = ContentValues().apply {
            put("current_value", progress)
            put("is_completed", if (isCompleted) 1 else 0)
        }
        val count = db.update(
            TABLE_DAILY_QUESTS,
            cv,
            "quest_id = ? AND quest_date = ?",
            arrayOf(questId, dateStr)
        )
        return count > 0
    }

    @Synchronized
    fun claimQuest(questId: String, dateStr: String): Boolean {
        val db = writableDatabase
        val cv = ContentValues().apply {
            put("is_claimed", 1)
        }
        val count = db.update(
            TABLE_DAILY_QUESTS,
            cv,
            "quest_id = ? AND quest_date = ? AND is_claimed = 0",
            arrayOf(questId, dateStr)
        )
        return count > 0
    }

    @Synchronized
    fun getAchievements(): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()
        val cursor = db.rawQuery(
            "SELECT achievement_id, title, description, icon, is_unlocked, unlocked_timestamp, reward_coins, reward_xp FROM $TABLE_ACHIEVEMENTS",
            null
        )
        cursor.use {
            while (it.moveToNext()) {
                list.add(
                    mapOf(
                        "achievementId" to it.getString(0),
                        "title" to it.getString(1),
                        "description" to it.getString(2),
                        "icon" to it.getString(3),
                        "isUnlocked" to (it.getInt(4) == 1),
                        "unlockedTimestamp" to it.getLong(5),
                        "rewardCoins" to it.getInt(6),
                        "rewardXp" to it.getInt(7)
                    )
                )
            }
        }
        return list
    }

    @Synchronized
    fun saveAchievements(list: List<Map<String, Any>>): Boolean {
        val db = writableDatabase
        db.beginTransaction()
        try {
            for (a in list) {
                val cv = ContentValues().apply {
                    put("achievement_id", a["achievementId"]?.toString() ?: "")
                    put("title", a["title"]?.toString() ?: "")
                    put("description", a["description"]?.toString() ?: "")
                    put("icon", a["icon"]?.toString() ?: "🏆")
                    put("is_unlocked", if (a["isUnlocked"] == true) 1 else 0)
                    put("unlocked_timestamp", (a["unlockedTimestamp"] as? Number)?.toLong() ?: 0L)
                    put("reward_coins", (a["rewardCoins"] as? Number)?.toInt() ?: 20)
                    put("reward_xp", (a["rewardXp"] as? Number)?.toInt() ?: 20)
                }
                db.insertWithOnConflict(TABLE_ACHIEVEMENTS, null, cv, SQLiteDatabase.CONFLICT_IGNORE)
            }
            db.setTransactionSuccessful()
            return true
        } finally {
            db.endTransaction()
        }
    }

    @Synchronized
    fun unlockAchievement(id: String, timestamp: Long): Boolean {
        val db = writableDatabase
        val cv = ContentValues().apply {
            put("is_unlocked", 1)
            put("unlocked_timestamp", timestamp)
        }
        val count = db.update(
            TABLE_ACHIEVEMENTS,
            cv,
            "achievement_id = ? AND is_unlocked = 0",
            arrayOf(id)
        )
        return count > 0
    }

    @Synchronized
    fun getPurchasedItems(): List<String> {
        val db = readableDatabase
        val list = mutableListOf<String>()
        val cursor = db.rawQuery("SELECT item_id FROM $TABLE_PURCHASED_ITEMS", null)
        cursor.use {
            while (it.moveToNext()) {
                list.add(it.getString(0))
            }
        }
        return list
    }

    @Synchronized
    fun recordPurchasedItem(itemId: String, category: String, timestamp: Long): Boolean {
        return try {
            val db = writableDatabase
            val cv = ContentValues().apply {
                put("item_id", itemId)
                put("category", category)
                put("purchased_timestamp", timestamp)
            }
            val row = db.insertWithOnConflict(TABLE_PURCHASED_ITEMS, null, cv, SQLiteDatabase.CONFLICT_IGNORE)
            row != -1L
        } catch (e: Exception) {
            Log.e(TAG, "recordPurchasedItem error", e)
            false
        }
    }

    @Synchronized
    fun recordSleepSession(sessionId: String, startTime: Long, endTime: Long, durationSeconds: Long, energyRestored: Int): Boolean {
        return try {
            val db = writableDatabase
            val cv = ContentValues().apply {
                put("session_id", sessionId)
                put("start_time", startTime)
                put("end_time", endTime)
                put("duration_seconds", durationSeconds)
                put("energy_restored", energyRestored)
            }
            val row = db.insertWithOnConflict(TABLE_SLEEP_SESSIONS, null, cv, SQLiteDatabase.CONFLICT_REPLACE)
            row != -1L
        } catch (e: Exception) {
            Log.e(TAG, "recordSleepSession error", e)
            false
        }
    }

    @Synchronized
    fun getSleepSessions(limit: Int = 20): List<Map<String, Any>> {
        val db = readableDatabase
        val list = mutableListOf<Map<String, Any>>()
        val cursor = db.rawQuery(
            "SELECT session_id, start_time, end_time, duration_seconds, energy_restored FROM $TABLE_SLEEP_SESSIONS ORDER BY start_time DESC LIMIT ?",
            arrayOf(limit.toString())
        )
        cursor.use {
            while (it.moveToNext()) {
                list.add(
                    mapOf(
                        "sessionId" to it.getString(0),
                        "startTime" to it.getLong(1),
                        "endTime" to it.getLong(2),
                        "durationSeconds" to it.getLong(3),
                        "energyRestored" to it.getInt(4)
                    )
                )
            }
        }
        return list
    }
}

