# ReelPet: System Architecture & Technical Specification

## 1. Architectural Principles & Overview

ReelPet is a local-first, privacy-respecting Android application designed to transform mindless short-form video consumption (Instagram Reels, YouTube Shorts, TikTok) into a mindful journey using an interactive virtual companion: **Lumi the Enchanted Furling**.

### Key Architectural Pillars
1. **100% Local-First & Zero Cloud Dependency**: Zero `android.permission.INTERNET`. All heuristic detection, persistence, analytics, and pet mechanics execute entirely on the user's device.
2. **Structural UI Heuristics (Non-Invasive)**: Video events are corroborated using accessibility node structural signatures without reading text messages, scraping screen content, or capturing video frames.
3. **Dual-Layer Virtual Pet System**: Real-time virtual pet engine decoupled cleanly into platform-independent Dart state management and native Kotlin SQLite v2 persistent storage.
4. **Resilient Native Bridge**: MethodChannels and EventChannels link the Flutter frontend, Android Accessibility Service, and WindowManager Floating Overlay.

```
+---------------------------------------------------------------------------------------------------------+
|                                           Flutter UI Layer                                              |
|  [Main Dashboard]     [Pet Home / Studio]    [7-Day Analytics]    [Focus Pomodoro]    [Settings Center] |
|                                                                                                         |
|  +--------------------------+  +--------------------------+  +---------------------------------------+  |
|  |     PetEngineService     |  |    ResistanceService     |  |         ReelPetBridgeService          |  |
|  | - 5 Needs (Happy/Energy/ |  | - Focus Sessions (15-60m)|  | - Typed MethodChannel wrappers        |  |
|  |   Hunger/Friends/XP)     |  | - Daily Reels Budget     |  | - StreamSubscription handlers         |  |
|  | - 20-Level Progression   |  | - Break Notifications    |  | - Dual SQLite/SharedPreferences sync  |  |
|  | - Treats & Feeding       |  | - Soft Launch Resistance |  +---------------------------------------+  |
|  | - Sleep Recovery (+1/30s)|  +--------------------------+                      |                      |
|  | - Coin Economy & Ledger  |                                                    |                      |
|  | - Daily Quests & Achiev. |                                                    |                      |
|  | - Wardrobe (6 Categories)|                                                    |                      |
|  | - Non-Guilt Dialogue     |                                                    |                      |
|  +--------------------------+                                                    |                      |
+----------------------------------------------------------------------------------|----------------------+
                                                                                   |
                                      MethodChannel ('com.reelpet/bridge')         |
                                      EventChannel  ('com.reelpet/events')         |
                                                                                   v
+---------------------------------------------------------------------------------------------------------+
|                                           Android Native Core                                           |
|                                                                                                         |
|  +-----------------------+     +------------------------+     +--------------------------------------+  |
|  |      monitoring/      |     |       detection/       |     |              storage/                |  |
|  | - ReelAccessibility   |---->| - DetectionEngine      |---->| - EventRepository (SQLite v2)        |  |
|  |   Service             |     | - InstagramAdapter     |     |   * events                           |  |
|  | - AppUsageMonitor     |     | - YouTubeAdapter       |     |   * ground_truth_sessions            |  |
|  +-----------------------+     | - TikTokAdapter        |     |   * pet_state                        |  |
|                                +------------------------+     |   * food_inventory                   |  |
|                                            |                  |   * coin_transactions                |  |
|  +-----------------------+                 v                  |   * daily_quests                     |  |
|  |       overlay/        |     +------------------------+     |   * achievements                     |  |
|  | - FloatingPetService  |<----|      validation/       |     |   * purchased_items                  |  |
|  |   (WindowManager      |     | - DuplicateFilter      |     |   * sleep_sessions                   |  |
|  |    TYPE_APPLICATION_  |     | - EventValidator       |     +--------------------------------------+  |
|  |    OVERLAY)           |     |   (CONFIRMED/PROBABLE) |                                               |
|  +-----------------------+     +------------------------+                                               |
+---------------------------------------------------------------------------------------------------------+
```

