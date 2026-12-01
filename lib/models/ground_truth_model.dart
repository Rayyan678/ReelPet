class GroundTruthModel {
  final String sessionId;
  final String packageName;
  final DateTime timestamp;
  final int manualCount;
  final int confirmedCount;
  final int probableCount;
  final int falsePositives;
  final int missedDetections;
  final double precision;
  final double recall;

  GroundTruthModel({
    required this.sessionId,
    required this.packageName,
    required this.timestamp,
    required this.manualCount,
    required this.confirmedCount,
    required this.probableCount,
    required this.falsePositives,
    required this.missedDetections,
    required this.precision,
    required this.recall,
  });

  factory GroundTruthModel.fromMap(Map<dynamic, dynamic> map) {
    final rawTs = map['timestamp'];
    final ts = (rawTs is int)
        ? DateTime.fromMillisecondsSinceEpoch(rawTs)
        : DateTime.now();

    return GroundTruthModel(
      sessionId: map['sessionId'] as String? ?? '',
      packageName: map['packageName'] as String? ?? '',
      timestamp: ts,
      manualCount: (map['manualCount'] as num?)?.toInt() ?? 0,
      confirmedCount: (map['confirmedCount'] as num?)?.toInt() ?? 0,
      probableCount: (map['probableCount'] as num?)?.toInt() ?? 0,
      falsePositives: (map['falsePositives'] as num?)?.toInt() ?? 0,
      missedDetections: (map['missedDetections'] as num?)?.toInt() ?? 0,
      precision: (map['precision'] as num?)?.toDouble() ?? 0.0,
      recall: (map['recall'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

