class Achievement {
  final String achievementId;
  final String title;
  final String description;
  final String icon;
  final bool isUnlocked;
  final int unlockedTimestamp;
  final int rewardCoins;
  final int rewardXp;

  const Achievement({
    required this.achievementId,
    required this.title,
    required this.description,
    required this.icon,
    this.isUnlocked = false,
    this.unlockedTimestamp = 0,
    required this.rewardCoins,
    required this.rewardXp,
  });

  Achievement copyWith({
    bool? isUnlocked,
    int? unlockedTimestamp,
  }) {
    return Achievement(
      achievementId: achievementId,
      title: title,
      description: description,
      icon: icon,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedTimestamp: unlockedTimestamp ?? this.unlockedTimestamp,
      rewardCoins: rewardCoins,
      rewardXp: rewardXp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'achievementId': achievementId,
      'title': title,
      'description': description,
      'icon': icon,
      'isUnlocked': isUnlocked,
      'unlockedTimestamp': unlockedTimestamp,
      'rewardCoins': rewardCoins,
      'rewardXp': rewardXp,
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      achievementId: map['achievementId']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      icon: map['icon']?.toString() ?? '🏆',
      isUnlocked: map['isUnlocked'] == true,
      unlockedTimestamp: (map['unlockedTimestamp'] as num?)?.toInt() ?? 0,
      rewardCoins: (map['rewardCoins'] as num?)?.toInt() ?? 25,
      rewardXp: (map['rewardXp'] as num?)?.toInt() ?? 25,
    );
  }

  static const List<Achievement> defaultAchievements = [
    Achievement(
      achievementId: 'ach_first_focus',
      title: 'First Step into Focus',
      description: 'Completed your very first mindful focus session.',
      icon: '⏳',
      rewardCoins: 50,
      rewardXp: 50,
    ),
    Achievement(
      achievementId: 'ach_first_feed',
      title: 'Master of Appetite',
      description: 'Fed Lumi their first delicious treat from the pantry.',
      icon: '🍓',
      rewardCoins: 25,
      rewardXp: 25,
    ),
    Achievement(
      achievementId: 'ach_first_levelup',
      title: 'New Horizons',
      description: 'Advanced Lumi to Level 2!',
      icon: '⭐',
      rewardCoins: 40,
      rewardXp: 50,
    ),
    Achievement(
      achievementId: 'ach_zen_master',
      title: 'Zen Master',
      description: 'Deepened your mindfulness journey and reached Level 5.',
      icon: '🧘',
      rewardCoins: 100,
      rewardXp: 150,
    ),
    Achievement(
      achievementId: 'ach_living_legend',
      title: 'Living Legend',
      description: 'Reached Pet Level 10 and unlocked the royal Golden Crown.',
      icon: '👑',
      rewardCoins: 250,
      rewardXp: 300,
    ),
    Achievement(
      achievementId: 'ach_budget_hero',
      title: 'Mindful Guardian',
      description: 'Stayed under your reel budget for an entire day.',
      icon: '🛡️',
      rewardCoins: 75,
      rewardXp: 100,
    ),
    Achievement(
      achievementId: 'ach_deep_sleep',
      title: 'Deep Sleep Restorer',
      description: 'Put Lumi to rest and let them recharge peacefully for over 10 minutes.',
      icon: '💤',
      rewardCoins: 40,
      rewardXp: 40,
    ),
    Achievement(
      achievementId: 'ach_fashion_forward',
      title: 'Fashion Pioneer',
      description: 'Equipped your first customized accessory from the wardrobe.',
      icon: '👗',
      rewardCoins: 30,
      rewardXp: 35,
    ),
    Achievement(
      achievementId: 'ach_true_companion',
      title: 'Unbreakable Bond',
      description: 'Reached 100 Friendship with Lumi through consistent caring interactions.',
      icon: '💖',
      rewardCoins: 150,
      rewardXp: 200,
    ),
    Achievement(
      achievementId: 'ach_consistency_champion',
      title: 'Consistency Champion',
      description: 'Completed all 5 daily quests in a single day.',
      icon: '🌟',
      rewardCoins: 120,
      rewardXp: 150,
    ),
  ];
}
