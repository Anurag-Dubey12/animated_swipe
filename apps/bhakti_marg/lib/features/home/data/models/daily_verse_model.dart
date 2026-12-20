import '../../domain/entities/daily_verse.dart';

class DailyVerseModel extends DailyVerse {
  const DailyVerseModel({required super.id, required super.source, required super.sanskrit, required super.translation});

  factory DailyVerseModel.fromJson(Map<String, dynamic> json) => DailyVerseModel(
        id: json['id'] as String,
        source: json['source'] as String? ?? '',
        sanskrit: json['sanskrit'] as String? ?? '',
        translation: json['translation'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'source': source, 'sanskrit': sanskrit, 'translation': translation};
}
