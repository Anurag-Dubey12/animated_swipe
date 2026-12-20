import '../../domain/entities/sankalp.dart';

abstract final class SankalpModel {
  static Map<String, dynamic> toJson(Sankalp s) => {
        'id': s.id,
        'title': s.title,
        'kind': s.kind.name,
        'target': s.target,
        'startDate': Sankalp.dayKey(s.startDate),
        'durationDays': s.durationDays,
        'refId': s.refId,
        'log': s.log,
        'dailyGoal': s.dailyGoal,
      };

  static Sankalp fromJson(Map<String, dynamic> j) => Sankalp(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        kind: SankalpKind.values.asNameMap()[j['kind']] ?? SankalpKind.custom,
        target: (j['target'] as num?)?.toInt() ?? 1,
        startDate: DateTime.tryParse(j['startDate'] as String? ?? '') ?? DateTime.now(),
        durationDays: (j['durationDays'] as num?)?.toInt() ?? 1,
        refId: j['refId'] as String? ?? '',
        log: (j['log'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toInt())),
        dailyGoal: (j['dailyGoal'] as num?)?.toInt() ?? 0,
      );
}
