import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_x.dart' as dx;

/// What a vow counts. Jaap and likhit progress are credited automatically.
enum SankalpKind { jaap, paath, likhit, vrat, custom }

/// A sankalp: a vow to complete [target] units within [durationDays].
class Sankalp extends Equatable {
  const Sankalp({
    required this.id,
    required this.title,
    required this.kind,
    required this.target,
    required this.startDate,
    required this.durationDays,
    this.refId = '',
    this.log = const {},
    this.dailyGoal = 0,
  });

  final String id;
  final String title;
  final SankalpKind kind;
  final int target;
  /// Local date (time ignored).
  final DateTime startDate;
  final int durationDays;
  /// Mantra id (jaap), prayer id (paath) or naam (likhit). Empty: any.
  final String refId;
  /// Progress per day, keyed `yyyy-MM-dd`.
  final Map<String, int> log;
  /// Optional per-day goal (e.g. 11 malas daily); 0 derives the pace.
  final int dailyGoal;

  static String dayKey(DateTime d) => dx.dayKey(d);
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  int get progress => log.values.fold(0, (a, b) => a + b);
  double get fraction => target <= 0 ? 0 : math.min(1, progress / target);
  bool get isComplete => progress >= target;
  DateTime get endDate => dateOnly(startDate).add(Duration(days: durationDays - 1));

  bool isExpired(DateTime today) => !isComplete && dateOnly(today).isAfter(endDate);
  bool isActive(DateTime today) => !isComplete && !isExpired(today);

  /// Days remaining including today.
  int daysLeft(DateTime today) => math.max(0, endDate.difference(dateOnly(today)).inDays + 1);

  int dayNumber(DateTime today) => dateOnly(today).difference(dateOnly(startDate)).inDays + 1;

  int doneOn(DateTime day) => log[dayKey(day)] ?? 0;

  /// What should be done today to finish on time.
  int todayGoal(DateTime today) {
    if (dailyGoal > 0) return dailyGoal;
    final left = daysLeft(today);
    if (left == 0) return 0;
    final remainingBeforeToday = target - progress + doneOn(today);
    return math.max(0, (remainingBeforeToday / left).ceil());
  }

  bool matches(SankalpKind k, String ref) => kind == k && (refId.isEmpty || refId == ref);

  Sankalp addProgress(DateTime day, int amount) {
    final key = dayKey(day);
    return copyWith(log: {...log, key: math.max(0, (log[key] ?? 0) + amount)});
  }

  Sankalp copyWith({String? title, Map<String, int>? log}) => Sankalp(
        id: id,
        title: title ?? this.title,
        kind: kind,
        target: target,
        startDate: startDate,
        durationDays: durationDays,
        refId: refId,
        log: log ?? this.log,
        dailyGoal: dailyGoal,
      );

  @override
  List<Object?> get props => [id, title, kind, target, startDate, durationDays, refId, log, dailyGoal];
}

/// Ready-made traditional vows so starting takes one tap.
class SankalpTemplate {
  const SankalpTemplate({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.kind,
    required this.target,
    required this.days,
    this.refId = '',
    this.dailyGoal = 0,
  });
  final String title;
  final String subtitle;
  final String emoji;
  final SankalpKind kind;
  final int target;
  final int days;
  final String refId;
  final int dailyGoal;

  static const all = <SankalpTemplate>[
    SankalpTemplate(
      title: 'Sava Lakh Jaap · सवा लाख जाप',
      subtitle: '1,25,000 names of your chosen mantra in 40 days',
      emoji: '📿',
      kind: SankalpKind.jaap,
      target: 125000,
      days: 40,
    ),
    SankalpTemplate(
      title: '11 malas daily · 21 days',
      subtitle: '1,188 names every day for 21 days',
      emoji: '🔁',
      kind: SankalpKind.jaap,
      target: 11 * 108 * 21,
      days: 21,
      dailyGoal: 11 * 108,
    ),
    SankalpTemplate(
      title: 'Hanuman Chalisa · 108 paath',
      subtitle: '108 recitations in 40 days',
      emoji: '🚩',
      kind: SankalpKind.paath,
      target: 108,
      days: 40,
      refId: 'hanuman-chalisa',
    ),
    SankalpTemplate(
      title: 'Ram naam lekhan · 11 pages',
      subtitle: 'Write the holy name 1,188 times in 30 days',
      emoji: '✍️',
      kind: SankalpKind.likhit,
      target: 11 * 108,
      days: 30,
    ),
    SankalpTemplate(
      title: 'Ekadashi vrat for a year',
      subtitle: 'Observe all 24 Ekadashis',
      emoji: '🌙',
      kind: SankalpKind.vrat,
      target: 24,
      days: 365,
    ),
    SankalpTemplate(
      title: 'Daily path · 40 days',
      subtitle: 'Nitnem, Gita or Sundar Kand every day for a mandal',
      emoji: '📖',
      kind: SankalpKind.custom,
      target: 40,
      days: 40,
      dailyGoal: 1,
    ),
  ];
}