---

## 2. Virtual Pet Engine & Mechanics (Phase 2)

### 2.1 The 5 Needs System
Lumi is driven by five core attributes, clamped between 0 and 100 where applicable:
- **Happiness (0–100)**: Increases through petting (+5), feeding treats, completing focus blocks, and healthy usage habits. Decreases when exceeding daily reel budgets.
- **Energy (0–100)**: Decreases during scrolling activity and continuous usage; restored through resting/sleeping mode (+1 per 30 seconds of sleep) or consuming Energy Crystals.
- **Hunger (0–100)**: Gradually decreases over time (-1 every 3 minutes); restored by feeding treats from the pantry.
- **Friendship (0–100)**: Deepens steadily through mindful interactions, feeding, and focus sessions (+5 to +8 per event). Reaching 100 unlocks the *True Companion* achievement.
- **Experience (XP) & 20 Levels**: XP accumulates through legitimate mindful activities (focus sessions, quest completion, daily budget adherence, pet care). Progresses across 20 distinct levels.

### 2.2 Feeding System & Food Items
The treats pantry contains 5 distinct items with specific nutritional and energetic properties:
| Food Item | Cost | Hunger Restore | Energy Restore | Happiness Restore | XP Reward |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Focus Berry** | 10 coins | +15 | +10 | +10 | +10 XP |
| **Magic Apple** | 20 coins | +30 | +20 | +15 | +20 XP |
| **Energy Crystal** | 35 coins | +15 | +50 | +25 | +35 XP |
| **Golden Cookie** | 50 coins | +50 | +30 | +40 | +50 XP |
| **Moon Fruit** | 80 coins | +100 | +100 | +50 | +100 XP |

### 2.3 Sleep & Rest System
- **Rest Mode Activation**: Users or low-energy alerts can trigger Sleep Mode.
- **Visuals**: Lumi's eyes close gently, gentle breathing animations slow down, and ambient "Zzz" floating particles drift upward.
- **Recovery Rate**: Lumi recovers +1 energy every 30 seconds of rest. Instant unlimited recovery is strictly prohibited.
- **Session Persistence**: Start timestamps, wake timestamps, total elapsed seconds, and energy restored are persisted to the native `sleep_sessions` SQLite table. Rest sessions $\ge$ 10 minutes unlock the *Deep Rejuvenation* achievement.

### 2.4 Coin Economy & Transaction Ledger
- Coins are earned strictly through positive behaviors:
  - Completing Pomodoro focus sessions (+25 to +100 coins)
  - Claiming completed daily quests (+15 to +35 coins)
  - Unlocking milestone achievements (+25 to +100 coins)
  - Reaching new level milestones (+25 to +150 bonus coins)
- **Zero Reward for Scrolling**: No coins are ever rewarded for watching short-form content.
- **Re-Entrancy & Double-Tap Protection**: An internal `_isTransacting` concurrency lock guards all coin debit paths (`buyFoodItem`, `feedFood`, `buyCustomizationItem`). Rapid repeated user taps are safely rejected until the in-flight SQLite transaction resolves.
- **Inventory Underflow Guard**: Feeding checks pantry count before executing; if zero inventory and insufficient coins exist, the transaction aborts without mutating state or inventory.
- Every credit and debit is appended to the `coin_transactions` ledger with UUID, amount, reason, transaction type (`EARNED`/`SPENT`), and unix timestamp.

