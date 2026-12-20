import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/streak.dart';
import 'puja_offering.dart';

class PujaRecord extends Equatable {
  const PujaRecord({required this.id, required this.deityId, required this.offerings, required this.performedAt, required this.duration});
  final String id;
  final String deityId;
  final List<PujaOffering> offerings;
  final DateTime performedAt;
  final Duration duration;

  @override
  List<Object?> get props => [id, deityId, offerings, performedAt, duration];
}

class PujaStats extends Equatable {
  const PujaStats({this.total = 0, this.thisMonth = 0, this.currentStreak = 0, this.longestStreak = 0, this.favouriteDeityId});
  final int total;
  final int thisMonth;
  final int currentStreak;
  final int longestStreak;
  final String? favouriteDeityId;

  factory PujaStats.from(List<PujaRecord> records, DateTime now) {
    final counts = <String, int>{};
    for (final r in records) {
      counts[r.deityId] = (counts[r.deityId] ?? 0) + 1;
    }
    final fav = counts.entries.isEmpty ? null : (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    final streak = computeStreak(records.map((r) => r.performedAt), now);
    return PujaStats(
      total: records.length,
      thisMonth: records.where((r) => r.performedAt.year == now.year && r.performedAt.month == now.month).length,
      currentStreak: streak.current,
      longestStreak: streak.longest,
      favouriteDeityId: fav,
    );
  }

  bool doneToday(List<PujaRecord> records, DateTime now) => records.any((r) => r.performedAt.isSameDay(now));

  @override
  List<Object?> get props => [total, thisMonth, currentStreak, longestStreak, favouriteDeityId];
}
