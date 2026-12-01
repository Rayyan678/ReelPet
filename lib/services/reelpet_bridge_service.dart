import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import '../models/ground_truth_model.dart';
import '../models/reel_event_model.dart';

class MonitoringStatus {
  final bool isAccessibilityEnabled;
  final bool isUsageAccessGranted;
  final bool isOverlayGranted;
  final bool isNotificationGranted;
  final Map<String, bool> installedApps;

  const MonitoringStatus({
    this.isAccessibilityEnabled = false,
    this.isUsageAccessGranted = false,
    this.isOverlayGranted = false,
    this.isNotificationGranted = false,
    this.installedApps = const {},
  });

  MonitoringStatus copyWith({
    bool? isAccessibilityEnabled,
    bool? isUsageAccessGranted,
    bool? isOverlayGranted,
    bool? isNotificationGranted,
    Map<String, bool>? installedApps,
  }) {
    return MonitoringStatus(
      isAccessibilityEnabled: isAccessibilityEnabled ?? this.isAccessibilityEnabled,
      isUsageAccessGranted: isUsageAccessGranted ?? this.isUsageAccessGranted,
      isOverlayGranted: isOverlayGranted ?? this.isOverlayGranted,
      isNotificationGranted: isNotificationGranted ?? this.isNotificationGranted,
      installedApps: installedApps ?? this.installedApps,
    );
  }
}

class TodaySummary {
  final int confirmedCount;
  final int probableCount;
  final int unclassifiedCount;
  final int rejectedCount;
  final int totalMonitoredSeconds;
  final String currentForegroundApp;

  /// Returns only genuine validated (corroborated CONFIRMED) reel events to ensure
  /// uncorroborated scroll events or partial signals are never counted as reels.
  int get totalTrackedReels => confirmedCount;

  /// Total unconfirmed candidate scroll events (PROBABLE)
  int get unconfirmedReels => probableCount;

  /// Combined total of confirmed and probable events for diagnostic overview
  int get totalCandidates => confirmedCount + probableCount;

  const TodaySummary({
    this.confirmedCount = 0,
    this.probableCount = 0,
    this.unclassifiedCount = 0,
    this.rejectedCount = 0,
    this.totalMonitoredSeconds = 0,
    this.currentForegroundApp = 'None',
  });
}

class ReelPetBridgeService extends ChangeNotifier with WidgetsBindingObserver {
  Timer? _midnightTimer;
  static const MethodChannel _methodChannel = MethodChannel('com.reelpet/bridge');
  static const EventChannel _eventChannel = EventChannel('com.reelpet/events');

  StreamSubscription? _eventSub;

  MonitoringStatus _status = const MonitoringStatus();
  TodaySummary _summary = const TodaySummary();
  List<ReelEventModel> _recentEvents = [];
  List<GroundTruthModel> _groundTruthReports = [];
  List<Map<String, dynamic>> _dailyHistory = [];
  List<Map<String, dynamic>> _sessionHistory = [];
  List<Map<String, dynamic>> _appBreakdown = [];
  Map<String, List<String>> _technicalLimitations = {};
  bool _isFloatingPetActive = false;
  bool _isLoading = false;
  bool _isDisposed = false;

  MonitoringStatus get status => _status;
  TodaySummary get summary => _summary;
  List<ReelEventModel> get recentEvents => _recentEvents;
  List<GroundTruthModel> get groundTruthReports => _groundTruthReports;
  List<Map<String, dynamic>> get dailyHistory => _dailyHistory;
  List<Map<String, dynamic>> get sessionHistory => _sessionHistory;
  List<Map<String, dynamic>> get appBreakdown => _appBreakdown;
  Map<String, List<String>> get technicalLimitations => _technicalLimitations;
  bool get isFloatingPetActive => _isFloatingPetActive;
  bool get isLoading => _isLoading;

  ReelPetBridgeService() {
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
    _initEventListener();
    refreshAll();
  }

  void _scheduleMidnight() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(next.difference(now), () {
      _scheduleMidnight();
      refreshAll();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleMidnight();
      refreshAll();
    }
  }

  void _initEventListener() {
    _eventSub = _eventChannel.receiveBroadcastStream().listen(
      (dynamic data) {
        if (data is Map) {
          final type = data['type'] as String?;
          if (type == 'reel_event') {
            final event = ReelEventModel.fromMap(data);
            _recentEvents.insert(0, event);
            if (_recentEvents.length > 100) _recentEvents.removeLast();
            refreshSummaryOnly();
            fetchDailyHistory();
            fetchAppBreakdown();
          } else if (type == 'service_status') {
            refreshStatusOnly();
          } else if (type == 'app_switched') {
            refreshSummaryOnly();
            fetchSessionHistory();
          }
        }
      },
      onError: (dynamic error) {
        debugPrint('ReelPetBridge event stream error: $error');
      },
    );
  }

