import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/streak.dart';
import 'jaap_session.dart';

class JaapStats extends Equatable {
  const JaapStats({
    this.totalCount = 0,
    this.todayCount = 0,
    this.totalMalas = 0,
    this.sessions = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalDuration = Duration.zero,
    this.last7Days = const [0, 0, 0, 0, 0, 0, 0],
  });

  final int totalCount;
  final int todayCount;
  final int totalMalas;
  final int sessions;
  final int currentStreak;
  final int longestStreak;
  final Duration totalDuration;
  /// Counts for the last seven days, oldest first, today last.
  final List<int> last7Days;

  /// Pure aggregation, kept in the domain so it is trivially unit-testable.
  factory JaapStats.from(List<JaapSession> sessions, DateTime now) {
    final today = now.dateOnly;
    var total = 0;
    var todayCount = 0;
    var duration = Duration.zero;
    final week = List<int>.filled(7, 0);
    for (final s in sessions) {
      total += s.count;
      duration += s.duration;
      final day = s.startedAt.dateOnly;
      if (day == today) todayCount += s.count;
      final ago = today.difference(day).inDays;
      if (ago >= 0 && ago < 7) week[6 - ago] += s.count;
    }
    final streak = computeStreak(sessions.where((s) => s.count > 0).map((s) => s.startedAt), now);
    return JaapStats(
      totalCount: total,
      todayCount: todayCount,
      totalMalas: total ~/ 108,
      sessions: sessions.length,
      currentStreak: streak.current,
      longestStreak: streak.longest,
      totalDuration: duration,
      last7Days: week,
    );
  }

  @override
  List<Object?> get props => [totalCount, todayCount, totalMalas, sessions, currentStreak, longestStreak, totalDuration, last7Days];
}
