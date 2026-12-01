import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utilities/pet_dialogue_engine.dart';
import '../models/achievement_model.dart';
import '../models/coin_transaction_model.dart';
import '../models/customization_item_model.dart';
import '../models/daily_quest_model.dart';
import '../models/food_item_model.dart';
import '../models/level_definition_model.dart';
import 'reelpet_bridge_service.dart';

enum PetMood {
  happy,
  normal,
  curious,
  tired,
  sleepy,
  resting;

  String get displayName {
    switch (this) {
      case PetMood.happy:
        return 'Happy & Glowing';
      case PetMood.normal:
        return 'Calm & Steady';
      case PetMood.curious:
        return 'Curious';
      case PetMood.tired:
        return 'Tired';
      case PetMood.sleepy:
        return 'Sleepy & Drained';
      case PetMood.resting:
        return 'Resting & Recharging';
    }
  }

  String get statusTag {
    switch (this) {
      case PetMood.happy:
        return 'HAPPY';
      case PetMood.normal:
        return 'NORMAL';
      case PetMood.curious:
        return 'CURIOUS';
      case PetMood.tired:
        return 'TIRED';
      case PetMood.sleepy:
        return 'SLEEPY';
      case PetMood.resting:
        return 'RESTING';
    }
  }

  String get description {
    switch (this) {
      case PetMood.happy:
        return 'Lumi is sparkling with magical energy! Feathered wings are fluttering joyfully.';
      case PetMood.normal:
        return 'Lumi is relaxed and calm. Forehead runes are glowing with a gentle violet aura.';
      case PetMood.curious:
        return 'Lumi notices your screen time increasing. Crystal antennae are twitching with curiosity.';
      case PetMood.tired:
        return 'Lumi is feeling weary. Oversized fluffy ears are drooping as reels increase.';
      case PetMood.sleepy:
        return 'Lumi is exhausted and needs sleep! Forehead runes are dimming. Please close the reels.';
      case PetMood.resting:
        return 'Zzz... Lumi is sleeping peacefully, steadily recovering magical energy.';
    }
  }

  String get dialogue {
    switch (this) {
      case PetMood.happy:
        return '✨ "I feel wonderful! Today is a great day to stay mindful!"';
      case PetMood.normal:
        return '🔮 "Keeping a steady balance! Real life is magical too."';
      case PetMood.curious:
        return '👀 "Ooh, another reel? Make sure you don\'t get trapped in the loop!"';
      case PetMood.tired:
        return '🥱 "Phew... My wings feel so heavy. How about a quick breather?"';
      case PetMood.sleepy:
        return '😴 "I can barely keep my eyes open... Time to put the phone down, friend."';
      case PetMood.resting:
        return '💤 "Zzz... Recharging my magic runes... Sweet dreams..."';
    }
  }
}

class PetEngineService extends ChangeNotifier {
  final ReelPetBridgeService bridgeService;

  // --- 1. Five Independent Needs / Attributes ---
  String _petName = 'Lumi';
  int _happiness = 95; // 0 - 100
  int _energy = 100; // 0 - 100
  int _hunger = 85; // 0 - 100 (100 = full, 0 = starving)
  int _friendship = 50; // 0 - 100
  int _xp = 0; // Total accumulated XP
  int _level = 1;
  int _focusCoins = 100;
  int _dailyBudget = 50;

  // --- 2. Sleep & Rest State ---
  bool _isSleeping = false;
  int _sleepStartTime = 0;

  // --- 3. Wardrobe & Equipped Customizations ---
  String _equippedHat = 'None';
  String _equippedGlasses = 'None';
  String _equippedNeck = 'None';
  String _equippedCharm = 'Amulet of Dawn';
  String _equippedEffect = 'None';
  String _equippedBackground = 'Cozy Chamber';

  // Preview state (for Wardrobe Studio)
  String? _previewHat;
  String? _previewGlasses;
  String? _previewNeck;
  String? _previewCharm;
  String? _previewEffect;
  String? _previewBackground;

  final Set<String> _purchasedItemIds = {'hat_none', 'glasses_none', 'neck_none', 'charm_dawn', 'effect_none', 'bg_chamber'};

  // --- 4. Food Inventory ---
  final Map<String, int> _foodInventory = {
    'focus_berry': 2,
    'magic_apple': 1,
  };

  // --- 5. Coin Transactions Ledger ---
  final List<CoinTransaction> _transactions = [];

  // --- 6. Daily Quests & Achievements ---
  List<DailyQuest> _dailyQuests = [];
  String _lastQuestDate = '';
  List<Achievement> _achievements = [];

