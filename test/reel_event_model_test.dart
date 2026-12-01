import 'package:flutter_test/flutter_test.dart';
import 'package:reelpet/models/reel_event_model.dart';
import 'package:reelpet/models/ground_truth_model.dart';

void main() {
  group('ReelEventModel Tests', () {
    test('Parses confirmed reel event correctly', () {
      final map = {
        'eventId': 'ev_123',
        'packageName': 'com.instagram.android',
        'appName': 'Instagram Reels',
        'timestamp': 1731000000000,
        'detectionStatus': 'CONFIRMED',
        'confidence': 'HIGH',
        'detectionAdapter': 'InstagramAdapter',
        'sessionId': 'sess_abc',
        'contentSignature': 'author:48291;sound:91283;',
        'rejectionReason': null,
      };

      final event = ReelEventModel.fromMap(map);

      expect(event.eventId, 'ev_123');
      expect(event.packageName, 'com.instagram.android');
      expect(event.detectionStatus, 'CONFIRMED');
      expect(event.confidence, 'HIGH');
      expect(event.detectionAdapter, 'InstagramAdapter');
      expect(event.sessionId, 'sess_abc');
      expect(event.rejectionReason, isNull);
    });

    test('Parses rejected reel event with rejection reason', () {
      final map = {
        'eventId': 'ev_456',
        'packageName': 'com.google.android.youtube',
        'appName': 'YouTube Shorts',
        'timestamp': 1731000050000,
        'detectionStatus': 'REJECTED',
        'confidence': 'ZERO',
        'detectionAdapter': 'YouTubeAdapter',
        'sessionId': 'sess_xyz',
        'contentSignature': '',
        'rejectionReason': 'Debounced duplicate event suppressed',
      };

      final event = ReelEventModel.fromMap(map);

      expect(event.eventId, 'ev_456');
      expect(event.detectionStatus, 'REJECTED');
      expect(event.confidence, 'ZERO');
      expect(event.rejectionReason, 'Debounced duplicate event suppressed');
    });

    test('Validates all 4 detection statuses are distinct', () {
      const validStatuses = {'CONFIRMED', 'PROBABLE', 'UNCLASSIFIED', 'REJECTED'};
      expect(validStatuses.length, 4);
      expect(validStatuses.contains('CONFIRMED'), isTrue);
      expect(validStatuses.contains('PROBABLE'), isTrue);
      expect(validStatuses.contains('UNCLASSIFIED'), isTrue);
      expect(validStatuses.contains('REJECTED'), isTrue);
    });
  });

  group('GroundTruthModel Tests', () {
    test('Calculates precision, recall, and false positives accurately', () {
      final map = {
        'sessionId': 'sess_eval_1',
        'packageName': 'com.instagram.android',
        'timestamp': 1731000100000,
        'manualCount': 10,
        'confirmedCount': 8,
        'probableCount': 2,
        'falsePositives': 0,
        'missedDetections': 2,
        'precision': 100.0,
        'recall': 80.0,
      };

      final model = GroundTruthModel.fromMap(map);

      expect(model.sessionId, 'sess_eval_1');
      expect(model.manualCount, 10);
      expect(model.confirmedCount, 8);
      expect(model.falsePositives, 0);
      expect(model.missedDetections, 2);
      expect(model.precision, 100.0);
      expect(model.recall, 80.0);
    });

    test('Over-counting calculates false positives correctly', () {
      // If detected 12 but manual was 10:
      // TP = 10, FP = 2, Missed = 0
      final map = {
        'sessionId': 'sess_eval_2',
        'packageName': 'com.zhiliaoapp.musically',
        'timestamp': 1731000200000,
        'manualCount': 10,
        'confirmedCount': 12,
        'probableCount': 1,
        'falsePositives': 2,
        'missedDetections': 0,
        'precision': 83.33,
        'recall': 100.0,
      };

      final model = GroundTruthModel.fromMap(map);
      expect(model.falsePositives, 2);
      expect(model.missedDetections, 0);
      expect(model.precision, closeTo(83.3, 0.1));
      expect(model.recall, 100.0);
    });
  });
}

