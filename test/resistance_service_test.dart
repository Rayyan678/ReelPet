import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelpet/services/pet_engine_service.dart';
import 'package:reelpet/services/reelpet_bridge_service.dart';
import 'package:reelpet/services/resistance_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.reelpet/bridge'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getMonitoringStatus':
            return {
              'isAccessibilityEnabled': true,
              'isUsageAccessGranted': true,
              'isOverlayGranted': false,
              'isNotificationGranted': true,
              'installedApps': {},
            };
          case 'getTodaySummary':
            return {
              'confirmedCount': 0,
              'probableCount': 0,
              'unclassifiedCount': 0,
              'rejectedCount': 0,
              'totalMonitoredSeconds': 0,
              'currentForegroundApp': 'None',
            };
          default:
            return null;
        }
      },
    );
  });

  group('ResistanceService Focus & Budget Tests', () {
    test('Default resistance settings are initialized', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);
      final resistance = ResistanceService(bridgeService: bridge, petEngine: pet);

      expect(resistance.sessionReelLimit, 15);
      expect(resistance.breakRemindersEnabled, isTrue);
      expect(resistance.focusInterventionEnabled, isTrue);
      expect(resistance.focusState, FocusSessionState.idle);

      resistance.dispose();
      pet.dispose();
      bridge.dispose();
    });

    test('Starting a focus session updates state and remaining seconds', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);
      final resistance = ResistanceService(bridgeService: bridge, petEngine: pet);

      resistance.startFocusSession(25);
      expect(resistance.focusState, FocusSessionState.running);
      expect(resistance.targetFocusDurationSeconds, 25 * 60);
      expect(resistance.remainingFocusSeconds, 25 * 60);

      resistance.pauseFocusSession();
      expect(resistance.focusState, FocusSessionState.paused);

      resistance.resumeFocusSession();
      expect(resistance.focusState, FocusSessionState.running);

      resistance.cancelFocusSession();
      expect(resistance.focusState, FocusSessionState.idle);

      resistance.dispose();
      pet.dispose();
      bridge.dispose();
    });

    test('Configuration setters update properties correctly', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);
      final resistance = ResistanceService(bridgeService: bridge, petEngine: pet);

      resistance.setSessionReelLimit(20);
      expect(resistance.sessionReelLimit, 20);

      resistance.setBreakRemindersEnabled(false);
      expect(resistance.breakRemindersEnabled, isFalse);

      resistance.setFocusInterventionEnabled(false);
      expect(resistance.focusInterventionEnabled, isFalse);

      resistance.dispose();
      pet.dispose();
      bridge.dispose();
    });
  });
}
