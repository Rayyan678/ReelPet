package com.reelpet.overlay

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import com.reelpet.MainActivity
import com.reelpet.R

class FloatingPetService : Service() {

    companion object {
        const val CHANNEL_ID = "reelpet_floating_pet_channel"
        const val NOTIFICATION_ID = 4040

        const val ACTION_START = "com.reelpet.overlay.ACTION_START"
        const val ACTION_STOP = "com.reelpet.overlay.ACTION_STOP"
        const val ACTION_UPDATE = "com.reelpet.overlay.ACTION_UPDATE"

        const val EXTRA_MOOD = "extra_mood"
        const val EXTRA_REEL_COUNT = "extra_reel_count"
        const val EXTRA_ENERGY = "extra_energy"

        var isRunning: Boolean = false
            private set

        private var activeInstance: FloatingPetService? = null

        fun updateReelCount(count: Int, instagram: Boolean, anchor: android.graphics.Rect?) {
            activeInstance?.let {
                it.updateView(it.currentMood, count, it.currentEnergy)
                if (instagram) it.onInstagramReel(anchor)
                it.commentOnScroll()
            }
        }

        fun updateState(context: Context, mood: String, reelCount: Int, energy: Int) {
            if (!isRunning) return
            activeInstance?.updateView(mood, reelCount, energy) ?: run {
                val intent = Intent(context, FloatingPetService::class.java).apply {
                    action = ACTION_UPDATE
                    putExtra(EXTRA_MOOD, mood)
                    putExtra(EXTRA_REEL_COUNT, reelCount)
                    putExtra(EXTRA_ENERGY, energy)
                }
                context.startService(intent)
            }
        }
    }

    private var windowManager: WindowManager? = null
    private var floatingView: View? = null
    private var petIconView: android.widget.ImageView? = null
    private var badgeView: TextView? = null

    private var currentMood: String = "HAPPY"
    private var currentReels: Int = 0
    private var currentEnergy: Int = 100

    override fun onBind(intent: Intent?): IBinder? = null

    private fun todayCount(): Int =
        com.reelpet.storage.EventRepository.getInstance(this).getTodaySummary()["confirmedCount"] as Int

