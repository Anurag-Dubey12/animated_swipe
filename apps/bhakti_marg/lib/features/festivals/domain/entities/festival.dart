import 'package:equatable/equatable.dart';

class Festival extends Equatable {
  const Festival({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.date,
    required this.description,
    this.deityIds = const [],
    this.rituals = const [],
    this.isTentative = false,
    this.tradition = 'hindu',
    this.regions = const [],
    this.names = const {},
  });

  final String id;
  final String name;
  final String nameHi;
  final DateTime date;
  final String description;
  final List<String> deityIds;
  final List<String> rituals;
  /// Regional panchangs can differ by a day; tentative dates are flagged in UI.
  final bool isTentative;

  /// hindu, sikh, jain or buddhist.
  final String tradition;

  /// Region ids (see DeityRegion); empty means celebrated across India.
  final List<String> regions;

  /// Native-script names keyed by language code, for regional festivals.
  final Map<String, String> names;

  bool get isPanIndian => regions.isEmpty;

  /// Name in the user's language: native name if known, else Hindi or English.
  String localName(String languageCode) => names[languageCode] ?? (languageCode == 'en' ? name : nameHi);

  /// Regions whose festivals matter most to speakers of each UI language.
  static const languageRegions = <String, Set<String>>{
    'hi': {'up', 'bihar', 'rajasthan', 'haryana', 'himalaya'},
    'pa': {'punjab', 'haryana'},
    'mr': {'maharashtra'},
    'gu': {'gujarat', 'sindhi'},
    'bn': {'bengal', 'assam'},
    'or': {'odisha'},
    'ta': {'tamil_nadu'},
    'te': {'andhra'},
    'kn': {'karnataka'},
    'ml': {'kerala'},
  };

  /// Pan-Indian festivals plus those of the regions tied to [languageCode]
  /// or to the user's Ishta Devta. English shows everything.
  bool isRelevantFor(String languageCode, {Iterable<String> extraRegions = const []}) {
    if (isPanIndian || languageCode == 'en') return true;
    final mine = {...?languageRegions[languageCode], ...extraRegions};
    return regions.any(mine.contains);
  }

  @override
  List<Object?> get props => [id, name, nameHi, date, description, deityIds, rituals, isTentative, tradition, regions, names];
}
