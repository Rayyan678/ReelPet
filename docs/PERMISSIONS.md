# Android Permissions & Google Play Policy Specification

**Document Version:** 1.1.0  
**Target Platform:** Android 10+ (API 29–34+)  
**App:** ReelPet  

---

## 1. Declared Permissions & Declarations

ReelPet requests only the permissions required to conduct accurate viewport detection, provide the floating companion overlay, and alert users during prolonged scrolling sessions.

### A. Android Accessibility Service (`android.permission.BIND_ACCESSIBILITY_SERVICE`)
- **Manifest Declaration:** Declared on `ReelAccessibilityService` in `AndroidManifest.xml` protected by the system-level `BIND_ACCESSIBILITY_SERVICE` permission.
- **Activation Path:** Settings > Accessibility > Downloaded Apps > ReelPet Detection Service.
- **Declared Purpose:** Detects view transitions and vertical scroll settling in short-form video viewports (Instagram Reels, YouTube Shorts, TikTok) to quantify reel count and screen time.
- **OEM & Samsung Compatibility Fix:** Removed restrictive static `packageNames` in `accessibility_service_config.xml`. Certain OEM ROMs (Samsung One UI, Xiaomi HyperOS) fail to list downloaded accessibility services if static package filters are set in XML. Instead, universal accessibility event routing is received and strictly filtered in-code inside `ReelAccessibilityService.kt` to:
  - `com.instagram.android`
  - `com.google.android.youtube`
  - `com.zhiliaoapp.musically`
- **Android 13/14+ "Restricted Settings" Handling:** Sideloaded APKs have accessibility grayed out by Android with the message *"Restricted setting: For your security, this setting is currently unavailable."* ReelPet provides an in-app helper button taking the user directly to `Settings.ACTION_APPLICATION_DETAILS_SETTINGS` where they can tap **(⋮) 3 dots > "Allow restricted settings"** and authenticate.

---

### B. Usage Access (`android.permission.PACKAGE_USAGE_STATS`)
- **Manifest Declaration:** `<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" tools:ignore="ProtectedPermissions" />`
- **Activation Path:** Settings > Apps > Special App Access > Usage Access.
- **Declared Purpose:** Cross-verifies the active foreground application package to filter out ghost or background events.
- **Privacy Guarantee:** Does not and cannot read individual reels or user interactions.

---

### C. System Alert Window Overlay (`android.permission.SYSTEM_ALERT_WINDOW`)
- **Manifest Declaration:** `<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />`
- **Activation Path:** Settings > Apps > Special App Access > Appear on top.
- **Declared Purpose:** Enables the floating companion widget (`FloatingPetService`) to display Lumi's live mood and real-time reel counter over active reels applications while scrolling.
- **User Control:** Toggled explicitly by the user from the Dashboard and Settings screen.

---

### D. Foreground Service (`android.permission.FOREGROUND_SERVICE` & `FOREGROUND_SERVICE_SPECIAL_USE`)
- **Manifest Declaration:**
  ```xml
  <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
  <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
  ```
- **Declared Purpose:** Maintains the persistent floating pet overlay lifecycle and sticky notification while other applications are in the foreground.
- **Android 14+ Subtype:** Declared with `android:foregroundServiceType="specialUse"` and property `PROPERTY_SPECIAL_USE_FGS_SUBTYPE` documenting the floating wellbeing companion.

---

### E. Notifications & Vibration (`POST_NOTIFICATIONS`, `VIBRATE`)
- **Manifest Declaration:**
  ```xml
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
  <uses-permission android:name="android.permission.VIBRATE" />
  ```
- **Declared Purpose:** Delivers continuous session break reminders (e.g., after 15 continuous reels) and focus completion notifications.

---

### F. Package Visibility Queries (`<queries>`)
- Target applications are declared explicitly in `AndroidManifest.xml`:
  ```xml
  <queries>
      <package android:name="com.instagram.android" />
      <package android:name="com.google.android.youtube" />
      <package android:name="com.zhiliaoapp.musically" />
  </queries>
  ```
- Complies strictly with Android 11+ Package Visibility guidelines without requesting the high-risk `QUERY_ALL_PACKAGES` permission.

---

## 2. Google Play Policy Compliance & Privacy

1. **Zero Internet Usage:** ReelPet contains **NO `android.permission.INTERNET`**. It is technically impossible for ReelPet to send any user data off the device.
2. **Prominent In-App Disclosures:** The Settings screen displays a clear breakdown of why each permission is required before directing users to system settings.
3. **No Private Content Capture:** ReelPet does not inspect text nodes, keystrokes, messages, or screen pixels.
4. **Data Portability & Purge:** Users can export all event logs to CSV or completely wipe the local database with a single tap.
