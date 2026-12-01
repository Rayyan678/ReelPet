# ReelPet: Technical Verification & Testing Report

**Document Version:** 1.2.0  
**Updated:** 2026-11-11  
**Build Target:** `build/app/outputs/flutter-apk/app-debug.apk` (Debug APK: ~180 MB)  

---

## 1. Test Execution Summary

| Test Category | Suite / Runner | Tests Executed | Passed | Failed | Status |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **Flutter Static Analysis** | `flutter analyze` | Entire project | 0 errors | 0 warnings | **PASS** |
| **Flutter Unit Tests** | `flutter test` | 16 tests | 16 | 0 | **PASS** |
| **Kotlin Native Tests** | Gradle `:app:testDebugUnitTest` | 10 tests | 10 | 0 | **PASS** |
| **Debug APK Compilation** | `flutter build apk --debug` | Android assembleDebug | Built APK | 0 errors | **PASS** |
| **Physical Device Detection** | Real-Device On-Screen Test | Pending Session | Unverified | — | **AWAITING USER RUN** |

---

## 2. Test Suites Detail

### A. Flutter Unit Tests (`16 / 16 PASSED`)
- **`test/pet_engine_test.dart`** (5 tests):
  - `Default pet values are initialized properly` (Lumi, Lv 1, 100 energy, 95 happiness, 50 budget, happy mood).
  - `Pet interaction: petting increases happiness and XP` (+5 happiness, +3 XP).
  - `Feeding focus berry restores energy and consumes coins` (+15 energy, -10 coins).
  - `Manual rest mode switches mood to resting` (Toggles `isManuallyResting`, sets `PetMood.resting`).
  - `Equipping cosmetics updates hat and charm` (Hat & charm persistence).
- **`test/resistance_service_test.dart`** (3 tests):
  - `Default resistance settings are initialized` (15 reels limit, break reminders ON, focus intervention ON).
  - `Starting a focus session updates state and remaining seconds` (Start, pause, resume, cancel lifecycle).
  - `Configuration setters update properties correctly` (Limit, reminder toggles, intervention toggles).
- **`test/reel_event_model_test.dart`** (4 tests):
  - `Parses confirmed reel event correctly`
  - `Parses rejected reel event with rejection reason`
  - `Validates all 4 detection statuses are distinct`
  - `GroundTruthModel calculations for precision, recall, and false positives`
- **`test/simulated_pipeline_test.dart`** (4 tests):
  - `Simulated events aggregate confirmed counts without including probable`
  - `Simulated duplicate suppression suppresses identical signatures`
  - `Foreground package matching rejects mismatched events`
  - `Sliding debounce window filters rapid burst events`

### B. Android Kotlin Unit Tests (`10 / 10 PASSED`)
- **`com.reelpet.DuplicateFilterTest`** (4 tests):
  - 750ms rapid scroll debounce suppression.
  - Content signature equality within 2500ms session window.
  - Distinct signature passing across short-video transitions.
  - Multi-session separation.
- **`com.reelpet.EventValidatorTest`** (6 tests):
  - Viewport container match + signature match -> `CONFIRMED`.
  - Viewport container match without settled signature -> `PROBABLE`.
  - Missing container anchor -> `REJECTED`.
  - Out-of-target package -> `REJECTED`.
  - Ambiguous root node -> `UNCLASSIFIED`.
  - Debounced event -> `REJECTED` with specific rejection reason.

---

## 3. Physical Device Environment & Status

- **Device Detected via ADB:** Samsung Galaxy A72 (`R58R60MJ2HV`)
- **ADB Status:** `device` (Authorized and connected)
- **APK Path:** `E:\Applications\ReelPet\build\app\outputs\flutter-apk\app-debug.apk`
- **Real-World Detection Feasibility Status:** **UNVERIFIED**
  - Per the non-negotiable project rules, reel detection accuracy is **not claimed as verified** until a live manual counting session is performed on the physical phone with active Instagram, YouTube, and TikTok accounts.

---

## 4. Ground-Truth Validation Protocol (For Next Session)

When running the APK on the connected phone:
1. Open ReelPet, navigate to **Settings > Technical Diagnostics > Test Report**.
2. Select target platform (e.g., *Instagram Reels*).
3. Tap **Start Test Session** (Session ID generated).
4. Switch to Instagram Reels and scroll through exactly **20 reels** at normal speed.
5. Return to ReelPet and input **20** as the Ground Truth count.
6. Review precision, recall, false positives, and missed detections.
7. Export CSV for verification record.
