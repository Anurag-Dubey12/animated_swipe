import 'date_x.dart';

/// Consecutive-day streak ending today (or yesterday, so a streak isn't
/// "lost" before the user has had a chance to practise today).
({int current, int longest}) computeStreak(Iterable<DateTime> activityDays, DateTime today) {
  final days = activityDays.map((d) => d.dateOnly).toSet().toList()..sort();
  if (days.isEmpty) return (current: 0, longest: 0);
  var longest = 1;
  var run = 1;
  for (var i = 1; i < days.length; i++) {
    run = days[i].difference(days[i - 1]).inDays == 1 ? run + 1 : 1;
    if (run > longest) longest = run;
  }
  final t = today.dateOnly;
  final last = days.last;
  final gap = t.difference(last).inDays;
  if (gap > 1) return (current: 0, longest: longest);
  var current = 1;
  for (var i = days.length - 1; i > 0; i--) {
    if (days[i].difference(days[i - 1]).inDays == 1) {
      current++;
    } else {
      break;
    }
  }
  return (current: current, longest: longest);
}