### 2.5 20-Level Progression System
20 progressive milestones with increasing total XP thresholds:
1. Level 1 (0 XP) — *Novice Dreamer*: Focus Berries & Starter Wardrobe
2. Level 2 (100 XP) — *Mindful Seeker*: Magic Apple & Cool Shades
3. Level 3 (250 XP) — *Quiet Listener*: Cute Bow
4. Level 4 (450 XP) — *Scholar Cap*: Scholar Cap
5. Level 5 (700 XP) — *Zen Master*: Energy Crystal & Cozy Scarf
6. Level 6 (1,000 XP) — *Deep Breather*: Starlight Aura
7. Level 7 (1,350 XP) — *Gentle Guardian*: Bell Choker
8. Level 8 (1,750 XP) — *Time Sage*: Top Hat
9. Level 9 (2,200 XP) — *Digital Alchemist*: Golden Cookie
10. Level 10 (2,700 XP) — *Living Legend*: Mystic Forest Backdrop
11. Level 11 (3,250 XP) — *Thoughtful Spirit*: Monocle of Wisdom
12. Level 12 (3,850 XP) — *Focus Monarch*: Royal Crown
13. Level 13 (4,500 XP) — *Harmony Walker*: Crystal Necklace
14. Level 14 (5,200 XP) — *Sanctuary Keeper*: Solar Flare Aura
15. Level 15 (6,000 XP) — *Astral Voyager*: Moon Fruit
16. Level 16 (6,900 XP) — *Chrono Guardian*: Cyber Visor
17. Level 17 (7,900 XP) — *Celestial Companion*: Butterfly Companion
18. Level 18 (9,000 XP) — *Ethereal Sovereign*: Celestial Haven Backdrop
19. Level 19 (10,200 XP) — *Grand Luminary*: Galaxy Swirl Aura
20. Level 20 (11,500 XP) — *Eternal Guide*: Halo of Serenity

- **Multi-Level Jump Iteration**: When an action grants sufficient XP to advance across multiple levels in a single step, the engine loops from `oldLevel + 1` through `targetLevel`, ensuring that milestone bonus coins and achievement unlocks for every traversed level are granted.
- **Restart Idempotency**: Level thresholds and current XP are loaded directly on application boot; level-up checking is suppressed during hydration to prevent re-granting level-up bonuses.

### 2.6 Daily Quests Engine
5 daily objectives reset at local midnight:
1. `quest_focus_session`: Complete 1 mindful focus block.
2. `quest_feed_treats`: Feed Lumi 2 treats from your pantry.
3. `quest_rest_mode`: Let Lumi rest and recharge in sleep mode.
4. `quest_stay_budget`: Stay within today's daily reel budget (triggers upon 5+ reels tracked while $\le \text{dailyBudget}$).
5. `quest_pet_lumi`: Pet Lumi 3 times to show your friendship.
- Duplicate reward claims are prevented by persistent `is_claimed` database flags.
- **Budget Revocation**: If the daily budget is exceeded later in the day, any uncompleted or unclaimed progress on `quest_stay_budget` is immediately revoked.

### 2.7 Wardrobe & Live Canvas Rendering
Accessories across 6 categories:
1. **Hats**: None, Scholar Cap, Top Hat, Crown, Halo of Serenity, Wizard Hat.
2. **Eyewear**: None, Cool Shades, Monocle, Cyber Visor, Star Glasses.
3. **Neckwear**: None, Cute Bow, Cozy Scarf, Bell Choker, Crystal Pendant.
4. **Charms**: None, Amulet of Dawn, Lunar Brooch, Butterfly Companion, Bell of Calm.
5. **Auras**: None, Starlight Sparkles, Mystic Glow, Solar Flare, Galaxy Swirl.
6. **Backdrops**: Cozy Chamber, Mystic Forest, Celestial Haven, Sunset Clouds, Zen Garden.
- Rendered vectorially in Flutter via `AnimatedPetWidget` custom painter.
- Includes a live preview mode in the Wardrobe Studio sheet prior to purchase or equip.

### 2.8 Contextual Non-Guilt Personality Engine
`PetDialogueEngine` provides varied, emotionally supportive, and non-judgmental dialogues for all contexts:
- Greeting & Wakeup
- Feeding & Treats
- Sleep & Rest
- Focus Session Start & Completion
- Break Reminders
- Long Scrolling Sessions (Gentle, caring nudges without shame or guilt)
- Level-Ups & Achievements

