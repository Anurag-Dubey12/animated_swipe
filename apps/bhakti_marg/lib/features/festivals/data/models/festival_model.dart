import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/utils/date_x.dart';
import '../../domain/entities/festival.dart';

class FestivalModel extends Festival {
  const FestivalModel({
    required super.id,
    required super.name,
    required super.nameHi,
    required super.date,
    required super.description,
    super.deityIds,
    super.rituals,
    super.isTentative,
    super.tradition,
    super.regions,
    super.names,
  });

  factory FestivalModel.fromJson(Map<String, dynamic> json) => FestivalModel(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        nameHi: json['nameHi'] as String? ?? '',
        date: _parseDate(json['date']),
        description: json['description'] as String? ?? '',
        deityIds: List<String>.from(json['deityIds'] as List? ?? const []),
        rituals: List<String>.from(json['rituals'] as List? ?? const []),
        isTentative: json['isTentative'] as bool? ?? false,
        tradition: json['tradition'] as String? ?? 'hindu',
        regions: List<String>.from(json['regions'] as List? ?? const []),
        names: Map<String, String>.from(json['names'] as Map? ?? const {}),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameHi': nameHi,
        'date': date.dayKey,
        'description': description,
        'deityIds': deityIds,
        'rituals': rituals,
        'isTentative': isTentative,
        'tradition': tradition,
        'regions': regions,
        'names': names,
      };

  static DateTime _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate().dateOnly;
    if (raw is String) return DateTime.parse(raw).dateOnly;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw).dateOnly;
    return DateTime(1970);
  }
}
