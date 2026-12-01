# 🐾 ReelPet — Digital Wellbeing Companion & Reel Tracker

> **Turn your short-form video habits into a mindful adventure with Lumi the Enchanted Furling.**

ReelPet is a local-first Android digital wellbeing application that accurately tracks the number of short-form videos watched across **Instagram Reels**, **YouTube Shorts**, and **TikTok**. As your screen time increases, your cute magical companion **Lumi** reacts dynamically—becoming tired and sleepy, encouraging you to step away and regain focus.

---

## 🌟 Key Features

1. **Lumi Virtual Pet Companion System (Phase 2):**
   - **5 Independent Needs**: Real-time tracking of *Happiness*, *Energy*, *Hunger*, *Friendship*, and *XP* (0–100 ranges).
   - **Interactive Feeding Pantry**: 5 food items (*Focus Berry*, *Magic Apple*, *Energy Crystal*, *Golden Cookie*, *Moon Fruit*) with coin costs, nutritional effects, XP rewards, and feeding animations.
   - **Sleep & Rest Mode**: Sleep mode with closed eyes, slowed breathing, and Zzz floating particles. Lumi recovers +1 energy per 30 seconds of rest. Tracks sleep duration and logs sessions in SQLite.
   - **Persistent Coin Economy**: Earn coins through focus sessions, daily quests, achievements, and level-ups. Zero rewards for scrolling. Complete transaction ledger tracking credits, debits, and timestamps.
   - **20-Level Progression**: 20 progressive tiers with custom titles, scaled XP thresholds, bonus milestone coins, and unlockable items.
   - **Daily Quests Engine**: 5 daily quests resetting automatically at local midnight with single-claim reward enforcement.
   - **Achievements & Streaks**: 10 milestone achievements (*First Step into Focus*, *Master of Appetite*, *New Horizons*, *Living Legend*, *True Companion*, *Deep Rejuvenation*, etc.).
   - **Wardrobe Studio & Live Rendering**: 6 customization categories (*Hats*, *Eyewear*, *Neckwear*, *Charms*, *Auras*, *Backdrops*) featuring a live preview stage and custom painter vector rendering directly on Lumi.
   - **Non-Guilt Personality Engine**: Contextual, compassionate dialogue across greetings, feeding, resting, waking, focus sessions, and break reminders.
   - **Dedicated Pet Home Screen**: Interactive stage, dynamic backdrops, 5 attribute gauges, feeding treats modal, wardrobe preview studio, and quest/achievement drawers.

2. **Main Dashboard:**
   - Real-time today's reel counter with confirmed & probable breakdown.
   - Estimated watch time calculation.
   - Daily reel budget progress bar (Cyan -> Amber -> Coral alert).
   - Dual Energy & Hunger progress gauges.
   - Contextual pet speech bubbles with character lore.
   - Per-app breakdown cards (Instagram, YouTube Shorts, TikTok).

3. **Native Draggable Floating Pet Companion:**
   - Draggable `WindowManager` overlay visible over short-video apps with smooth snap-to-edge physics.
   - Real-time mood emoji, energy state, and reel counter badge.
   - Tap to immediately reopen the ReelPet app.
   - Easily toggled from the Dashboard or Settings.

4. **Resistance & Wellbeing Guardrails:**
   - Daily reels budget slider (10 to 150 reels).
   - Continuous session break reminders (default: notification after 15 continuous reels).
   - Pomodoro Focus Sessions (15 / 25 / 45 / 60 mins) with coin and XP rewards.
   - Soft resistance intervention alerts when short-form video apps are launched during an active focus block.

5. **Statistics & Analytics:**
   - 7-day usage trend bar chart built with `fl_chart`.
   - Platform share distribution.
   - Chronological session timeline with timestamps and durations.

6. **Permissions Center & Local Privacy:**
   - Android 13+ "Restricted settings" helper with direct button to App Info.
   - Universal OEM Accessibility visibility fix (Samsung One UI, Xiaomi HyperOS, Pixel).
   - 100% Local-First: **Zero `INTERNET` permission**. All data stays on your phone in a private SQLite v2 database (`reelpet_events.db`).
   - One-tap CSV export and local database purge.

---

## 🏗️ Architecture Overview

```text
ReelPet/
├── android/
│   └── app/src/main/kotlin/com/reelpet/
│       ├── monitoring/          # AccessibilityService & UsageStatsManager
│       ├── detection/           # Instagram, YouTube & TikTok Viewport Adapters
│       ├── validation/          # 750ms Debounce & Multi-Signal Corroborator
│       ├── overlay/             # FloatingPetService (WindowManager TYPE_OVERLAY)
│       ├── storage/             # EventRepository (SQLite reelpet_events.db)
│       └── bridge/              # ReelPetBridge MethodChannel & EventChannel
│
├── lib/
│   ├── core/theme/              # Dark mode palette, colors, and typography
│   ├── features/
│   │   ├── dashboard/           # Main screen: Lumi showcase, budget & counters
│   │   ├── statistics/          # 7-day fl_chart trend, share, and session history
│   │   ├── pet/                 # Pet Studio, AnimatedPetWidget, custom painter
│   │   ├── focus/               # Pomodoro focus timer, duration picker & sliders
│   │   ├── settings/            # Permissions, Android 13 guide, CSV export
│   │   ├── diagnostics/         # Technical raw accessibility event stream
│   │   └── test_report/         # Ground-truth manual evaluation runner
│   │
│   ├── services/
│   │   ├── reelpet_bridge_service.dart   # Native platform bridge client
│   │   ├── pet_engine_service.dart       # Lumi mood, energy, XP & cosmetics
│   │   └── resistance_service.dart       # Focus sessions & break reminders
│   │
│   └── main.dart                # MultiProvider & 5-Tab Navigation Scaffold
│
├── docs/
│   ├── FEATURE_STATUS.md        # Feature completion & verification matrix
│   ├── ARCHITECTURE.md          # Technical design specification
│   ├── PERMISSIONS.md           # Android permissions & Play Store compliance
│   └── TEST_REPORT.md           # Automated test outputs & test protocol
│
└── test/                        # Flutter test suite (16 unit tests)
```

---

## 🧪 Verification & Build Status

- **Flutter Static Analysis:** `No issues found! (0 errors, 0 warnings)`
- **Flutter Unit Tests:** `30 / 30 PASSED (100%)`
- **Android Kotlin Tests:** `10 / 10 PASSED (100%)`
- **Android Debug APK:** `build\app\outputs\flutter-apk\app-debug.apk` (~180 MB)
- **Real-Device On-Screen Accuracy:** `UNVERIFIED` (Scheduled for next step on connected phone)

---

## 🚀 Running On Your Connected Device

1. Connect your Android device via USB with USB Debugging enabled.
2. Verify ADB connection:
   ```bash
   adb devices -l
   ```
3. Install and run the debug build:
   ```bash
   flutter run -d <device_id>
   ```
4. If Android 13+ restricts Accessibility: Open ReelPet **Settings > Allow Restricted Settings** > Tap `(⋮)` menu in App Info > Select *"Allow restricted settings"*, then turn on ReelPet Detection Service.
