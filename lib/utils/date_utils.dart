import 'package:intl/intl.dart';

/// Utility class for working with dates in TaskMate
class AppDateUtils {
  static String formatDateTime(DateTime dateTime) {
    final formatter = DateFormat('EEE, MMM d - h:mm a');
    return formatter.format(dateTime);
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  static bool isUpcoming(DateTime date) {
    final now = DateTime.now();
    return date.isAfter(now) && !isToday(date);
  }
}
