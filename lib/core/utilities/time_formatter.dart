import 'package:intl/intl.dart';

class TimeFormatter {
  static String formatDuration(int seconds) => formatDurationSeconds(seconds);

  static String formatDurationSeconds(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    }
    final int minutes = seconds ~/ 60;
    final int remainingSec = seconds % 60;

    if (minutes < 60) {
      if (remainingSec > 0) {
        return '${minutes}m ${remainingSec}s';
      }
      return '${minutes}m';
    }

    final int hours = minutes ~/ 60;
    final int remMin = minutes % 60;
    return '${hours}h ${remMin}m';
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  static String formatTimeOnly(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }
}

