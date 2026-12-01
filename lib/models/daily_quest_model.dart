class DailyQuest {
  final String questId;
  final String questDate; // yyyy-MM-dd
  final String title;
  final String description;
  final String icon;
  final int targetValue;
  final int currentValue;
  final bool isCompleted;
  final bool isClaimed;
  final int rewardCoins;
  final int rewardXp;

  const DailyQuest({
    required this.questId,
    required this.questDate,
    required this.title,
    required this.description,
    required this.icon,
    required this.targetValue,
    this.currentValue = 0,
    this.isCompleted = false,
    this.isClaimed = false,
    required this.rewardCoins,
    required this.rewardXp,
  });

  double get progressRatio {
    if (targetValue <= 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  DailyQuest copyWith({
    int? currentValue,
    bool? isCompleted,
    bool? isClaimed,
  }) {
    final newCurrent = currentValue ?? this.currentValue;
    return DailyQuest(
      questId: questId,
      questDate: questDate,
      title: title,
      description: description,
      icon: icon,
      targetValue: targetValue,
      currentValue: newCurrent,
      isCompleted: isCompleted ?? (newCurrent >= targetValue),
      isClaimed: isClaimed ?? this.isClaimed,
      rewardCoins: rewardCoins,
      rewardXp: rewardXp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questId': questId,
      'questDate': questDate,
      'title': title,
      'description': description,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'isCompleted': isCompleted,
      'isClaimed': isClaimed,
      'rewardCoins': rewardCoins,
      'rewardXp': rewardXp,
    };
  }

  factory DailyQuest.fromMap(Map<String, dynamic> map, {String icon = '📜'}) {
    return DailyQuest(
      questId: map['questId']?.toString() ?? '',
      questDate: map['questDate']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      icon: map['icon']?.toString() ?? icon,
      targetValue: (map['targetValue'] as num?)?.toInt() ?? 1,
      currentValue: (map['currentValue'] as num?)?.toInt() ?? 0,
      isCompleted: map['isCompleted'] == true,
      isClaimed: map['isClaimed'] == true,
      rewardCoins: (map['rewardCoins'] as num?)?.toInt() ?? 10,
      rewardXp: (map['rewardXp'] as num?)?.toInt() ?? 10,
    );
  }

  static List<DailyQuest> generateDefaultQuestsForDate(String dateStr) {
    return [
      DailyQuest(
        questId: 'quest_focus_session',
        questDate: dateStr,
        title: 'Mindful Focus Block',
        description: 'Complete at least 1 focus session today without opening reel feeds.',
        icon: '⏳',
        targetValue: 1,
        rewardCoins: 30,
        rewardXp: 40,
      ),
      DailyQuest(
        questId: 'quest_feed_treats',
        questDate: dateStr,
        title: 'Appetite Care',
        description: 'Feed Lumi 2 treats to keep energy and hunger topped up.',
        icon: '🍓',
        targetValue: 2,
        rewardCoins: 25,
        rewardXp: 30,
      ),
      DailyQuest(
        questId: 'quest_loving_touch',
        questDate: dateStr,
        title: 'Loving Touch',
        description: 'Pet and play with Lumi 5 times.',
        icon: '💖',
        targetValue: 5,
        rewardCoins: 15,
        rewardXp: 20,
      ),
      DailyQuest(
        questId: 'quest_rest_mode',
        questDate: dateStr,
        title: 'Rest & Recharge',
        description: 'Spend at least 3 minutes in sleep or rest mode.',
        icon: '💤',
        targetValue: 1,
        rewardCoins: 20,
        rewardXp: 25,
      ),
      DailyQuest(
        questId: 'quest_budget_guard',
        questDate: dateStr,
        title: 'Budget Guardian',
        description: 'Stay completely within your configured daily reel budget.',
        icon: '🛡️',
        targetValue: 1,
        rewardCoins: 50,
        rewardXp: 60,
      ),
    ];
  }
}
