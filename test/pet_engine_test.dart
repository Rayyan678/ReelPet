import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelpet/models/food_item_model.dart';
import 'package:reelpet/services/pet_engine_service.dart';
import 'package:reelpet/services/reelpet_bridge_service.dart';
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
              'installedApps': {
                'com.instagram.android': true,
                'com.google.android.youtube': true,
                'com.zhiliaoapp.musically': false,
              },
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
          case 'getRecentEvents':
            return [];
          case 'getDailyHistory':
            return [];
          case 'getSessionHistory':
            return [];
          case 'getAppBreakdown':
            return [];
          case 'getTechnicalLimitations':
            return {};
          default:
            return null;
        }
      },
    );
  });

  group('PetEngineService Mood & Energy Tests', () {
    test('Default pet values are initialized properly', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      expect(pet.petName, 'Lumi');
      expect(pet.level, 1);
      expect(pet.energy, 100);
      expect(pet.happiness, 95);
      expect(pet.dailyBudget, 50);
      expect(pet.isManuallyResting, isFalse);
      expect(pet.currentMood, PetMood.happy);

      pet.dispose();
      bridge.dispose();
    });

    test('Pet interaction: petting increases happiness and XP', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialXp = pet.xp;
      pet.pet();

      expect(pet.xp, greaterThan(initialXp));
      expect(pet.happiness, 100);

      pet.dispose();
      bridge.dispose();
    });

    test('Feeding focus berry consumes inventory and awards first feed achievement', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialCount = pet.foodInventory['focus_berry'] ?? 0;
      final initialCoins = pet.focusCoins;
      final fed = pet.feedFocusBerry();

      expect(fed, isTrue);
      expect(pet.foodInventory['focus_berry'], initialCount - 1);
      // Unlocks ach_first_feed (+25 coins)
      expect(pet.focusCoins, initialCoins + 25);
      expect(pet.energy, 100);

      pet.dispose();
      bridge.dispose();
    });

    test('Purchasing food deducts coins and increases inventory', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final food = FoodItem.defaultFoods.firstWhere((f) => f.id == 'energy_crystal');
      final initialCoins = pet.focusCoins;
      final initialCount = pet.foodInventory[food.id] ?? 0;

      final bought = pet.buyFoodItem(food);
      expect(bought, isTrue);
      expect(pet.focusCoins, initialCoins - food.cost);
      expect(pet.foodInventory[food.id], initialCount + 1);

      pet.dispose();
      bridge.dispose();
    });

    test('Manual rest mode switches mood to resting', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      expect(pet.currentMood, PetMood.happy);
      pet.toggleRestingMode();

      expect(pet.isManuallyResting, isTrue);
      expect(pet.currentMood, PetMood.resting);
      expect(pet.currentMood.displayName, 'Resting & Recharging');

      pet.toggleRestingMode();
      expect(pet.isManuallyResting, isFalse);

      pet.dispose();
      bridge.dispose();
    });

    test('Equipping cosmetics updates hat and charm', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      pet.equipCosmetic(hat: 'Wizard Hat', charm: 'Star Pendant');
      expect(pet.equippedHat, 'Wizard Hat');
      expect(pet.equippedCharm, 'Star Pendant');

      pet.dispose();
      bridge.dispose();
    });
  });
}
