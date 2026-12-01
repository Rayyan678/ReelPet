class AppConstants {
  static const String appName = 'ReelPet';
  static const String appTagline = 'Your Digital Companion Against Doomscrolling';
  static const String appVersion = '1.0.0';

  // Storage keys
  static const String keyPetData = 'reelpet_pet_state_v1';
  static const String keyMonitoredApps = 'reelpet_monitored_apps_v1';
  static const String keyDailyStats = 'reelpet_daily_stats_v1';
  static const String keySessionHistory = 'reelpet_session_history_v1';
  static const String keyUserSettings = 'reelpet_user_settings_v1';

  // Defaults
  static const int defaultDailyReelLimitMinutes = 30;
  static const int defaultMaxConsecutiveScrolls = 15;
  static const int defaultGracePeriodSeconds = 60;

  // Channels
  static const String methodChannelName = 'com.reelpet/bridge';
  static const String eventChannelName = 'com.reelpet/events';
}

