import 'package:intl/intl.dart';

/// Strips the time of day.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Sat, 27 Dec"
String formatDay(DateTime d) => DateFormat('EEE, d MMM').format(d);

/// "27 Dec 2026"
String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

/// "Sat"
String weekdayShort(DateTime d) => DateFormat('EEE').format(d);

/// "27"
String dayNumber(DateTime d) => DateFormat('d').format(d);

/// "Dec"
String monthShort(DateTime d) => DateFormat('MMM').format(d);

/// "27 Dec, 6:30 AM"
String formatDateTime(DateTime d) => DateFormat('d MMM, h:mm a').format(d);

/// Minutes after midnight -> "6:30 AM".
String formatMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final suffix = h >= 12 ? 'PM' : 'AM';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} $suffix';
}

/// "in 3 days", "tomorrow", "today", "2 days ago".
String relativeDay(DateTime date, DateTime now) {
  final diff = dateOnly(date).difference(dateOnly(now)).inDays;
  if (diff == 0) return 'today';
  if (diff == 1) return 'tomorrow';
  if (diff == -1) return 'yesterday';
  if (diff > 1) return 'in $diff days';
  return '${-diff} days ago';
}