  // --- 7. Dialogue & Timers ---
  String _currentDialogue = '✨ "Lumi is happily fluttering by your side!"';
  Timer? _recoveryTimer;
  Timer? _hungerTimer;
  int _lastInteractionTime = 0;
  int _lastHungerTickTime = 0;
  bool _isDisposed = false;

  // --- Getters ---
  String get petName => _petName;
  int get happiness => _happiness;
  int get energy => _energy;
  int get hunger => _hunger;
  int get friendship => _friendship;
  int get xp => _xp;
  int get level => _level;
  int get focusCoins => _focusCoins;
  int get dailyBudget => _dailyBudget;

  bool get isSleeping => _isSleeping;
  bool get isManuallyResting => _isSleeping; // Backwards compatible alias
  int get sleepStartTime => _sleepStartTime;
  int get sleepDurationSeconds {
    if (!_isSleeping || _sleepStartTime == 0) return 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    return ((now - _sleepStartTime) / 1000).clamp(0, 86400).toInt();
  }

  // Active or Previewed Customizations
  String get equippedHat => _previewHat ?? _equippedHat;
  String get equippedGlasses => _previewGlasses ?? _equippedGlasses;
  String get equippedNeck => _previewNeck ?? _equippedNeck;
  String get equippedCharm => _previewCharm ?? _equippedCharm;
  String get equippedEffect => _previewEffect ?? _equippedEffect;
  String get equippedBackground => _previewBackground ?? _equippedBackground;

  bool get isPreviewing =>
      _previewHat != null ||
      _previewGlasses != null ||
      _previewNeck != null ||
      _previewCharm != null ||
      _previewEffect != null ||
      _previewBackground != null;

  Set<String> get purchasedItemIds => Set.unmodifiable(_purchasedItemIds);
  Map<String, int> get foodInventory => Map.unmodifiable(_foodInventory);
  List<CoinTransaction> get transactions => List.unmodifiable(_transactions);
  List<DailyQuest> get dailyQuests => List.unmodifiable(_dailyQuests);
  List<Achievement> get achievements => List.unmodifiable(_achievements);
  String get currentDialogue => _currentDialogue;

  LevelDefinition get currentLevelDefinition => LevelDefinition.getLevelForXp(_xp);
  LevelDefinition? get nextLevelDefinition => LevelDefinition.getNextLevel(_level);
  double get currentLevelProgress {
    final next = nextLevelDefinition;
    if (next == null) return 1.0;
    final currentReq = currentLevelDefinition.requiredTotalXp;
    final span = next.requiredTotalXp - currentReq;
    if (span <= 0) return 1.0;
    return ((_xp - currentReq) / span).clamp(0.0, 1.0);
  }

  PetMood get currentMood {
    if (_isSleeping) return PetMood.resting;

    final trackedReels = bridgeService.summary.totalTrackedReels;
    if (_dailyBudget > 0 && trackedReels >= _dailyBudget) {
      return PetMood.sleepy;
    }

    if (_energy <= 20 || _hunger <= 20) {
      return PetMood.sleepy;
    } else if (_energy <= 40 || _happiness <= 40) {
      return PetMood.tired;
    } else if (_dailyBudget > 0 && trackedReels >= (_dailyBudget * 0.5)) {
      return PetMood.curious;
    } else if (_happiness >= 80 && _energy >= 70 && _hunger >= 60) {
      return PetMood.happy;
    } else {
      return PetMood.normal;
    }
  }

  PetEngineService({required this.bridgeService}) {
    _initDefaults();
    _loadFromStorage();
    _startTimers();
    bridgeService.addListener(_onTrackingUpdated);
  }

