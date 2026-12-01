import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pet_engine_service.dart';
import 'reelpet_bridge_service.dart';

enum FocusSessionState { idle, running, paused, completed }

class ResistanceService extends ChangeNotifier {
  final ReelPetBridgeService bridgeService;
  final PetEngineService petEngine;

  // Budget & Reminders
  int _sessionReelLimit = 15; // Alert every 15 reels in a session
  bool _breakRemindersEnabled = true;
  bool _focusInterventionEnabled = true;

  // Session Tracking for Break Reminders
  int _sessionReelsCount = 0;
  String _lastForegroundPackage = '';
  DateTime? _sessionStartTime;
  bool _hasPendingBreakReminder = false;
  String _breakReminderMessage = '';

  // Focus Timer
  FocusSessionState _focusState = FocusSessionState.idle;
  int _targetFocusDurationSeconds = 25 * 60; // 25 minutes
  int _remainingFocusSeconds = 25 * 60;
  Timer? _focusTimer;
  bool _hasActiveResistanceIntervention = false;
  bool _isDisposed = false;

  int get sessionReelLimit => _sessionReelLimit;
  bool get breakRemindersEnabled => _breakRemindersEnabled;
  bool get focusInterventionEnabled => _focusInterventionEnabled;
  int get sessionReelsCount => _sessionReelsCount;
  DateTime? get sessionStartTime => _sessionStartTime;
  bool get hasPendingBreakReminder => _hasPendingBreakReminder;
  String get breakReminderMessage => _breakReminderMessage;

  FocusSessionState get focusState => _focusState;
  int get targetFocusDurationSeconds => _targetFocusDurationSeconds;
  int get remainingFocusSeconds => _remainingFocusSeconds;
  bool get hasActiveResistanceIntervention => _hasActiveResistanceIntervention;

  double get focusProgress {
    if (_targetFocusDurationSeconds <= 0) return 0.0;
    return 1.0 - (_remainingFocusSeconds / _targetFocusDurationSeconds);
  }

  ResistanceService({
    required this.bridgeService,
    required this.petEngine,
  }) {
    _loadSettings();
    bridgeService.addListener(_onBridgeUpdate);
  }

  void _onBridgeUpdate() {
    final fg = bridgeService.summary.currentForegroundApp;
    final isShorts = fg.contains('instagram') ||
        fg.contains('youtube') ||
        fg.contains('musically') ||
        fg.contains('tiktok');

    if (isShorts) {
      if (_lastForegroundPackage != fg) {
        _lastForegroundPackage = fg;
        _sessionStartTime = DateTime.now();
        _sessionReelsCount = 0;
      }

      // Check if user is scrolling during an ACTIVE focus session
      if (_focusState == FocusSessionState.running && _focusInterventionEnabled) {
        _hasActiveResistanceIntervention = true;
        notifyListeners();
      }
    } else {
      _lastForegroundPackage = '';
      _hasActiveResistanceIntervention = false;
    }
  }

  void recordReelWatchedInSession() {
    _sessionReelsCount++;

    if (_breakRemindersEnabled && _sessionReelsCount >= _sessionReelLimit) {
      _triggerBreakReminder();
    }
  }

  void _triggerBreakReminder() {
    _hasPendingBreakReminder = true;
    _breakReminderMessage =
        'You have swiped $_sessionReelsCount reels in a row! Lumi is getting tired. Time for a refreshing break!';

    bridgeService.showBreakReminderNotification(
      title: 'Mindful Break Reminder',
      message: _breakReminderMessage,
    );

    // Reset session reels after triggering
    _sessionReelsCount = 0;
    notifyListeners();
  }

  void dismissBreakReminder() {
    _hasPendingBreakReminder = false;
    notifyListeners();
  }

  void dismissResistanceIntervention() {
    _hasActiveResistanceIntervention = false;
    notifyListeners();
  }

  // --- Focus Timer Actions ---

  void setFocusDuration(int minutes) {
    if (_focusState == FocusSessionState.idle) {
      _targetFocusDurationSeconds = minutes * 60;
      _remainingFocusSeconds = _targetFocusDurationSeconds;
      notifyListeners();
    }
  }

  void startFocusSession([int? minutes]) {
    if (minutes != null) {
      setFocusDuration(minutes);
    }
    if (_focusState == FocusSessionState.idle || _focusState == FocusSessionState.paused) {
      _focusState = FocusSessionState.running;
      _hasActiveResistanceIntervention = false;

      _focusTimer?.cancel();
      _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingFocusSeconds > 0) {
          _remainingFocusSeconds--;
          notifyListeners();
        } else {
          _completeFocusSession();
        }
      });
      notifyListeners();
    }
  }

  void resumeFocusSession() => startFocusSession();

  void pauseFocusSession() {
    if (_focusState == FocusSessionState.running) {
      _focusTimer?.cancel();
      _focusState = FocusSessionState.paused;
      notifyListeners();
    }
  }

  void stopFocusSession() {
    _focusTimer?.cancel();
    _focusState = FocusSessionState.idle;
    _remainingFocusSeconds = _targetFocusDurationSeconds;
    _hasActiveResistanceIntervention = false;
    notifyListeners();
  }

  void cancelFocusSession() => stopFocusSession();

  void _completeFocusSession() {
    _focusTimer?.cancel();
    _focusState = FocusSessionState.completed;
    _remainingFocusSeconds = 0;
    _hasActiveResistanceIntervention = false;

    // Reward user and pet!
    final minutes = _targetFocusDurationSeconds ~/ 60;
    final earnedCoins = minutes * 2;
    final earnedXp = minutes * 3;
    petEngine.addFocusReward(coins: earnedCoins, earnedXp: earnedXp);

    bridgeService.showBreakReminderNotification(
      title: '🎉 Focus Session Complete!',
      message: 'Great job! You earned $earnedCoins focus coins. Lumi feels energized!',
    );

    notifyListeners();
  }

  // --- Settings Persistence ---

  void setSessionReelLimit(int limit) => updateSettings(sessionLimit: limit);
  void setBreakRemindersEnabled(bool enabled) => updateSettings(breakReminders: enabled);
  void setFocusInterventionEnabled(bool enabled) => updateSettings(focusIntervention: enabled);

  void updateSettings({
    int? sessionLimit,
    bool? breakReminders,
    bool? focusIntervention,
  }) {
    if (sessionLimit != null && sessionLimit > 0) _sessionReelLimit = sessionLimit;
    if (breakReminders != null) _breakRemindersEnabled = breakReminders;
    if (focusIntervention != null) _focusInterventionEnabled = focusIntervention;

    _saveSettings();
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _sessionReelLimit = prefs.getInt('session_reel_limit') ?? 15;
      _breakRemindersEnabled = prefs.getBool('break_reminders_enabled') ?? true;
      _focusInterventionEnabled = prefs.getBool('focus_intervention_enabled') ?? true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading resistance settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('session_reel_limit', _sessionReelLimit);
      await prefs.setBool('break_reminders_enabled', _breakRemindersEnabled);
      await prefs.setBool('focus_intervention_enabled', _focusInterventionEnabled);
    } catch (e) {
      debugPrint('Error saving resistance settings: $e');
    }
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
    _focusTimer?.cancel();
    bridgeService.removeListener(_onBridgeUpdate);
    super.dispose();
  }
}
