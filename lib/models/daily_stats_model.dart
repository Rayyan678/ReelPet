class DailyStatsModel {
  final String dateString; // YYYY-MM-DD
  final int totalReelSeconds;
  final int totalScrollCount;
  final int interventionsTriggered;
  final int averagePetHealth;
  final int minutesSaved;

  DailyStatsModel({
    required this.dateString,
    this.totalReelSeconds = 0,
    this.totalScrollCount = 0,
    this.interventionsTriggered = 0,
    this.averagePetHealth = 100,
    this.minutesSaved = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'dateString': dateString,
      'totalReelSeconds': totalReelSeconds,
      'totalScrollCount': totalScrollCount,
      'interventionsTriggered': interventionsTriggered,
      'averagePetHealth': averagePetHealth,
      'minutesSaved': minutesSaved,
    };
  }

  factory DailyStatsModel.fromJson(Map<String, dynamic> json) {
    return DailyStatsModel(
      dateString: json['dateString'] as String,
      totalReelSeconds: json['totalReelSeconds'] as int? ?? 0,
      totalScrollCount: json['totalScrollCount'] as int? ?? 0,
      interventionsTriggered: json['interventionsTriggered'] as int? ?? 0,
      averagePetHealth: json['averagePetHealth'] as int? ?? 100,
      minutesSaved: json['minutesSaved'] as int? ?? 0,
    );
  }
}

