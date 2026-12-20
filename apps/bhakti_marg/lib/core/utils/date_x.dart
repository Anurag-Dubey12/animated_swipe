import 'package:intl/intl.dart';

extension DateX on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
  String get dayKey => DateFormat('yyyy-MM-dd').format(this);
  String get pretty => DateFormat('EEE, d MMM yyyy').format(this);
  String get short => DateFormat('d MMM').format(this);
  int daysUntil(DateTime other) =>
      other.dateOnly.difference(dateOnly).inDays;
}

/// Time-of-day greeting slot; the UI maps it to a localised string.
enum GreetingSlot { morning, afternoon, evening, night }

GreetingSlot greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 4) return GreetingSlot.night;
  if (h < 12) return GreetingSlot.morning;
  if (h < 17) return GreetingSlot.afternoon;
  if (h < 21) return GreetingSlot.evening;
  return GreetingSlot.night;
}

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
}

String compactCount(int n) {
  if (n >= 10000000) return '${(n / 10000000).toStringAsFixed(1)} Cr';
  if (n >= 100000) return '${(n / 100000).toStringAsFixed(1)} L';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

/// Stable local-date key, e.g. `2027-03-06`.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
