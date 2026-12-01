class ReelEventModel {
  final String eventId;
  final String packageName;
  final String appName;
  final DateTime timestamp;
  final String detectionStatus; // CONFIRMED, PROBABLE, UNCLASSIFIED, REJECTED
  final String confidence;      // HIGH, MEDIUM, LOW, ZERO
  final String detectionAdapter;
  final String sessionId;
  final String contentSignature;
  final String? rejectionReason;

  ReelEventModel({
    required this.eventId,
    required this.packageName,
    required this.appName,
    required this.timestamp,
    required this.detectionStatus,
    required this.confidence,
    required this.detectionAdapter,
    required this.sessionId,
    this.contentSignature = '',
    this.rejectionReason,
  });

  factory ReelEventModel.fromMap(Map<dynamic, dynamic> map) {
    final rawTs = map['timestamp'];
    final ts = (rawTs is int)
        ? DateTime.fromMillisecondsSinceEpoch(rawTs)
        : DateTime.now();

    return ReelEventModel(
      eventId: map['eventId'] as String? ?? '',
      packageName: map['packageName'] as String? ?? '',
      appName: map['appName'] as String? ?? '',
      timestamp: ts,
      detectionStatus: map['detectionStatus'] as String? ?? 'UNCLASSIFIED',
      confidence: map['confidence'] as String? ?? 'ZERO',
      detectionAdapter: map['detectionAdapter'] as String? ?? '',
      sessionId: map['sessionId'] as String? ?? '',
      contentSignature: map['contentSignature'] as String? ?? '',
      rejectionReason: map['rejectionReason'] as String?,
    );
  }
}