### 2.9 Data Lifecycle & Multi-Screen State Synchronization
- **Atomic Data Wipe**: When the user requests a complete reset in Settings, both the native SQLite database/SharedPreferences (`bridge.clearAllData()`) and in-memory engine state (`pet.resetToDefaults()`) are cleared simultaneously, eliminating ghost attributes or lingering wardrobe items.
- **Pull-To-Refresh Synchronization**: Both the Dashboard and Pet Home screens integrate `RefreshIndicator` handlers calling `refreshFromStorage()`, forcing an immediate re-read from native storage.
- **Offline Catch-Up Calculation**: On app startup, `_applyOfflineCatchUp()` calculates elapsed seconds since the last interaction, bounding hunger loss, clamping happiness decay, and recording non-overlapping sleep sessions into SQLite.

---

## 3. Database Schema (SQLite Database Version 2)

Database File: `reelpet_events.db`

### 3.1 Tracking Tables (v1)
```sql
CREATE TABLE events (
    id TEXT PRIMARY KEY,
    timestamp INTEGER NOT NULL,
    platform TEXT NOT NULL,
    event_type TEXT NOT NULL,
    detection_status TEXT NOT NULL,
    confidence_score REAL NOT NULL,
    rejection_reason TEXT,
    screen_state TEXT,
    app_version TEXT
);

CREATE TABLE ground_truth_sessions (
    session_id TEXT PRIMARY KEY,
    start_time INTEGER NOT NULL,
    end_time INTEGER NOT NULL,
    platform TEXT NOT NULL,
    actual_reel_count INTEGER NOT NULL,
    detected_confirmed_count INTEGER NOT NULL,
    detected_probable_count INTEGER NOT NULL,
    notes TEXT
);
```

### 3.2 Virtual Pet System Tables (v2 Migration)
```sql
CREATE TABLE pet_state (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    name TEXT NOT NULL,
    happiness INTEGER NOT NULL,
    energy INTEGER NOT NULL,
    hunger INTEGER NOT NULL,
    friendship INTEGER NOT NULL,
    xp INTEGER NOT NULL,
    level INTEGER NOT NULL,
    coins INTEGER NOT NULL,
    daily_budget INTEGER NOT NULL,
    is_sleeping INTEGER NOT NULL,
    sleep_start_time INTEGER NOT NULL,
    equipped_hat TEXT NOT NULL,
    equipped_glasses TEXT NOT NULL,
    equipped_neck TEXT NOT NULL,
    equipped_charm TEXT NOT NULL,
    equipped_effect TEXT NOT NULL,
    equipped_background TEXT NOT NULL,
    last_interaction INTEGER NOT NULL
);

CREATE TABLE food_inventory (
    food_id TEXT PRIMARY KEY,
    count INTEGER NOT NULL
);

CREATE TABLE coin_transactions (
    id TEXT PRIMARY KEY,
    amount INTEGER NOT NULL,
    reason TEXT NOT NULL,
    transaction_type TEXT NOT NULL,
    timestamp INTEGER NOT NULL
);

CREATE TABLE daily_quests (
    quest_id TEXT NOT NULL,
    quest_date TEXT NOT NULL,
    current_value INTEGER NOT NULL,
    target_value INTEGER NOT NULL,
    is_completed INTEGER NOT NULL,
    is_claimed INTEGER NOT NULL,
    reward_coins INTEGER NOT NULL,
    reward_xp INTEGER NOT NULL,
    PRIMARY KEY (quest_id, quest_date)
);

CREATE TABLE achievements (
    achievement_id TEXT PRIMARY KEY,
    is_unlocked INTEGER NOT NULL,
    unlocked_timestamp INTEGER NOT NULL
);

CREATE TABLE purchased_items (
    item_id TEXT PRIMARY KEY,
    category TEXT NOT NULL,
    timestamp INTEGER NOT NULL
);

CREATE TABLE sleep_sessions (
    session_id TEXT PRIMARY KEY,
    start_time INTEGER NOT NULL,
    end_time INTEGER NOT NULL,
    duration_seconds INTEGER NOT NULL,
    energy_restored INTEGER NOT NULL
);
```

---

## 4. Platform Bridge API (`ReelPetBridge`)

