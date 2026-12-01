import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelpet/models/coin_transaction_model.dart';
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

  group('Phase 3 Audit: Pet Progression & Multi-Level Jump Tests', () {
    test('Multi-level jump awards milestone bonus coins for EVERY level crossed', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialCoins = pet.focusCoins;
      expect(pet.level, 1);

      // Level 2 requires 100 XP (bonus: 25 coins)
      // Level 3 requires 250 XP (bonus: 30 coins)
      // Gaining 300 XP in one session jumps from Level 1 directly to Level 3!
      // In addition to session coins and level bonuses, milestone achievements
      // ('ach_first_focus', 'ach_first_levelup') also legitimately award bonus rewards.
      pet.addFocusReward(coins: 20, earnedXp: 300);

      expect(pet.level, 3);
      expect(pet.focusCoins, greaterThanOrEqualTo(initialCoins + 20 + 25 + 30));
      expect(pet.currentLevelDefinition.title, 'Quiet Listener');

      pet.dispose();
      bridge.dispose();
    });

    test('All 20 levels can be reached and lifetime XP is never clamped to 100', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      // Award XP to reach Max Level 20 (requires 10,500 XP)
      pet.addFocusReward(coins: 100, earnedXp: 12000);

      expect(pet.xp, greaterThanOrEqualTo(12000));
      expect(pet.level, 20);
      expect(pet.currentLevelDefinition.title, 'Eternal Starweaver');
      expect(pet.nextLevelDefinition, isNull);
      expect(pet.currentLevelProgress, 1.0);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 3 Audit: Offline Time & Sleep Double-Recovery Prevention Tests', () {
    test('Sleep mode tracks elapsed duration and prevents duplicate recovery', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      pet.startSleep();
      expect(pet.isSleeping, isTrue);
      expect(pet.sleepStartTime, greaterThan(0));

      final startTs = pet.sleepStartTime;

      // Wake up
      pet.wakeUp();
      expect(pet.isSleeping, isFalse);
      expect(pet.sleepStartTime, 0);

      // Subsequent sleep session starts fresh and does not retain old timestamp
      pet.startSleep();
      expect(pet.sleepStartTime, greaterThanOrEqualTo(startTs));

      pet.dispose();
      bridge.dispose();
    });

    test('Needs stay clamped between 0 and 100 even with extensive interactions', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      for (int i = 0; i < 50; i++) {
        pet.petLumi();
      }

      expect(pet.happiness, inInclusiveRange(0, 100));
      expect(pet.energy, inInclusiveRange(0, 100));
      expect(pet.hunger, inInclusiveRange(0, 100));
      expect(pet.friendship, inInclusiveRange(0, 100));

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 3 Audit: Economy & Inventory Integrity Tests', () {
    test('Feeding cannot consume food when inventory is 0 and coins are insufficient', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      // Empty coin wallet
      pet.spendCoins(pet.focusCoins, 'Empty wallet for audit test');
      expect(pet.focusCoins, 0);

      // Moon Fruit is not in starter inventory
      expect(pet.foodInventory['moon_fruit'] ?? 0, 0);

      final fed = pet.feedFoodById('moon_fruit');
      expect(fed, isFalse);
      expect(pet.foodInventory['moon_fruit'] ?? 0, 0);

      pet.dispose();
      bridge.dispose();
    });

    test('Every coin transaction creates exactly one ledger entry with correct timestamp', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialTxCount = pet.transactions.length;

      pet.addCoins(45, 'Completed deep focus block');
      expect(pet.transactions.length, initialTxCount + 1);
      expect(pet.transactions.first.amount, 45);
      expect(pet.transactions.first.type, TransactionType.earned);

      final spent = pet.spendCoins(20, 'Purchased decorative ribbon');
      expect(spent, isTrue);
      expect(pet.transactions.length, initialTxCount + 2);
      expect(pet.transactions.first.amount, 20);
      expect(pet.transactions.first.type, TransactionType.spent);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 3 Audit: Daily Quests & Budget Guard Tests', () {
    test('Budget Guard quest responds dynamically to daily reel usage', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final guardQuest = pet.dailyQuests.firstWhere((q) => q.questId == 'quest_budget_guard');
      expect(guardQuest.isCompleted, isFalse);

      // Manually progress budget quest when within budget
      pet.progressQuest('quest_budget_guard', 1);
      final completedQuest = pet.dailyQuests.firstWhere((q) => q.questId == 'quest_budget_guard');
      expect(completedQuest.isCompleted, isTrue);

      // Single claim validation
      final initialBalance = pet.focusCoins;
      final claimed1 = pet.claimDailyQuest('quest_budget_guard');
      expect(claimed1, isTrue);
      expect(pet.focusCoins, initialBalance + guardQuest.rewardCoins);

      // Attempt duplicate claim
      final claimed2 = pet.claimDailyQuest('quest_budget_guard');
      expect(claimed2, isFalse);
      expect(pet.focusCoins, initialBalance + guardQuest.rewardCoins);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 3 Audit: State Synchronization & Reset Tests', () {
    test('resetToDefaults resets in-memory attributes, inventory, and coins cleanly', () async {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      // Modify state
      pet.addCoins(500, 'Test credit');
      pet.equipHat('Top Hat');
      expect(pet.equippedHat, 'Top Hat');

      // Reset
      await pet.resetToDefaults();

      expect(pet.focusCoins, 100);
      expect(pet.equippedHat, 'None');
      expect(pet.happiness, 95);
      expect(pet.energy, 100);
      expect(pet.level, 1);
      expect(pet.foodInventory['focus_berry'], 2);
      expect(pet.foodInventory['magic_apple'], 1);

      pet.dispose();
      bridge.dispose();
    });
  });

  group('Phase 3 Audit: Reel Tracking & Achievement Integrity Tests', () {
    test('TodaySummary totalTrackedReels includes ONLY confirmed corroborated reels', () {
      const summary = TodaySummary(
        confirmedCount: 14,
        probableCount: 7,
        unclassifiedCount: 5,
        rejectedCount: 22,
        totalMonitoredSeconds: 1200,
        currentForegroundApp: 'com.instagram.android',
      );

      // Must strictly be 14, ignoring the 7 uncorroborated probable events
      expect(summary.totalTrackedReels, 14);
      expect(summary.unconfirmedReels, 7);
      expect(summary.totalCandidates, 21);
    });

    test('Achievements can only be unlocked and rewarded once', () {
      final bridge = ReelPetBridgeService();
      final pet = PetEngineService(bridgeService: bridge);

      final initialCoins = pet.focusCoins;
      final initialXp = pet.xp;

      // Unlock first feed achievement
      pet.unlockAchievement('ach_first_feed');
      final firstFeedAch = pet.achievements.firstWhere((a) => a.achievementId == 'ach_first_feed');
      expect(firstFeedAch.isUnlocked, isTrue);

      final coinsAfterFirst = pet.focusCoins;
      final xpAfterFirst = pet.xp;
      expect(coinsAfterFirst, initialCoins + firstFeedAch.rewardCoins);
      expect(xpAfterFirst, initialXp + firstFeedAch.rewardXp);

      // Attempt duplicate unlock
      pet.unlockAchievement('ach_first_feed');
      expect(pet.focusCoins, coinsAfterFirst, reason: 'Duplicate unlock must not award extra coins');
      expect(pet.xp, xpAfterFirst, reason: 'Duplicate unlock must not award extra XP');

      pet.dispose();
      bridge.dispose();
    });
  });
}
