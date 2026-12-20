import '../../domain/entities/prayer.dart';

class PrayerModel extends Prayer {
  const PrayerModel({
    required super.id,
    required super.title,
    required super.titleHi,
    required super.type,
    required super.lyrics,
    super.deityIds,
    super.transliteration,
    super.meaning,
    super.audioUrl,
    super.order,
    super.language,
  });

  factory PrayerModel.fromJson(Map<String, dynamic> json) => PrayerModel(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        titleHi: json['titleHi'] as String? ?? '',
        type: PrayerType.parse(json['type'] as String?),
        lyrics: json['lyrics'] as String? ?? '',
        deityIds: List<String>.from(json['deityIds'] as List? ?? const []),
        transliteration: json['transliteration'] as String? ?? '',
        meaning: json['meaning'] as String? ?? '',
        audioUrl: json['audioUrl'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        language: json['language'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleHi': titleHi,
        'type': type.name,
        'lyrics': lyrics,
        'deityIds': deityIds,
        'transliteration': transliteration,
        'meaning': meaning,
        'audioUrl': audioUrl,
        'order': order,
        'language': language,
      };
}
