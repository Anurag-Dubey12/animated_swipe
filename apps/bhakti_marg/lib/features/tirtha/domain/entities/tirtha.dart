import 'package:equatable/equatable.dart';

/// A sacred place of pilgrimage.
class Tirtha extends Equatable {
  const Tirtha({
    required this.id,
    required this.name,
    required this.nameNative,
    required this.place,
    required this.state,
    required this.description,
    required this.bestTime,
    required this.lat,
    required this.lng,
    this.categories = const [],
    this.deityIds = const [],
    this.tradition = 'hindu',
  });

  final String id;
  final String name;
  final String nameNative;
  final String place;
  final String state;
  final String description;
  final String bestTime;
  final double lat;
  final double lng;
  final List<String> categories;
  final List<String> deityIds;
  final String tradition;

  @override
  List<Object?> get props => [id];
}

/// Named circuits a devotee may wish to complete.
class TirthaCircuit {
  const TirthaCircuit(this.id, this.name, this.nameHi, this.emoji, this.total);
  final String id;
  final String name;
  final String nameHi;
  final String emoji;
  /// Total places in the traditional circuit (the app may list a subset).
  final int total;

  static const all = <TirthaCircuit>[
    TirthaCircuit('jyotirlinga', '12 Jyotirlingas', 'द्वादश ज्योतिर्लिंग', '🔱', 12),
    TirthaCircuit('char_dham', 'Char Dham', 'चार धाम', '🛕', 4),
    TirthaCircuit('chota_char_dham', 'Chota Char Dham', 'छोटा चार धाम', '🏔️', 4),
    TirthaCircuit('shakti_peeth', 'Shakti Peeths', 'शक्तिपीठ', '🔴', 51),
    TirthaCircuit('divya_desam', 'Divya Desams', 'दिव्य देशम', '🪷', 108),
    TirthaCircuit('ashtavinayak', 'Ashtavinayak', 'अष्टविनायक', '🐘', 8),
    TirthaCircuit('takht', 'Panj Takht', 'ਪੰਜ ਤਖ਼ਤ', '☬', 5),
    TirthaCircuit('jain_tirtha', 'Jain Tirthas', 'जैन तीर्थ', '🙏', 0),
    TirthaCircuit('buddhist', 'Buddhist circuit', 'बौद्ध तीर्थ', '☸', 0),
  ];
}

class TirthaMarks extends Equatable {
  const TirthaMarks({this.visited = const {}, this.wishlist = const {}});
  final Set<String> visited;
  final Set<String> wishlist;
  @override
  List<Object?> get props => [visited, wishlist];
}
