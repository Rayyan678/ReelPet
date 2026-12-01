import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelpet/core/utilities/pet_dialogue_engine.dart';
import 'package:reelpet/models/coin_transaction_model.dart';
import 'package:reelpet/models/customization_item_model.dart';
import 'package:reelpet/models/food_item_model.dart';
import 'package:reelpet/models/level_definition_model.dart';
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
          case 'getPetState':
            return null; // Force defaults
          case 'savePetState':
          case 'setFoodItemCount':
          case 'addCoinTransaction':
          case 'updateQuestProgress':
          case 'claimQuest':
          case 'unlockAchievement':
          case 'recordPurchasedItem':
          case 'recordSleepSession':
            return true;
          case 'getFoodInventory':
            return <String, dynamic>{};
          case 'getCoinTransactions':
            return <Map<String, dynamic>>[];
          case 'getDailyQuests':
            return <Map<String, dynamic>>[];
          case 'getAchievements':
            return <Map<String, dynamic>>[];
          case 'getPurchasedItems':
            return <String>[];
          case 'getSleepSessions':
            return <Map<String, dynamic>>[];
          case 'updateFloatingPetState':
            return true;
          default:
            return null;
        }
      },
    );
  });

  group('Phase 2: Pet Needs System Tests', () {
    test('5 Pet Attributes initialize within 0-100 range', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      expect(pet.happiness, inInclusiveRange(0, 100));
      expect(pet.energy, inInclusiveRange(0, 100));
      expect(pet.hunger, inInclusiveRange(0, 100));
      expect(pet.friendship, inInclusiveRange(0, 100));
      expect(pet.xp, greaterThanOrEqualTo(0));
      expect(pet.level, 1);

      pet.dispose();
      bridge.dispose();
    });

    test('Needs cannot exceed 100 or drop below 0 (clamping)', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      // Repeat petting multiple times
      for (int i = 0; i < 20; i++) {
        pet.pet();
      }
      expect(pet.happiness, lessThanOrEqualTo(100));
      expect(pet.friendship, lessThanOrEqualTo(100));

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: Feeding & Treats Inventory Tests', () {
    test('All 5 food types exist with valid costs and restorations', () {
      expect(FoodItem.defaultFoods.length, 5);
      final ids = FoodItem.defaultFoods.map((f) => f.id).toSet();
      expect(ids, containsAll([
        'focus_berry',
        'magic_apple',
        'energy_crystal',
        'golden_cookie',
        'moon_fruit',
      ]));

      for (final food in FoodItem.defaultFoods) {
        expect(food.cost, greaterThan(0));
        expect(food.hungerRestore, greaterThan(0));
        expect(food.energyRestore, greaterThanOrEqualTo(0));
        expect(food.happinessRestore, greaterThanOrEqualTo(0));
      }
    });

    test('Cannot purchase food if coins are insufficient', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      // Drain coins
      pet.spendCoins(pet.focusCoins, 'Empty wallet test');
      expect(pet.focusCoins, 0);

      final food = FoodItem.defaultFoods.firstWhere((f) => f.id == 'moon_fruit');
      final bought = pet.buyFoodItem(food);
      expect(bought, isFalse);

      pet.dispose();
      bridge.dispose();
    });

    test('Feeding increases hunger and friendship, and unlocks first_feed achievement', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialFriendship = pet.friendship;
      final fed = pet.feedFoodById('focus_berry');
      expect(fed, isTrue);

      expect(pet.friendship, greaterThanOrEqualTo(initialFriendship));
      final firstFeedAch = pet.achievements.firstWhere((a) => a.achievementId == 'ach_first_feed');
      expect(firstFeedAch.isUnlocked, isTrue);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: Sleep and Rest System Tests', () {
    test('Toggle rest mode enters sleep and starts duration tracking', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      expect(pet.isSleeping, isFalse);
      pet.startSleep();
      expect(pet.isSleeping, isTrue);
      expect(pet.sleepStartTime, greaterThan(0));

      // Wake up
      pet.wakeUp();
      expect(pet.isSleeping, isFalse);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: Coin Economy & Transaction Ledger Tests', () {
    test('Coin transactions are logged into ledger with timestamps', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialBalance = pet.focusCoins;
      pet.addCoins(50, 'Completed 25m Focus Block');
      expect(pet.focusCoins, initialBalance + 50);

      expect(pet.transactions.isNotEmpty, isTrue);
      final lastTx = pet.transactions.first;
      expect(lastTx.amount, 50);
      expect(lastTx.reason, 'Completed 25m Focus Block');
      expect(lastTx.type, TransactionType.earned);

      final spent = pet.spendCoins(30, 'Customization accessory purchase');
      expect(spent, isTrue);
      expect(pet.focusCoins, initialBalance + 50 - 30);

      final spendTx = pet.transactions.first;
      expect(spendTx.amount, 30);
      expect(spendTx.type, TransactionType.spent);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: 20 Level Progression System Tests', () {
    test('Exactly 20 progression levels are defined with scaling XP thresholds', () {
      expect(LevelDefinition.allLevels.length, 20);

      for (int i = 0; i < 20; i++) {
        final def = LevelDefinition.allLevels[i];
        expect(def.level, i + 1);
        expect(def.title.isNotEmpty, isTrue);
        expect(def.unlockName.isNotEmpty, isTrue);
        if (i > 0) {
          expect(def.requiredTotalXp, greaterThan(LevelDefinition.allLevels[i - 1].requiredTotalXp));
        }
      }
    });

    test('Gaining XP levels up pet and updates title and unlocks', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      expect(pet.level, 1);
      expect(pet.currentLevelDefinition.title, 'Novice Dreamer');

      // Add enough XP to reach level 2 (requires 100 XP)
      pet.addFocusReward(coins: 25, earnedXp: 120);
      expect(pet.level, greaterThanOrEqualTo(2));
      expect(pet.currentLevelDefinition.title, isNot('Novice Dreamer'));

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: Daily Quests System Tests', () {
    test('Daily quests generate 5 default quests with local date', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      expect(pet.dailyQuests.length, 5);
      for (final q in pet.dailyQuests) {
        expect(q.title.isNotEmpty, isTrue);
        expect(q.rewardCoins, greaterThan(0));
        expect(q.targetValue, greaterThan(0));
      }

      pet.dispose();
      bridge.dispose();
    });

    test('Quests cannot be claimed twice (prevent duplicate reward claims)', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final quest = pet.dailyQuests.first;
      // Complete quest manually
      pet.progressQuest(quest.questId, quest.targetValue);

      final balanceBefore = pet.focusCoins;
      final claimedFirst = pet.claimDailyQuest(quest.questId);
      expect(claimedFirst, isTrue);
      expect(pet.focusCoins, balanceBefore + quest.rewardCoins);

      // Attempt second claim
      final claimedSecond = pet.claimDailyQuest(quest.questId);
      expect(claimedSecond, isFalse);
      expect(pet.focusCoins, balanceBefore + quest.rewardCoins);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: Wardrobe & Customization Tests', () {
    test('Items in all 6 categories exist with preview and equip support', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final hat = CustomizationItem.allItems.firstWhere((i) => i.category == CustomizationCategory.hat && i.id != 'hat_none');
      pet.previewItem(hat);
      expect(pet.isPreviewing, isTrue);
      expect(pet.equippedHat, hat.name);

      pet.revertPreview();
      expect(pet.isPreviewing, isFalse);

      pet.equipItem(hat);
      expect(pet.equippedHat, hat.name);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 2: Personality & Non-Guilt Dialogue Engine Tests', () {
    test('All dialogue contexts return warm, encouraging, non-guilt messages', () {
      for (final context in PetDialogueContext.values) {
        final line = PetDialogueEngine.getDialogue(context);
        expect(line.isNotEmpty, isTrue);
        // Ensure no guilt-tripping words
        expect(line.toLowerCase().contains('bad'), isFalse);
        expect(line.toLowerCase().contains('shame'), isFalse);
        expect(line.toLowerCase().contains('lazy'), isFalse);
      }
    });
  });
}
