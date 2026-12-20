import '../../domain/entities/deity.dart';

class DeityModel extends Deity {
  const DeityModel({
    required super.id,
    required super.name,
    required super.nameHi,
    required super.title,
    required super.symbol,
    required super.description,
    required super.mantra,
    required super.mantraHi,
    required super.primaryColor,
    required super.secondaryColor,
    super.otherNames,
    super.weekdays,
    super.offerings,
    super.imageUrl,
    super.order,
    super.names,
    super.tradition,
    super.category,
    super.regions,
  });

  factory DeityModel.fromJson(Map<String, dynamic> json) => DeityModel(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        nameHi: json['nameHi'] as String? ?? '',
        title: json['title'] as String? ?? '',
        symbol: json['symbol'] as String? ?? 'ॐ',
        description: json['description'] as String? ?? '',
        mantra: json['mantra'] as String? ?? '',
        mantraHi: json['mantraHi'] as String? ?? '',
        primaryColor: parseColor(json['primaryColor'], 0xFFE8740C),
        secondaryColor: parseColor(json['secondaryColor'], 0xFFC9A227),
        otherNames: List<String>.from(json['otherNames'] as List? ?? const []),
        weekdays: List<int>.from(json['weekdays'] as List? ?? const []),
        offerings: List<String>.from(json['offerings'] as List? ?? const []),
        imageUrl: json['imageUrl'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        names: Map<String, String>.from(json['names'] as Map? ?? const {}),
        tradition: DeityTradition.values.asNameMap()[json['tradition']] ?? DeityTradition.hindu,
        category: DeityCategory.values.asNameMap()[json['category']] ?? DeityCategory.deva,
        regions: List<String>.from(json['regions'] as List? ?? const []),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameHi': nameHi,
        'title': title,
        'symbol': symbol,
        'description': description,
        'mantra': mantra,
        'mantraHi': mantraHi,
        'primaryColor': '#${(primaryColor & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
        'secondaryColor': '#${(secondaryColor & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
        'otherNames': otherNames,
        'weekdays': weekdays,
        'offerings': offerings,
        'imageUrl': imageUrl,
        'order': order,
        'names': names,
        'tradition': tradition.name,
        'category': category.name,
        'regions': regions,
      };

  static int parseColor(Object? raw, int fallback) {
    if (raw is int) return raw;
    if (raw is String) {
      final hex = raw.replaceFirst('#', '');
      final v = int.tryParse(hex, radix: 16);
      if (v != null) return hex.length <= 6 ? 0xFF000000 | v : v;
    }
    return fallback;
  }
}
