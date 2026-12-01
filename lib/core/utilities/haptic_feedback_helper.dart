import 'package:flutter/services.dart';

class HapticFeedbackHelper {
  static void lightImpact() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static void mediumImpact() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static void heavyImpact() {
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  static void alertVibration() {
    try {
      HapticFeedback.vibrate();
    } catch (_) {}
  }
}

