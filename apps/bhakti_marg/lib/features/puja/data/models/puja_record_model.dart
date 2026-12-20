import '../../domain/entities/puja_offering.dart';
import '../../domain/entities/puja_record.dart';

abstract final class PujaRecordModel {
  static Map<String, dynamic> toJson(PujaRecord r) => {
        'id': r.id,
        'deityId': r.deityId,
        'offerings': r.offerings.map((o) => o.name).toList(),
        'performedAt': r.performedAt.toIso8601String(),
        'durationSec': r.duration.inSeconds,
      };

  static PujaRecord fromJson(Map<String, dynamic> j) => PujaRecord(
        id: j['id'] as String,
        deityId: j['deityId'] as String? ?? '',
        offerings: (j['offerings'] as List? ?? const [])
            .map((n) => PujaOffering.values.where((o) => o.name == n).firstOrNull)
            .whereType<PujaOffering>()
            .toList(),
        performedAt: DateTime.tryParse(j['performedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
        duration: Duration(seconds: (j['durationSec'] as num?)?.toInt() ?? 0),
      );
}
