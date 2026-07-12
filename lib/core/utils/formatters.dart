import 'package:intl/intl.dart';

abstract final class Formatters {
  static String relativeDate(DateTime date) {
    final Duration diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) {
      return 'just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return DateFormat('d MMM').format(date);
  }

  static String deadline(DateTime date) {
    final DateTime now = DateTime.now();
    final Duration diff = date.difference(now);
    if (diff.isNegative) {
      return 'Closed';
    }
    if (diff.inDays == 0) {
      return 'Closes today';
    }
    if (diff.inDays == 1) {
      return 'Closes tomorrow';
    }
    if (diff.inDays < 14) {
      return 'Closes in ${diff.inDays} days';
    }
    return 'Closes ${DateFormat('d MMM').format(date)}';
  }

  static String fullDate(DateTime date) {
    return DateFormat('d MMMM yyyy').format(date);
  }
}