| Method Name | Direction | Parameters | Return Type | Description |
| :--- | :---: | :--- | :--- | :--- |
| `getMonitoringStatus` | Dart $\to$ Kotlin | None | `Map<String, dynamic>` | Service running state, permissions, installed apps |
| `getPetState` | Dart $\to$ Kotlin | None | `Map<String, dynamic>?` | Retrieves persisted pet attributes & equipped gear |
| `savePetState` | Dart $\to$ Kotlin | Pet state attributes map | `Boolean` | Persists pet attributes to SQLite `pet_state` |
| `getFoodInventory` | Dart $\to$ Kotlin | None | `Map<String, Int>` | Retrieves pantry food item counts |
| `setFoodItemCount` | Dart $\to$ Kotlin | `foodId`, `count` | `Boolean` | Updates quantity of specific food item |
| `addCoinTransaction` | Dart $\to$ Kotlin | `id`, `amount`, `reason`, `type`, `timestamp` | `Boolean` | Appends transaction to SQLite ledger |
| `getCoinTransactions`| Dart $\to$ Kotlin | `limit` (optional) | `List<Map>` | Reads recent coin transaction history |
| `getDailyQuests` | Dart $\to$ Kotlin | `dateStr` (yyyy-MM-dd) | `List<Map>` | Fetches daily quests for specific date |
| `saveDailyQuests` | Dart $\to$ Kotlin | List of quest maps | `Boolean` | Persists daily quest states |
| `updateQuestProgress`| Dart $\to$ Kotlin | `questId`, `dateStr`, `progress`, `isCompleted` | `Boolean` | Updates progress for specific quest |
| `claimQuest` | Dart $\to$ Kotlin | `questId`, `dateStr` | `Boolean` | Marks quest reward as claimed |
| `getAchievements` | Dart $\to$ Kotlin | None | `List<Map>` | Fetches unlock status and timestamps |
| `unlockAchievement` | Dart $\to$ Kotlin | `achievementId`, `timestamp` | `Boolean` | Unlocks achievement in SQLite |
| `getPurchasedItems` | Dart $\to$ Kotlin | None | `List<String>` | Returns list of unlocked/purchased item IDs |
| `recordPurchasedItem`| Dart $\to$ Kotlin | `itemId`, `category`, `timestamp` | `Boolean` | Records wardrobe purchase in SQLite |
| `recordSleepSession` | Dart $\to$ Kotlin | Session details map | `Boolean` | Records completed sleep session in SQLite |
| `getSleepSessions` | Dart $\to$ Kotlin | `limit` (optional) | `List<Map>` | Reads sleep history records |
| `updateFloatingPetState` | Dart $\to$ Kotlin | `mood`, `todayReels`, `energy` | `Boolean` | Synchronizes overlay state with Flutter |

---

## 5. Security & Privacy Guarantees
1. **Zero External Network Calls**: The app manifest contains no `android.permission.INTERNET`.
2. **Structural Hashing Only**: Detection filters evaluate Android view hierarchies and accessibility event types without capturing on-screen text, user credentials, or media payloads.
3. **No Screen Recording**: Neither `MediaProjection` nor screenshot APIs are utilized.
4. **Local Data Purge**: Users maintain complete autonomy with one-tap total deletion of the SQLite database and preference stores.

---

## 6. Lifecycle, Subscriptions & Resource Management
1. **EventChannel Streams**: `ReelPetBridgeService` manages a single continuous broadcast subscription to `com.reelpet/events`. The subscription is explicitly canceled in `dispose()`, and `notifyListeners()` is guarded by `_isDisposed`.
2. **Periodic Timers**: `PetEngineService` maintains active recovery (30s) and hunger decay (10m) timers. Both are explicitly canceled in `dispose()`.
3. **Animation Controllers**: In `AnimatedPetWidget`, all 5 animation controllers (`_idleController`, `_flutterController`, `_blinkController`, `_tapBounceController`, `_feedingController`) and the particle controller (`_ctrl`) are disposed on widget unmount.
4. **Offline Framework Verification**: Flutter tool version freshness check stamp is maintained to prevent unwanted network git tag fetching during offline builds.

