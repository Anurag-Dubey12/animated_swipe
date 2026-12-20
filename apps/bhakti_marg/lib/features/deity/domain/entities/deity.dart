import 'package:equatable/equatable.dart';

/// The faith tradition a deity, Guru or saint belongs to. The app adapts its
/// practices: e.g. Sikh entries offer simran and path instead of murti puja.
enum DeityTradition { hindu, sikh, jain, buddhist }

enum DeityCategory { deva, devi, avatar, saint, guru, tirthankara, buddha, sacred }

class Deity extends Equatable {
  const Deity({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.title,
    required this.symbol,
    required this.description,
    required this.mantra,
    required this.mantraHi,
    required this.primaryColor,
    required this.secondaryColor,
    this.otherNames = const [],
    this.weekdays = const [],
    this.offerings = const [],
    this.imageUrl = '',
    this.order = 0,
    this.names = const {},
    this.tradition = DeityTradition.hindu,
    this.category = DeityCategory.deva,
    this.regions = const [],
  });

  final String id;
  /// English name.
  final String name;
  /// Devanagari name.
  final String nameHi;
  final String title;
  final String symbol;
  final String description;
  final String mantra;
  /// The mantra in its original script (Devanagari, Gurmukhi…).
  final String mantraHi;
  /// ARGB colour values.
  final int primaryColor;
  final int secondaryColor;
  final List<String> otherNames;
  /// [DateTime.monday] .. [DateTime.sunday] days traditionally dedicated.
  final List<int> weekdays;
  final List<String> offerings;
  final String imageUrl;
  final int order;
  /// Name in each supported language's own script, keyed by language code.
  final Map<String, String> names;
  final DeityTradition tradition;
  final DeityCategory category;
  /// Region ids from [DeityRegion.all] where this deity is especially loved.
  final List<String> regions;

  bool isDayOf(DateTime date) => weekdays.contains(date.weekday);

  /// The name to show in [languageCode]; English UI shows the native
  /// Devanagari name as a subtitle elsewhere.
  String localName(String languageCode) => names[languageCode] ?? (languageCode == 'en' ? name : nameHi);

  /// Secondary line under [localName]: English when the UI is not English.
  String secondaryName(String languageCode) => languageCode == 'en' ? (names['hi'] ?? nameHi) : name;

  /// Murti puja (diya, flowers, aarti) suits Hindu, Jain and Buddhist
  /// practice; Sikh tradition remembers the Formless through simran and path.
  bool get supportsMurtiPuja => tradition != DeityTradition.sikh;

  bool get isSaintOrGuru => category == DeityCategory.saint || category == DeityCategory.guru;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        title.toLowerCase().contains(q) ||
        names.values.any((n) => n.toLowerCase().contains(q)) ||
        otherNames.any((n) => n.toLowerCase().contains(q));
  }

  @override
  List<Object?> get props => [
        id, name, nameHi, title, symbol, description, mantra, mantraHi, primaryColor, secondaryColor,
        otherNames, weekdays, offerings, imageUrl, order, names, tradition, category, regions,
      ];
}

/// Regions of Bharat (and communities) used to discover local deities.
class DeityRegion {
  const DeityRegion(this.id, this.name, this.nativeName);
  final String id;
  final String name;
  final String nativeName;

  String label(String languageCode) => languageCode == 'en' ? name : '$nativeName · $name';

  static const panIndia = 'pan_india';

  static const all = <DeityRegion>[
    DeityRegion('punjab', 'Punjab', 'ਪੰਜਾਬ'),
    DeityRegion('haryana', 'Haryana', 'हरियाणा'),
    DeityRegion('himalaya', 'Himachal, J&K, Uttarakhand', 'देवभूमि'),
    DeityRegion('up', 'Uttar Pradesh & Braj', 'उत्तर प्रदेश'),
    DeityRegion('bihar', 'Bihar & Jharkhand', 'बिहार'),
    DeityRegion('bengal', 'Bengal', 'বাংলা'),
    DeityRegion('assam', 'Assam & North-East', 'অসম'),
    DeityRegion('odisha', 'Odisha', 'ଓଡ଼ିଶା'),
    DeityRegion('rajasthan', 'Rajasthan', 'राजस्थान'),
    DeityRegion('gujarat', 'Gujarat', 'ગુજરાત'),
    DeityRegion('sindhi', 'Sindhi community', 'सिंधी'),
    DeityRegion('maharashtra', 'Maharashtra', 'महाराष्ट्र'),
    DeityRegion('karnataka', 'Karnataka', 'ಕರ್ನಾಟಕ'),
    DeityRegion('andhra', 'Andhra & Telangana', 'తెలుగు నేల'),
    DeityRegion('tamil_nadu', 'Tamil Nadu', 'தமிழ்நாடு'),
    DeityRegion('kerala', 'Kerala', 'കേരളം'),
  ];
}