  Future<void> refreshAll() async {
    _isLoading = true;
    notifyListeners();

    await Future.wait([
      refreshStatusOnly(),
      refreshSummaryOnly(),
      fetchRecentEvents(),
      fetchDailyHistory(),
      fetchSessionHistory(),
      fetchAppBreakdown(),
      fetchGroundTruthReports(),
      fetchTechnicalLimitations(),
      checkFloatingPetRunning(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshStatusOnly() async {
    try {
      final res = await _methodChannel.invokeMethod('getMonitoringStatus');
      final overlayGranted = await checkOverlayPermission();
      final notifGranted = await checkNotificationPermission();

      if (res is Map) {
        final installedRaw = res['installedApps'] as Map? ?? {};
        final Map<String, bool> parsedInstalled = {};
        installedRaw.forEach((k, v) {
          parsedInstalled[k.toString()] = v == true;
        });

        _status = MonitoringStatus(
          isAccessibilityEnabled: res['isAccessibilityEnabled'] == true,
          isUsageAccessGranted: res['isUsageAccessGranted'] == true,
          isOverlayGranted: overlayGranted,
          isNotificationGranted: notifGranted,
          installedApps: parsedInstalled,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getMonitoringStatus error: $e');
    }
  }

  Future<void> refreshSummaryOnly() async {
    try {
      final res = await _methodChannel.invokeMethod('getTodaySummary');
      if (res is Map) {
        _summary = TodaySummary(
          confirmedCount: (res['confirmedCount'] as num?)?.toInt() ?? 0,
          probableCount: (res['probableCount'] as num?)?.toInt() ?? 0,
          unclassifiedCount: (res['unclassifiedCount'] as num?)?.toInt() ?? 0,
          rejectedCount: (res['rejectedCount'] as num?)?.toInt() ?? 0,
          totalMonitoredSeconds: (res['totalMonitoredSeconds'] as num?)?.toInt() ?? 0,
          currentForegroundApp: res['currentForegroundApp'] as String? ?? 'None',
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getTodaySummary error: $e');
    }
  }

  Future<void> fetchDailyHistory({int days = 7}) async {
    try {
      final res = await _methodChannel.invokeMethod('getDailyHistory', {'days': days});
      if (res is List) {
        _dailyHistory = res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getDailyHistory error: $e');
    }
  }

  Future<void> fetchSessionHistory({int limit = 20}) async {
    try {
      final res = await _methodChannel.invokeMethod('getSessionHistory', {'limit': limit});
      if (res is List) {
        _sessionHistory = res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getSessionHistory error: $e');
    }
  }

  Future<void> fetchAppBreakdown() async {
    try {
      final res = await _methodChannel.invokeMethod('getAppBreakdown');
      if (res is List) {
        _appBreakdown = res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getAppBreakdown error: $e');
    }
  }

  Future<void> fetchRecentEvents({int limit = 50}) async {
    try {
      final res = await _methodChannel.invokeMethod('getRecentEvents', {'limit': limit});
      if (res is List) {
        _recentEvents = res.map((e) => ReelEventModel.fromMap(e as Map)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getRecentEvents error: $e');
    }
  }

  Future<void> fetchGroundTruthReports() async {
    try {
      final res = await _methodChannel.invokeMethod('getGroundTruthReport');
      if (res is List) {
        _groundTruthReports = res.map((e) => GroundTruthModel.fromMap(e as Map)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getGroundTruthReport error: $e');
    }
  }

  Future<void> fetchTechnicalLimitations() async {
    try {
      final res = await _methodChannel.invokeMethod('getTechnicalLimitations');
      if (res is Map) {
        final Map<String, List<String>> map = {};
        res.forEach((k, v) {
          if (v is List) {
            map[k.toString()] = v.map((item) => item.toString()).toList();
          }
        });
        _technicalLimitations = map;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('getTechnicalLimitations error: $e');
    }
  }

  // --- Overlay & Floating Pet Controls ---

  Future<bool> checkOverlayPermission() async {
    try {
      final res = await _methodChannel.invokeMethod('checkOverlayPermission');
      return res == true;
    } catch (e) {
      debugPrint('checkOverlayPermission error: $e');
      return false;
    }
  }

  Future<void> requestOverlayPermission() async {
    try {
      await _methodChannel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      debugPrint('requestOverlayPermission error: $e');
    }
  }

  Future<bool> startFloatingPet() async {
    try {
      final res = await _methodChannel.invokeMethod('startFloatingPet');
      _isFloatingPetActive = res == true;
      notifyListeners();
      return _isFloatingPetActive;
    } catch (e) {
      debugPrint('startFloatingPet error: $e');
      return false;
    }
  }

  Future<bool> stopFloatingPet() async {
    try {
      final res = await _methodChannel.invokeMethod('stopFloatingPet');
      _isFloatingPetActive = false;
      notifyListeners();
      return res == true;
    } catch (e) {
      debugPrint('stopFloatingPet error: $e');
      return false;
    }
  }

  Future<bool> checkFloatingPetRunning() async {
    try {
      final res = await _methodChannel.invokeMethod('isFloatingPetRunning');
      _isFloatingPetActive = res == true;
      notifyListeners();
      return _isFloatingPetActive;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateFloatingPetState({
    required String mood,
    required int reelCount,
    required int energy,
  }) async {
    try {
      await _methodChannel.invokeMethod('updateFloatingPetState', {
        'mood': mood,
        'reelCount': reelCount,
        'energy': energy,
      });
    } catch (e) {
      debugPrint('updateFloatingPetState error: $e');
    }
  }

  // --- Permission Helpers ---

  Future<void> requestAccessibility() async {
    try {
      await _methodChannel.invokeMethod('requestAccessibility');
    } catch (e) {
      debugPrint('requestAccessibility error: $e');
    }
  }

  Future<void> requestUsageAccess() async {
    try {
      await _methodChannel.invokeMethod('requestUsageAccess');
    } catch (e) {
      debugPrint('requestUsageAccess error: $e');
    }
  }

  Future<void> openAppInfoSettings() async {
    try {
      await _methodChannel.invokeMethod('openAppInfoSettings');
    } catch (e) {
      debugPrint('openAppInfoSettings error: $e');
    }
  }

  Future<bool> checkNotificationPermission() async {
    try {
      final res = await _methodChannel.invokeMethod('checkNotificationPermission');
      return res == true;
    } catch (e) {
      return true;
    }
  }

  Future<void> showBreakReminderNotification({
    required String title,
    required String message,
  }) async {
    try {
      await _methodChannel.invokeMethod('showBreakReminderNotification', {
        'title': title,
        'message': message,
      });
    } catch (e) {
      debugPrint('showBreakReminderNotification error: $e');
    }
  }

  // --- Ground Truth & Export ---

  Future<GroundTruthModel?> recordGroundTruth({
    required String sessionId,
    required String packageName,
    required int manualCount,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('recordGroundTruth', {
        'sessionId': sessionId,
        'packageName': packageName,
        'manualCount': manualCount,
      });
      if (res is Map) {
        final model = GroundTruthModel.fromMap(res);
        await fetchGroundTruthReports();
        return model;
      }
    } catch (e) {
      debugPrint('recordGroundTruth error: $e');
    }
    return null;
  }

  Future<String> exportEventsCsv() async {
    try {
      final res = await _methodChannel.invokeMethod('exportEventsCsv');
      return res as String? ?? '';
    } catch (e) {
      debugPrint('exportEventsCsv error: $e');
      return '';
    }
  }

  Future<void> clearAllData() async {
    try {
      await _methodChannel.invokeMethod('clearAllData');
      _recentEvents = [];
      _groundTruthReports = [];
      _dailyHistory = [];
      _sessionHistory = [];
      _appBreakdown = [];
      await refreshSummaryOnly();
      notifyListeners();
    } catch (e) {
      debugPrint('clearAllData error: $e');
    }
  }

  Future<bool> injectSimulatedEvent({
    required String packageName,
    required String appName,
    required String status,
    required String confidence,
    required String adapter,
    required String sessionId,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('injectSimulatedEvent', {
        'packageName': packageName,
        'appName': appName,
        'status': status,
        'confidence': confidence,
        'adapter': adapter,
        'sessionId': sessionId,
      });
      await refreshSummaryOnly();
      await fetchRecentEvents();
      await fetchDailyHistory();
      return res == true;
    } catch (e) {
      debugPrint('injectSimulatedEvent error: $e');
      return false;
    }
  }

  // --- Phase 2: Virtual Pet System Persistence Methods ---

  Future<Map<String, dynamic>?> getPetState() async {
    try {
      final res = await _methodChannel.invokeMethod('getPetState');
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
    } catch (e) {
      debugPrint('getPetState error: $e');
    }
    return null;
  }

  Future<bool> savePetState(Map<String, dynamic> state) async {
    try {
      final res = await _methodChannel.invokeMethod('savePetState', {'state': state});
      return res == true;
    } catch (e) {
      debugPrint('savePetState error: $e');
      return false;
    }
  }

  Future<Map<String, int>> getFoodInventory() async {
    try {
      final res = await _methodChannel.invokeMethod('getFoodInventory');
      if (res is Map) {
        final Map<String, int> inventory = {};
        res.forEach((k, v) {
          inventory[k.toString()] = (v as num).toInt();
        });
        return inventory;
      }
    } catch (e) {
      debugPrint('getFoodInventory error: $e');
    }
    return {};
  }

  Future<bool> setFoodItemCount(String foodId, int count) async {
    try {
      final res = await _methodChannel.invokeMethod('setFoodItemCount', {
        'foodId': foodId,
        'count': count,
      });
      return res == true;
    } catch (e) {
      debugPrint('setFoodItemCount error: $e');
      return false;
    }
  }

  Future<bool> addCoinTransaction({
    required String id,
    required int amount,
    required String reason,
    required String type,
    required int timestamp,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('addCoinTransaction', {
        'id': id,
        'amount': amount,
        'reason': reason,
        'type': type,
        'timestamp': timestamp,
      });
      return res == true;
    } catch (e) {
      debugPrint('addCoinTransaction error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getCoinTransactions({int limit = 50}) async {
    try {
      final res = await _methodChannel.invokeMethod('getCoinTransactions', {'limit': limit});
      if (res is List) {
        return res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (e) {
      debugPrint('getCoinTransactions error: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getDailyQuests(String dateStr) async {
    try {
      final res = await _methodChannel.invokeMethod('getDailyQuests', {'dateStr': dateStr});
      if (res is List) {
        return res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (e) {
      debugPrint('getDailyQuests error: $e');
    }
    return [];
  }

  Future<bool> saveDailyQuests(List<Map<String, dynamic>> quests) async {
    try {
      final res = await _methodChannel.invokeMethod('saveDailyQuests', {'quests': quests});
      return res == true;
    } catch (e) {
      debugPrint('saveDailyQuests error: $e');
      return false;
    }
  }

  Future<bool> updateQuestProgress({
    required String questId,
    required String dateStr,
    required int progress,
    required bool isCompleted,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('updateQuestProgress', {
        'questId': questId,
        'dateStr': dateStr,
        'progress': progress,
        'isCompleted': isCompleted,
      });
      return res == true;
    } catch (e) {
      debugPrint('updateQuestProgress error: $e');
      return false;
    }
  }

  Future<bool> claimQuest({
    required String questId,
    required String dateStr,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('claimQuest', {
        'questId': questId,
        'dateStr': dateStr,
      });
      return res == true;
    } catch (e) {
      debugPrint('claimQuest error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAchievements() async {
    try {
      final res = await _methodChannel.invokeMethod('getAchievements');
      if (res is List) {
        return res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (e) {
      debugPrint('getAchievements error: $e');
    }
    return [];
  }

  Future<bool> saveAchievements(List<Map<String, dynamic>> achievements) async {
    try {
      final res = await _methodChannel.invokeMethod('saveAchievements', {'achievements': achievements});
      return res == true;
    } catch (e) {
      debugPrint('saveAchievements error: $e');
      return false;
    }
  }

  Future<bool> unlockAchievement(String achievementId, int timestamp) async {
    try {
      final res = await _methodChannel.invokeMethod('unlockAchievement', {
        'achievementId': achievementId,
        'timestamp': timestamp,
      });
      return res == true;
    } catch (e) {
      debugPrint('unlockAchievement error: $e');
      return false;
    }
  }

  Future<List<String>> getPurchasedItems() async {
    try {
      final res = await _methodChannel.invokeMethod('getPurchasedItems');
      if (res is List) {
        return res.map((e) => e.toString()).toList();
      }
    } catch (e) {
      debugPrint('getPurchasedItems error: $e');
    }
    return [];
  }

  Future<bool> recordPurchasedItem({
    required String itemId,
    required String category,
    required int timestamp,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('recordPurchasedItem', {
        'itemId': itemId,
        'category': category,
        'timestamp': timestamp,
      });
      return res == true;
    } catch (e) {
      debugPrint('recordPurchasedItem error: $e');
      return false;
    }
  }

  Future<bool> recordSleepSession({
    required String sessionId,
    required int startTime,
    required int endTime,
    required int durationSeconds,
    required int energyRestored,
  }) async {
    try {
      final res = await _methodChannel.invokeMethod('recordSleepSession', {
        'sessionId': sessionId,
        'startTime': startTime,
        'endTime': endTime,
        'durationSeconds': durationSeconds,
        'energyRestored': energyRestored,
      });
      return res == true;
    } catch (e) {
      debugPrint('recordSleepSession error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getSleepSessions({int limit = 20}) async {
    try {
      final res = await _methodChannel.invokeMethod('getSleepSessions', {'limit': limit});
      if (res is List) {
        return res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (e) {
      debugPrint('getSleepSessions error: $e');
    }
    return [];
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    _eventSub?.cancel();
    super.dispose();
  }
}
