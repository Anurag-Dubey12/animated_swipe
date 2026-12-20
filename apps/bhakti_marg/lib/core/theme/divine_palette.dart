import 'package:flutter/painting.dart';

import 'deity_palettes.g.dart';

/// A deity-inspired colour story. The whole app re-themes from the user's
/// chosen Ishta Devta (e.g. peacock blue for Krishna, sindoor for Hanuman).
class DivinePalette {
  const DivinePalette({
    required this.id,
    required this.name,
    required this.primary,
    required this.secondary,
    required this.glow,
  });

  final String id;
  final String name;
  final Color primary;
  final Color secondary;
  final Color glow;

  static const saffron = DivinePalette(
    id: 'default',
    name: 'Saffron',
    primary: Color(0xFFE8740C),
    secondary: Color(0xFFC9A227),
    glow: Color(0xFFFFC46B),
  );

  /// Bhakti Plus exclusive: temple gold on deep maroon.
  static const swarna = DivinePalette(
    id: 'swarna',
    name: 'Swarna (Bhakti Plus)',
    primary: Color(0xFFB8860B),
    secondary: Color(0xFF7B1E1E),
    glow: Color(0xFFFFE08A),
  );

  static const premiumIds = {'swarna'};

  /// Saffron first, then one palette per deity (generated from deities.json).
  static const all = <String, DivinePalette>{'default': saffron, 'swarna': swarna, ...deityPalettes};

  static DivinePalette of(String? id) => all[id] ?? saffron;
}