    private val dayChanged = object : android.content.BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            updateView(currentMood, todayCount(), currentEnergy)
        }
    }

    override fun onCreate() {
        super.onCreate()
        currentReels = todayCount()
        registerReceiver(dayChanged, android.content.IntentFilter().apply {
            addAction(Intent.ACTION_DATE_CHANGED)
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
        })
        activeInstance = this
        createNotificationChannel()
        soundPool = android.media.SoundPool.Builder().setMaxStreams(1)
            .setAudioAttributes(android.media.AudioAttributes.Builder()
                .setUsage(android.media.AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(android.media.AudioAttributes.CONTENT_TYPE_SPEECH).build()).build()
        soundPool?.let { pool ->
            pool.setOnLoadCompleteListener { _, id, status -> if (status == 0) loadedSounds.add(id) }
            remarks.forEach { remark -> remark.sound = pool.load(this, remark.resource, 1) }
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent != null) {
            when (intent.action) {
                ACTION_STOP -> {
                    stopSelf()
                    return START_NOT_STICKY
                }
                ACTION_UPDATE -> {
                    val mood = intent.getStringExtra(EXTRA_MOOD) ?: currentMood
                    val count = intent.getIntExtra(EXTRA_REEL_COUNT, currentReels)
                    val energy = intent.getIntExtra(EXTRA_ENERGY, currentEnergy)
                    updateView(mood, count, energy)
                    return START_STICKY
                }
            }
        }

        if (!Settings.canDrawOverlays(this)) {
            stopSelf()
            return START_NOT_STICKY
        }

        startForeground(NOTIFICATION_ID, buildNotification())
        isRunning = true

        if (floatingView == null) {
            initFloatingOverlay()
        }

        return START_STICKY
    }

    private fun initFloatingOverlay() {
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = 30
            y = 250
        }

        val root = createOverlayView()
        floatingView = root

        setupTouchListener(root, params)

        try {
            windowManager?.addView(root, params)
        } catch (_: Exception) {
            stopSelf()
        }
    }

    private fun createOverlayView(): View {
        val root = FrameLayout(this)
        val density = resources.displayMetrics.density

        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding((3 * density).toInt(), (3 * density).toInt(), (3 * density).toInt(), (4 * density).toInt())
        }

        petIconView = android.widget.ImageView(this).apply {
            alpha = 0.55f
            setImageResource(R.drawable.lumi_full)
            scaleType = android.widget.ImageView.ScaleType.FIT_CENTER
            layoutParams = LinearLayout.LayoutParams((84 * density).toInt(), (84 * density).toInt())
            contentDescription = "Lumi"
        }

        badgeView = TextView(this).apply {
            val bg = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 24 * density
                setColor(Color.parseColor("#101827"))
                setStroke((1.5f * density).toInt(), Color.parseColor("#B9E5FF"))
            }
            background = bg
            setPadding((9 * density).toInt(), 0, (9 * density).toInt(), 0)
            text = currentReels.toString()
            setTextColor(Color.parseColor("#B9E5FF"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            setTypeface(typeface, android.graphics.Typeface.BOLD)
        }

        container.addView(petIconView)
        container.addView(badgeView)
        bubble = TextView(this).apply {
            layoutParams = LinearLayout.LayoutParams((84 * density).toInt(), LinearLayout.LayoutParams.WRAP_CONTENT)
            gravity = Gravity.CENTER
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            setTextColor(Color.parseColor("#B9E5FF"))
            val pad = (4 * density).toInt()
            setPadding(pad, pad, pad, pad)
            background = GradientDrawable().apply {
                cornerRadius = 8 * density
                setColor(Color.parseColor("#EF101827"))
            }
            visibility = View.GONE
        }
        container.addView(bubble)
        root.addView(container)

        return root
    }

    private fun setupTouchListener(view: View, params: WindowManager.LayoutParams) {
        view.setOnTouchListener(object : View.OnTouchListener {
            private var initialX = 0
            private var initialY = 0
            private var initialTouchX = 0f
            private var initialTouchY = 0f
            private var isClick = true
            private val clickThreshold = 12f

            override fun onTouch(v: View, event: MotionEvent): Boolean {
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        initialX = params.x
                        initialY = params.y
                        initialTouchX = event.rawX
                        initialTouchY = event.rawY
                        isClick = true
                        return true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val dx = event.rawX - initialTouchX
                        val dy = event.rawY - initialTouchY
                        if (Math.abs(dx) > clickThreshold || Math.abs(dy) > clickThreshold) {
                            isClick = false
                        }
                        params.x = initialX + dx.toInt()
                        params.y = initialY + dy.toInt()
                        windowManager?.updateViewLayout(view, params)
                        return true
                    }
                    MotionEvent.ACTION_UP -> {
                        if (isClick && event.eventTime - event.downTime >= android.view.ViewConfiguration.getLongPressTimeout()) {
                            val enabled = !preferences.getBoolean("voice", true)
                            preferences.edit().putBoolean("voice", enabled).apply()
                            android.widget.Toast.makeText(this@FloatingPetService,
                                if (enabled) "Lumi voice on" else "Lumi voice muted",
                                android.widget.Toast.LENGTH_SHORT).show()
                        } else if (isClick) {
                            openMainActivity()
                        } else {
                            manuallyPlaced = true
                            // Snap to closest screen edge (left or right)
                            val screenWidth = resources.displayMetrics.widthPixels
                            val targetX = if (params.x + view.width / 2 < screenWidth / 2) 20 else screenWidth - view.width - 20
                            params.x = targetX
                            windowManager?.updateViewLayout(view, params)
                        }
                        return true
                    }
                }
                return false
            }
        })
    }

    fun updateView(mood: String, reelCount: Int, energy: Int) {
        if (currentMood == mood && currentReels == reelCount) {
            currentEnergy = energy
            return
        }
        this.currentMood = mood
        this.currentReels = reelCount
        this.currentEnergy = energy

        petIconView?.contentDescription = "Lumi: $mood"
        badgeView?.text = reelCount.toString()

        // Update notification
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        notificationManager?.notify(NOTIFICATION_ID, buildNotification())
    }

    private var manuallyPlaced = false
    private data class Remark(val text: String, val resource: Int, var sound: Int = 0)
    private val remarks = listOf(
        Remark("Seatbelt? Check. Poonchh? Check!", R.raw.lumi_seatbelt),
        Remark("Popcorn mera, remote tumhara!", R.raw.lumi_popcorn),
        Remark("Mere kaan Wi-Fi pakad rahe hain!", R.raw.lumi_wifi),
        Remark("Yeh stunt mere panje nahi karenge!", R.raw.lumi_stunt),
        Remark("Camera idhar! Drama mere paas hai!", R.raw.lumi_drama),
        Remark("Plot twist! Paani break?", R.raw.lumi_break)
    ).shuffled()
    private var nextRemark = 0
    private var scrollsSinceRemark = 0
    private var lastRemarkTime: Long? = null
    private var bubble: TextView? = null
    private val hideBubble = Runnable { bubble?.visibility = View.GONE }
    private val loadedSounds = mutableSetOf<Int>()
    private var soundPool: android.media.SoundPool? = null
    private val preferences by lazy { getSharedPreferences("lumi_overlay", MODE_PRIVATE) }

    private fun onInstagramReel(anchor: android.graphics.Rect?) {
        val root = floatingView ?: return
        if (!root.isAttachedToWindow) return
        val metrics = resources.displayMetrics
        val params = root.layoutParams as WindowManager.LayoutParams
        if (!manuallyPlaced && root.width > 0) {
            val rightEdge = anchor?.left ?: (metrics.widthPixels - 54 * metrics.density).toInt()
            val centerY = anchor?.centerY() ?: (metrics.heightPixels * .64f).toInt()
            val location = IntArray(2)
            root.getLocationOnScreen(location)
            val x = (params.x + rightEdge - location[0] - root.width - (4 * metrics.density).toInt())
                .coerceIn(0, (metrics.widthPixels - root.width).coerceAtLeast(0))
            val y = (params.y + centerY - location[1] - root.height / 2)
                .coerceIn(0, (metrics.heightPixels - root.height).coerceAtLeast(0))
            if (x != params.x || y != params.y) {
                params.x = x
                params.y = y
                windowManager?.updateViewLayout(root, params)
            }
        }
        petIconView?.apply {
            animate().cancel()
            scaleX = .82f
            scaleY = .82f
            animate().scaleX(1f).scaleY(1f).setDuration(300)
                .setInterpolator(android.view.animation.OvershootInterpolator()).start()
        }
        badgeView?.apply {
            animate().cancel()
            translationY = 5 * metrics.density
            animate().translationY(0f).setDuration(180).start()
        }
    }

    private fun commentOnScroll() {
        val caption = bubble ?: return
        if (!caption.isAttachedToWindow) return
        val now = android.os.SystemClock.elapsedRealtime()
        scrollsSinceRemark++
        val last = lastRemarkTime
        if (last != null && (scrollsSinceRemark < 3 || now - last < 18000)) return
        scrollsSinceRemark = 0
        lastRemarkTime = now
        val remark = remarks[nextRemark]
        nextRemark = (nextRemark + 1) % remarks.size
        caption.text = remark.text
        caption.visibility = View.VISIBLE
        caption.removeCallbacks(hideBubble)
        caption.postDelayed(hideBubble, 4200)
        val audio = getSystemService(AUDIO_SERVICE) as android.media.AudioManager
        if (remark.sound in loadedSounds && preferences.getBoolean("voice", true) &&
            audio.ringerMode == android.media.AudioManager.RINGER_MODE_NORMAL) {
            soundPool?.play(remark.sound, .36f, .36f, 1, 0, 1.14f)
        }
    }

    private fun openMainActivity() {
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
        startActivity(launchIntent)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = "ReelPet Floating Pet"
            val desc = "Keeps Lumi active on screen to remind you about reels"
            val channel = NotificationChannel(CHANNEL_ID, name, NotificationManager.IMPORTANCE_LOW).apply {
                description = desc
                setShowBadge(false)
            }
            val nm = getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val statusText = "Lumi mood: $currentMood • Today: $currentReels reels"

        return builder
            .setContentTitle("ReelPet Companion Active")
            .setContentText(statusText)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    override fun onDestroy() {
        isRunning = false
        bubble?.removeCallbacks(hideBubble)
        soundPool?.release()
        soundPool = null
        unregisterReceiver(dayChanged)
        activeInstance = null
        if (floatingView != null) {
            try {
                windowManager?.removeView(floatingView)
            } catch (_: Exception) {}
            floatingView = null
        }
        super.onDestroy()
    }
}
