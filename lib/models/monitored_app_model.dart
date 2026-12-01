class MonitoredAppModel {
  final String packageName;
  final String appName;
  final bool isEnabled;
  final int dailyLimitMinutes;
  final int todayUsageSeconds;

  MonitoredAppModel({
    required this.packageName,
    required this.appName,
    this.isEnabled = true,
    this.dailyLimitMinutes = 20,
    this.todayUsageSeconds = 0,
  });

  MonitoredAppModel copyWith({
    String? packageName,
    String? appName,
    bool? isEnabled,
    int? dailyLimitMinutes,
    int? todayUsageSeconds,
  }) {
    return MonitoredAppModel(
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      isEnabled: isEnabled ?? this.isEnabled,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      todayUsageSeconds: todayUsageSeconds ?? this.todayUsageSeconds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'appName': appName,
      'isEnabled': isEnabled,
      'dailyLimitMinutes': dailyLimitMinutes,
      'todayUsageSeconds': todayUsageSeconds,
    };
  }

  factory MonitoredAppModel.fromJson(Map<String, dynamic> json) {
    return MonitoredAppModel(
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      isEnabled: json['isEnabled'] as bool? ?? true,
      dailyLimitMinutes: json['dailyLimitMinutes'] as int? ?? 20,
      todayUsageSeconds: json['todayUsageSeconds'] as int? ?? 0,
    );
  }
}