  void _initDefaults() {
    _lastInteractionTime = DateTime.now().millisecondsSinceEpoch;
    _lastHungerTickTime = _lastInteractionTime;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _lastQuestDate = today;
    _dailyQuests = DailyQuest.generateDefaultQuestsForDate(today);
    _achievements = List.from(Achievement.defaultAchievements);

    final hour = DateTime.now().hour;
    _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueEngine.getGreetingForHour(hour));
  }

  void _startTimers() {
    // 1. Recovery & Sleep timer: ticks every 30 seconds
    _recoveryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isSleeping) {
        // In sleep mode: recover 1 energy every 30 seconds (up to 100)
        if (_energy < 100) {
          _energy = (_energy + 1).clamp(0, 100);
          if (_happiness < 100) _happiness = (_happiness + 1).clamp(0, 100);
          _syncWithFloatingOverlay();
          _saveToStorage();
          notifyListeners();
        }
      } else {
        // Awake: check if short-video app is active
        final fgApp = bridgeService.summary.currentForegroundApp;
        final isShortsActive = fgApp.contains('instagram') ||
            fgApp.contains('youtube') ||
            fgApp.contains('musically') ||
            fgApp.contains('tiktok');

        if (!isShortsActive) {
          // Off-screen break: recover 1 energy every 60 seconds
          if (_energy < 100) {
            _energy = (_energy + 1).clamp(0, 100);
            _syncWithFloatingOverlay();
            _saveToStorage();
            notifyListeners();
          }
        }
      }

      // Check daily quest date transition (local midnight)
      _checkMidnightTransition();
    });

    // 2. Hunger decay timer: gently decays hunger (-1 every 10 minutes)
    _hungerTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      if (!_isSleeping) {
        if (_hunger > 10) {
          _hunger = (_hunger - 1).clamp(10, 100);
          if (_hunger <= 25) {
            _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueContext.hungerLow);
          }
          _saveToStorage();
          notifyListeners();
        }
      }
    });
  }

  void _checkMidnightTransition() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (_lastQuestDate != today) {
      _lastQuestDate = today;
      _dailyQuests = DailyQuest.generateDefaultQuestsForDate(today);
      _saveDailyQuestsToStorage();
      notifyListeners();
    }
  }

  void _onTrackingUpdated() {
    _recalculateEnergyFromReels();
    _syncWithFloatingOverlay();
    notifyListeners();
  }

  void _recalculateEnergyFromReels() {
    final trackedReels = bridgeService.summary.totalTrackedReels;
    if (_dailyBudget > 0) {
      final drainPerReel = 100.0 / _dailyBudget;
      final remaining = (100.0 - (trackedReels * drainPerReel)).round();
      _energy = remaining.clamp(0, 100);

      // Decrement happiness slightly if over budget
      if (trackedReels > _dailyBudget) {
        final over = trackedReels - _dailyBudget;
        _happiness = (95 - (over * 3)).clamp(15, 100);

        // Exceeded budget: fail/reset uncompleted budget quest
        _revokeBudgetQuestIfNotClaimed();
      } else if (trackedReels >= 5 && trackedReels <= _dailyBudget) {
        // Mindful usage staying within budget
        progressQuest('quest_budget_guard', 1);
      }
    }
  }

  void _revokeBudgetQuestIfNotClaimed() {
    final idx = _dailyQuests.indexWhere((q) => q.questId == 'quest_budget_guard');
    if (idx != -1) {
      final quest = _dailyQuests[idx];
      if (!quest.isClaimed && (quest.isCompleted || quest.currentValue > 0)) {
        _dailyQuests[idx] = quest.copyWith(currentValue: 0, isCompleted: false);
        bridgeService.updateQuestProgress(
          questId: quest.questId,
          dateStr: quest.questDate,
          progress: 0,
          isCompleted: false,
        );
        _saveDailyQuestsToStorage();
        notifyListeners();
      }
    }
  }

  void _syncWithFloatingOverlay() {
    bridgeService.updateFloatingPetState(
      mood: currentMood.statusTag,
      reelCount: bridgeService.summary.totalTrackedReels,
      energy: _energy,
    );
  }

  // --- 8. Interactions: Petting & Playing ---

  void pet() => petLumi();

  void petLumi() {
    _happiness = (_happiness + 6).clamp(0, 100);
    _friendship = (_friendship + 4).clamp(0, 100);
    _lastInteractionTime = DateTime.now().millisecondsSinceEpoch;

    _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueContext.petting);
    _addXp(4, reason: 'Pet interaction');

    // Progress Loving Touch quest
    progressQuest('quest_loving_touch', 1);

    // Check friendship achievement
    if (_friendship >= 100) {
      unlockAchievement('ach_true_companion');
    }

    _syncWithFloatingOverlay();
    _saveToStorage();
    notifyListeners();
  }

  // --- 9. Feeding System & Treats Store ---

  bool _isTransacting = false;

  bool feedFocusBerry() => feedFoodById('focus_berry');
  bool feedFocusSnack() => feedFoodById('focus_berry');

  bool buyFoodItem(FoodItem food, {int quantity = 1}) {
    if (_isTransacting || quantity <= 0) return false;
    _isTransacting = true;
    try {
      final totalCost = food.cost * quantity;
      if (_focusCoins < totalCost) return false;

      _focusCoins -= totalCost;
      final currentCount = _foodInventory[food.id] ?? 0;
      final updatedCount = currentCount + quantity;
      _foodInventory[food.id] = updatedCount;

      _recordTransaction(
        amount: totalCost,
        reason: 'Bought ${quantity}x ${food.name}',
        type: TransactionType.spent,
      );

      bridgeService.setFoodItemCount(food.id, updatedCount);
      _saveToStorage();
      notifyListeners();
      return true;
    } finally {
      _isTransacting = false;
    }
  }

  bool feedFoodById(String foodId) {
    final food = FoodItem.findById(foodId);
    if (food == null) return false;
    return feedFood(food);
  }

  bool feedFood(FoodItem food) {
    if (_isTransacting) return false;
    int currentCount = _foodInventory[food.id] ?? 0;
    if (currentCount <= 0) {
      // If none in inventory, attempt instant buy-and-feed
      if (!buyFoodItem(food)) return false;
      currentCount = _foodInventory[food.id] ?? 0;
    }

    if (currentCount <= 0) return false; // Prevent consuming unavailable food

    _isTransacting = true;
    try {
      // Consume 1 item
      final updatedCount = currentCount - 1;
      _foodInventory[food.id] = updatedCount;
      bridgeService.setFoodItemCount(food.id, updatedCount);

      // Apply food effects
      _hunger = (_hunger + food.hungerRestore).clamp(0, 100);
      _energy = (_energy + food.energyRestore).clamp(0, 100);
      _happiness = (_happiness + food.happinessRestore).clamp(0, 100);
      _friendship = (_friendship + 5).clamp(0, 100);
      _lastInteractionTime = DateTime.now().millisecondsSinceEpoch;
      _lastHungerTickTime = _lastInteractionTime;

      _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueContext.feeding);
      _addXp(food.xpReward, reason: 'Fed ${food.name}');

      // Quests & Achievements
      progressQuest('quest_feed_treats', 1);
      unlockAchievement('ach_first_feed');

      if (_friendship >= 100) {
        unlockAchievement('ach_true_companion');
      }

      _syncWithFloatingOverlay();
      _saveToStorage();
      notifyListeners();
      return true;
    } finally {
      _isTransacting = false;
    }
  }

  // --- 10. Sleep and Rest System ---

  void toggleRestingMode() {
    if (_isSleeping) {
      wakeUp();
    } else {
      startSleep();
    }
  }

  void startSleep() {
    if (_isSleeping) return;
    _isSleeping = true;
    _sleepStartTime = DateTime.now().millisecondsSinceEpoch;
    _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueContext.sleepStart);

    progressQuest('quest_rest_mode', 1);

    _syncWithFloatingOverlay();
    _saveToStorage();
    notifyListeners();
  }

  void wakeUp() {
    if (!_isSleeping) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final durationSec = ((now - _sleepStartTime) / 1000).clamp(0, 86400).toInt();

    // Energy recovery: +1 energy per 30 seconds of rest
    final restoredEnergy = (durationSec / 30).round();
    _energy = (_energy + restoredEnergy).clamp(0, 100);
    _happiness = (_happiness + 5).clamp(0, 100);

    // Record sleep session in SQLite
    final sessionId = 'sleep_$_sleepStartTime';
    bridgeService.recordSleepSession(
      sessionId: sessionId,
      startTime: _sleepStartTime,
      endTime: now,
      durationSeconds: durationSec,
      energyRestored: restoredEnergy,
    );

    // Check deep sleep achievement if rested >= 10 minutes (600s)
    if (durationSec >= 600) {
      unlockAchievement('ach_deep_sleep');
    }

    _isSleeping = false;
    _sleepStartTime = 0;
    _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueContext.wakingUp);

    _syncWithFloatingOverlay();
    _saveToStorage();
    notifyListeners();
  }

  // --- 11. Coin Economy & Transactions ---

  void addCoins(int amount, String reason) {
    if (amount <= 0) return;
    _focusCoins += amount;
    _recordTransaction(
      amount: amount,
      reason: reason,
      type: TransactionType.earned,
    );
    _saveToStorage();
    notifyListeners();
  }

  bool spendCoins(int amount, String reason) {
    if (amount <= 0) return false;
    if (_focusCoins < amount) return false;

    _focusCoins -= amount;
    _recordTransaction(
      amount: amount,
      reason: reason,
      type: TransactionType.spent,
    );
    _saveToStorage();
    notifyListeners();
    return true;
  }

  void _recordTransaction({
    required int amount,
    required String reason,
    required TransactionType type,
  }) {
    final tx = CoinTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}_${_transactions.length}',
      amount: amount,
      reason: reason,
      type: type,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    _transactions.insert(0, tx);
    if (_transactions.length > 100) _transactions.removeLast();

    bridgeService.addCoinTransaction(
      id: tx.id,
      amount: tx.amount,
      reason: tx.reason,
      type: tx.type == TransactionType.earned ? 'EARNED' : 'SPENT',
      timestamp: tx.timestamp,
    );
  }

  // --- 12. XP & 20 Level Progression System ---

  void _addXp(int amount, {required String reason}) {
    if (amount <= 0) return;
    _xp += amount;
    _checkLevelUp();
  }

  void _checkLevelUp() {
    final calculatedLevelDef = LevelDefinition.getLevelForXp(_xp);
    if (calculatedLevelDef.level > _level) {
      final oldLevel = _level;
      final targetLevel = calculatedLevelDef.level;

      // Award bonus coins and check unlocks for every level crossed
      for (int lvl = oldLevel + 1; lvl <= targetLevel; lvl++) {
        final def = LevelDefinition.allLevels.firstWhere(
          (l) => l.level == lvl,
          orElse: () => LevelDefinition.allLevels.last,
        );
        if (def.bonusCoins > 0) {
          addCoins(def.bonusCoins, 'Reached Level $lvl (${def.title})');
        }
        if (lvl == 2) unlockAchievement('ach_first_levelup');
        if (lvl >= 5) unlockAchievement('ach_zen_master');
        if (lvl >= 10) unlockAchievement('ach_living_legend');
      }

      _level = targetLevel;
      _currentDialogue = '⭐ "LEVEL UP to Level $_level (${calculatedLevelDef.title})! Unlocked: ${calculatedLevelDef.unlockName}!"';
      _saveToStorage();
      notifyListeners();
      debugPrint('Pet leveled up from $oldLevel to $_level!');
    }
  }

  // Focus Session Reward Integration
  void addFocusReward({required int coins, required int earnedXp}) {
    addCoins(coins, 'Focus Session Completed');
    _addXp(earnedXp, reason: 'Focus Session Completed');
    _energy = (_energy + 20).clamp(0, 100);
    _happiness = (_happiness + 15).clamp(0, 100);
    _friendship = (_friendship + 8).clamp(0, 100);

    _currentDialogue = PetDialogueEngine.getDialogue(PetDialogueContext.focusComplete);

    // Quests & Achievements
    progressQuest('quest_focus_session', 1);
    unlockAchievement('ach_first_focus');

    if (_friendship >= 100) {
      unlockAchievement('ach_true_companion');
    }

    _syncWithFloatingOverlay();
    _saveToStorage();
    notifyListeners();
  }

  // --- 13. Daily Quests System ---

  void progressQuest(String questId, [int amount = 1]) {
    final idx = _dailyQuests.indexWhere((q) => q.questId == questId);
    if (idx != -1) {
      final quest = _dailyQuests[idx];
      if (!quest.isCompleted) {
        final newProgress = quest.currentValue + amount;
        final isDone = newProgress >= quest.targetValue;
        _dailyQuests[idx] = quest.copyWith(
          currentValue: newProgress,
          isCompleted: isDone,
        );

        bridgeService.updateQuestProgress(
          questId: quest.questId,
          dateStr: quest.questDate,
          progress: newProgress,
          isCompleted: isDone,
        );

        // Check if all quests completed
        if (_dailyQuests.every((q) => q.isCompleted)) {
          unlockAchievement('ach_consistency_champion');
        }

        _saveDailyQuestsToStorage();
        notifyListeners();
      }
    }
  }

  bool claimDailyQuest(String questId) {
    final idx = _dailyQuests.indexWhere((q) => q.questId == questId);
    if (idx != -1) {
      final quest = _dailyQuests[idx];
      if (quest.isCompleted && !quest.isClaimed) {
        _dailyQuests[idx] = quest.copyWith(isClaimed: true);

        // Award rewards
        addCoins(quest.rewardCoins, 'Daily Quest: ${quest.title}');
        _addXp(quest.rewardXp, reason: 'Daily Quest: ${quest.title}');

        bridgeService.claimQuest(questId: quest.questId, dateStr: quest.questDate);
        _saveDailyQuestsToStorage();
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  // --- 14. Achievements System ---

  void unlockAchievement(String achievementId) {
    final idx = _achievements.indexWhere((a) => a.achievementId == achievementId);
    if (idx != -1) {
      final ach = _achievements[idx];
      if (!ach.isUnlocked) {
        final now = DateTime.now().millisecondsSinceEpoch;
        _achievements[idx] = ach.copyWith(
          isUnlocked: true,
          unlockedTimestamp: now,
        );

        // Reward coins and XP
        addCoins(ach.rewardCoins, 'Achievement: ${ach.title}');
        _addXp(ach.rewardXp, reason: 'Achievement: ${ach.title}');

        _currentDialogue = '🏆 "Achievement Unlocked: ${ach.title}! +${ach.rewardCoins} coins!"';
        bridgeService.unlockAchievement(achievementId, now);
        _saveAchievementsToStorage();
        notifyListeners();
      }
    }
  }

  // --- 15. Wardrobe & Customization Studio ---

  bool isItemUnlocked(CustomizationItem item) {
    if (item.cost == 0 && item.unlockLevel <= 1) return true;
    if (_purchasedItemIds.contains(item.id)) return true;
    return _level >= item.unlockLevel;
  }

  bool buyCustomizationItem(CustomizationItem item) {
    if (_isTransacting) return false;
    if (isItemUnlocked(item)) {
      equipItem(item);
      return true;
    }

    if (_focusCoins < item.cost) return false;

    _isTransacting = true;
    try {
      _focusCoins -= item.cost;
      _purchasedItemIds.add(item.id);

      _recordTransaction(
        amount: item.cost,
        reason: 'Unlocked ${item.name}',
        type: TransactionType.spent,
      );

      bridgeService.recordPurchasedItem(
        itemId: item.id,
        category: item.category.name.toUpperCase(),
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      equipItem(item);
      unlockAchievement('ach_fashion_forward');
      _saveToStorage();
      notifyListeners();
      return true;
    } finally {
      _isTransacting = false;
    }
  }

  void previewItem(CustomizationItem item) {
    switch (item.category) {
      case CustomizationCategory.hat:
        _previewHat = item.name;
        break;
      case CustomizationCategory.glasses:
        _previewGlasses = item.name;
        break;
      case CustomizationCategory.neck:
        _previewNeck = item.name;
        break;
      case CustomizationCategory.charm:
        _previewCharm = item.name;
        break;
      case CustomizationCategory.effect:
        _previewEffect = item.name;
        break;
      case CustomizationCategory.background:
        _previewBackground = item.name;
        break;
    }
    notifyListeners();
  }

  void revertPreview() {
    _previewHat = null;
    _previewGlasses = null;
    _previewNeck = null;
    _previewCharm = null;
    _previewEffect = null;
    _previewBackground = null;
    notifyListeners();
  }

  void equipItem(CustomizationItem item) {
    revertPreview();
    switch (item.category) {
      case CustomizationCategory.hat:
        _equippedHat = item.name;
        break;
      case CustomizationCategory.glasses:
        _equippedGlasses = item.name;
        break;
      case CustomizationCategory.neck:
        _equippedNeck = item.name;
        break;
      case CustomizationCategory.charm:
        _equippedCharm = item.name;
        break;
      case CustomizationCategory.effect:
        _equippedEffect = item.name;
        break;
      case CustomizationCategory.background:
        _equippedBackground = item.name;
        break;
    }
    _saveToStorage();
    notifyListeners();
  }

  // Backwards-compatible setters
  void equipHat(String hat) {
    _equippedHat = hat;
    _saveToStorage();
    notifyListeners();
  }

  void equipCharm(String charm) {
    _equippedCharm = charm;
    _saveToStorage();
    notifyListeners();
  }

  void equipCosmetic({String? hat, String? charm}) {
    if (hat != null) _equippedHat = hat;
    if (charm != null) _equippedCharm = charm;
    _saveToStorage();
    notifyListeners();
  }

  void setDailyBudget(int budget) {
    if (budget > 0) {
      _dailyBudget = budget;
      _recalculateEnergyFromReels();
      _syncWithFloatingOverlay();
      _saveToStorage();
      notifyListeners();
    }
  }

  void setDialogue(String text) {
    _currentDialogue = text;
    notifyListeners();
  }

  // --- 16. Persistence: SQLite + SharedPreferences Fallback ---

  Future<void> _loadFromStorage() async {
    try {
      // 1. First, attempt to load rich state from native SQLite
      final nativeState = await bridgeService.getPetState();
      if (nativeState != null && nativeState.isNotEmpty) {
        _happiness = (nativeState['happiness'] as num?)?.toInt() ?? 95;
        _energy = (nativeState['energy'] as num?)?.toInt() ?? 100;
        _hunger = (nativeState['hunger'] as num?)?.toInt() ?? 85;
        _friendship = (nativeState['friendship'] as num?)?.toInt() ?? 50;
        _xp = (nativeState['xp'] as num?)?.toInt() ?? 0;
        _level = (nativeState['level'] as num?)?.toInt() ?? 1;
        _focusCoins = (nativeState['coins'] as num?)?.toInt() ?? 100;
        _dailyBudget = (nativeState['dailyBudget'] as num?)?.toInt() ?? 50;
        _isSleeping = nativeState['isSleeping'] == true;
        _sleepStartTime = (nativeState['sleepStartTime'] as num?)?.toInt() ?? 0;
        _equippedHat = nativeState['equippedHat']?.toString() ?? 'None';
        _equippedGlasses = nativeState['equippedGlasses']?.toString() ?? 'None';
        _equippedNeck = nativeState['equippedNeck']?.toString() ?? 'None';
        _equippedCharm = nativeState['equippedCharm']?.toString() ?? 'Amulet of Dawn';
        _equippedEffect = nativeState['equippedEffect']?.toString() ?? 'None';
        _equippedBackground = nativeState['equippedBackground']?.toString() ?? 'Cozy Chamber';
        _lastInteractionTime = (nativeState['lastInteractionTime'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;
        _lastHungerTickTime = (nativeState['lastHungerTick'] as num?)?.toInt() ?? _lastInteractionTime;
      } else {
        // Fallback to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        _petName = prefs.getString('pet_name') ?? 'Lumi';
        _level = prefs.getInt('pet_level') ?? 1;
        _xp = prefs.getInt('pet_xp') ?? 0;
        _energy = prefs.getInt('pet_energy') ?? 100;
        _happiness = prefs.getInt('pet_happiness') ?? 95;
        _hunger = prefs.getInt('pet_hunger') ?? 85;
        _friendship = prefs.getInt('pet_friendship') ?? 50;
        _focusCoins = prefs.getInt('pet_coins') ?? 100;
        _dailyBudget = prefs.getInt('pet_budget') ?? 50;
        _equippedHat = prefs.getString('pet_hat') ?? 'None';
        _equippedGlasses = prefs.getString('pet_glasses') ?? 'None';
        _equippedNeck = prefs.getString('pet_neck') ?? 'None';
        _equippedCharm = prefs.getString('pet_charm') ?? 'Amulet of Dawn';
        _equippedEffect = prefs.getString('pet_effect') ?? 'None';
        _equippedBackground = prefs.getString('pet_bg') ?? 'Cozy Chamber';
      }

      // Check level consistency
      _level = LevelDefinition.getLevelForXp(_xp).level;

      // 2. Load food inventory
      final nativeInventory = await bridgeService.getFoodInventory();
      if (nativeInventory.isNotEmpty) {
        _foodInventory.clear();
        _foodInventory.addAll(nativeInventory);
      }

      // 3. Load purchased items
      final nativePurchased = await bridgeService.getPurchasedItems();
      if (nativePurchased.isNotEmpty) {
        _purchasedItemIds.addAll(nativePurchased);
      }

      // 4. Load transactions
      final nativeTxs = await bridgeService.getCoinTransactions();
      if (nativeTxs.isNotEmpty) {
        _transactions.clear();
        _transactions.addAll(nativeTxs.map((m) => CoinTransaction.fromMap(m)));
      }

      // 5. Load daily quests
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _lastQuestDate = today;
      final nativeQuests = await bridgeService.getDailyQuests(today);
      if (nativeQuests.isNotEmpty) {
        _dailyQuests = nativeQuests.map((m) => DailyQuest.fromMap(m)).toList();
      } else {
        _dailyQuests = DailyQuest.generateDefaultQuestsForDate(today);
        _saveDailyQuestsToStorage();
      }

      // 6. Load achievements
      final nativeAchs = await bridgeService.getAchievements();
      if (nativeAchs.isNotEmpty) {
        _achievements = nativeAchs.map((m) => Achievement.fromMap(m)).toList();
      } else {
        _achievements = List.from(Achievement.defaultAchievements);
        _saveAchievementsToStorage();
      }

      // 7. Realistic offline catch-up
      _applyOfflineCatchUp();

      _recalculateEnergyFromReels();
      _syncWithFloatingOverlay();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading pet storage: $e');
    }
  }

  void _applyOfflineCatchUp() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastInteractionTime > 0) {
      final elapsedMinutes = ((now - _lastInteractionTime) / 60000).toInt();

      // If Lumi was sleeping while app was closed: restore energy (+1 per 30s)
      if (_isSleeping && _sleepStartTime > 0) {
        final durationSec = ((now - _sleepStartTime) / 1000).clamp(0, 86400).toInt();
        final restoredEnergy = (durationSec / 30).round();
        _energy = (_energy + restoredEnergy).clamp(0, 100);
        _happiness = (_happiness + 5).clamp(0, 100);

        // Record offline sleep session in SQLite
        final sessionId = 'sleep_offline_$_sleepStartTime';
        bridgeService.recordSleepSession(
          sessionId: sessionId,
          startTime: _sleepStartTime,
          endTime: now,
          durationSeconds: durationSec,
          energyRestored: restoredEnergy,
        );

        if (durationSec >= 600) {
          unlockAchievement('ach_deep_sleep');
        }

        // Adjust sleep start time to now so subsequent sleep calls don't double count!
        _sleepStartTime = now;
      } else {
        // If awake: decay hunger by 1 per 10 minutes of absence (clamped 0 - 100)
        final hungerDecay = (elapsedMinutes / 10).floor();
        _hunger = (_hunger - hungerDecay).clamp(0, 100);

        // Gentle happiness decay if away for > 12 hours (720 min)
        if (elapsedMinutes > 720) {
          final happyDecay = (elapsedMinutes / 120).floor();
          _happiness = (_happiness - happyDecay).clamp(20, 100);
        }
      }
    }
    _lastInteractionTime = now;
    _lastHungerTickTime = now;
  }

  Future<void> refreshFromStorage() async {
    await _loadFromStorage();
  }

  Future<void> resetToDefaults() async {
    _petName = 'Lumi';
    _happiness = 95;
    _energy = 100;
    _hunger = 85;
    _friendship = 50;
    _xp = 0;
    _level = 1;
    _focusCoins = 100;
    _dailyBudget = 50;
    _isSleeping = false;
    _sleepStartTime = 0;
    _equippedHat = 'None';
    _equippedGlasses = 'None';
    _equippedNeck = 'None';
    _equippedCharm = 'Amulet of Dawn';
    _equippedEffect = 'None';
    _equippedBackground = 'Cozy Chamber';
    _purchasedItemIds
      ..clear()
      ..addAll(['hat_none', 'glasses_none', 'neck_none', 'charm_dawn', 'effect_none', 'bg_chamber']);
    _foodInventory
      ..clear()
      ..addAll({'focus_berry': 2, 'magic_apple': 1});
    _transactions.clear();
    _initDefaults();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _saveToStorage();
    _syncWithFloatingOverlay();
    notifyListeners();
  }

  Future<void> _saveToStorage() async {
    try {
      final stateMap = {
        'happiness': _happiness,
        'energy': _energy,
        'hunger': _hunger,
        'friendship': _friendship,
        'xp': _xp,
        'level': _level,
        'coins': _focusCoins,
        'dailyBudget': _dailyBudget,
        'isSleeping': _isSleeping,
        'sleepStartTime': _sleepStartTime,
        'equippedHat': _equippedHat,
        'equippedGlasses': _equippedGlasses,
        'equippedNeck': _equippedNeck,
        'equippedCharm': _equippedCharm,
        'equippedEffect': _equippedEffect,
        'equippedBackground': _equippedBackground,
        'lastInteractionTime': _lastInteractionTime,
        'lastHungerTick': _lastHungerTickTime,
      };

      // 1. Save to SQLite
      await bridgeService.savePetState(stateMap);

      // 2. Mirror to SharedPreferences for offline/unit test resilience
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pet_name', _petName);
      await prefs.setInt('pet_level', _level);
      await prefs.setInt('pet_xp', _xp);
      await prefs.setInt('pet_energy', _energy);
      await prefs.setInt('pet_happiness', _happiness);
      await prefs.setInt('pet_hunger', _hunger);
      await prefs.setInt('pet_friendship', _friendship);
      await prefs.setInt('pet_coins', _focusCoins);
      await prefs.setInt('pet_budget', _dailyBudget);
      await prefs.setString('pet_hat', _equippedHat);
      await prefs.setString('pet_glasses', _equippedGlasses);
      await prefs.setString('pet_neck', _equippedNeck);
      await prefs.setString('pet_charm', _equippedCharm);
      await prefs.setString('pet_effect', _equippedEffect);
      await prefs.setString('pet_bg', _equippedBackground);
    } catch (e) {
      debugPrint('Error saving pet state: $e');
    }
  }

  Future<void> _saveDailyQuestsToStorage() async {
    try {
      final list = _dailyQuests.map((q) => q.toMap()).toList();
      await bridgeService.saveDailyQuests(list);
    } catch (e) {
      debugPrint('Error saving daily quests: $e');
    }
  }

  Future<void> _saveAchievementsToStorage() async {
    try {
      final list = _achievements.map((a) => a.toMap()).toList();
      await bridgeService.saveAchievements(list);
    } catch (e) {
      debugPrint('Error saving achievements: $e');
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
    _recoveryTimer?.cancel();
    _hungerTimer?.cancel();
    bridgeService.removeListener(_onTrackingUpdated);
    super.dispose();
  }
}
