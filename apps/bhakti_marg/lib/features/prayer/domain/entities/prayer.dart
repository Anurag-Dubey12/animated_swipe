import 'package:equatable/equatable.dart';

enum PrayerType {
  aarti('Aarti', 'आरती'),
  chalisa('Chalisa', 'चालीसा'),
  mantra('Mantra', 'मंत्र'),
  stotra('Stotra', 'स्तोत्र'),
  bhajan('Bhajan', 'भजन'),
  gurbani('Gurbani', 'गुरबाणी'),
  meditation('Meditation', 'ध्यान');

  const PrayerType(this.label, this.labelHi);
  final String label;
  final String labelHi;

  static PrayerType parse(String? raw) =>
      PrayerType.values.firstWhere((t) => t.name == raw, orElse: () => PrayerType.mantra);
}

class Prayer extends Equatable {
  const Prayer({
    required this.id,
    required this.title,
    required this.titleHi,
    required this.type,
    required this.lyrics,
    this.deityIds = const [],
    this.transliteration = '',
    this.meaning = '',
    this.audioUrl = '',
    this.order = 0,
    this.language = '',
  });

  final String id;
  final String title;
  final String titleHi;
  final PrayerType type;
  final List<String> deityIds;
  final String lyrics;
  final String transliteration;
  final String meaning;
  /// `https://...` (e.g. Firebase Storage) or `asset:assets/audio/x.wav`.
  final String audioUrl;
  final int order;
  /// Language of the text: sa (Sanskrit), hi, mr, gu, pa, bn, ta, pi (Pali), pra (Prakrit)…
  final String language;

  /// Human label for [language], shown as a small badge.
  String get languageLabel => switch (language) {
        'sa' => 'संस्कृत',
        'hi' => 'हिन्दी',
        'mr' => 'मराठी',
        'gu' => 'ગુજરાતી',
        'pa' => 'ਪੰਜਾਬੀ',
        'bn' => 'বাংলা',
        'ta' => 'தமிழ்',
        'te' => 'తెలుగు',
        'kn' => 'ಕನ್ನಡ',
        'ml' => 'മലയാളം',
        'or' => 'ଓଡ଼ିଆ',
        'pi' => 'Pali',
        'pra' => 'Prakrit',
        _ => '',
      };

  bool get hasAudio => audioUrl.isNotEmpty;

  @override
  List<Object?> get props => [id, title, titleHi, type, deityIds, lyrics, transliteration, meaning, audioUrl, order, language];
}
