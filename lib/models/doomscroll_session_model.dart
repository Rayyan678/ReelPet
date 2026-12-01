class DoomscrollSessionModel {
  final String id;
  final String packageName;
  final String appName;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final int scrollCount;
  final int healthDrained;
  final bool isInterrupted;

  DoomscrollSessionModel({
    required this.id,
    required this.packageName,
    required this.appName,
    required this.startTime,
    this.endTime,
    required this.durationSeconds,
    required this.scrollCount,
    required this.healthDrained,
    this.isInterrupted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'packageName': packageName,
      'appName': appName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationSeconds': durationSeconds,
      'scrollCount': scrollCount,
      'healthDrained': healthDrained,
      'isInterrupted': isInterrupted,
    };
  }

  factory DoomscrollSessionModel.fromJson(Map<String, dynamic> json) {
    return DoomscrollSessionModel(
      id: json['id'] as String,
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime'] as String) : null,
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      scrollCount: json['scrollCount'] as int? ?? 0,
      healthDrained: json['healthDrained'] as int? ?? 0,
      isInterrupted: json['isInterrupted'] as bool? ?? false,
    );
  }
}

