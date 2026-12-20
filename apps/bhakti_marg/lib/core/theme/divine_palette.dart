import 'package:flutter/painting.dart';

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

  static const all = <String, DivinePalette>{
    'default': saffron,
    'ganesha': DivinePalette(id: 'ganesha', name: 'Sindoori', primary: Color(0xFFE4572E), secondary: Color(0xFFF2A541), glow: Color(0xFFFFC98B)),
    'shiva': DivinePalette(id: 'shiva', name: 'Kailash', primary: Color(0xFF3D5A80), secondary: Color(0xFF98C1D9), glow: Color(0xFFBFD7EA)),
    'vishnu': DivinePalette(id: 'vishnu', name: 'Pitambar', primary: Color(0xFF1D4E89), secondary: Color(0xFFF4B942), glow: Color(0xFFFFE08A)),
    'krishna': DivinePalette(id: 'krishna', name: 'Mor Pankh', primary: Color(0xFF12708A), secondary: Color(0xFFF2C14E), glow: Color(0xFF7FD1C7)),
    'rama': DivinePalette(id: 'rama', name: 'Raghav', primary: Color(0xFF2F6F62), secondary: Color(0xFFF08A24), glow: Color(0xFFFFC27A)),
    'hanuman': DivinePalette(id: 'hanuman', name: 'Sindoor', primary: Color(0xFFD9480F), secondary: Color(0xFFFFB703), glow: Color(0xFFFFD166)),
    'durga': DivinePalette(id: 'durga', name: 'Shakti', primary: Color(0xFFB5172F), secondary: Color(0xFFF4A300), glow: Color(0xFFFFB4A2)),
    'lakshmi': DivinePalette(id: 'lakshmi', name: 'Kamal', primary: Color(0xFFC2185B), secondary: Color(0xFFE0B03A), glow: Color(0xFFFFC6D9)),
    'saraswati': DivinePalette(id: 'saraswati', name: 'Hamsa', primary: Color(0xFFB08A0F), secondary: Color(0xFF4A6FA5), glow: Color(0xFFFFF3C4)),
    'kali': DivinePalette(id: 'kali', name: 'Mahakali', primary: Color(0xFF8E1B2C), secondary: Color(0xFFE63946), glow: Color(0xFFFF8A8A)),
    'parvati': DivinePalette(id: 'parvati', name: 'Gauri', primary: Color(0xFFB23A6F), secondary: Color(0xFFE9B949), glow: Color(0xFFF7C5DC)),
    'surya': DivinePalette(id: 'surya', name: 'Aditya', primary: Color(0xFFE07A00), secondary: Color(0xFFF7B801), glow: Color(0xFFFFE066)),
    'shani': DivinePalette(id: 'shani', name: 'Neelam', primary: Color(0xFF2B2D42), secondary: Color(0xFF8D99AE), glow: Color(0xFFB8C0D6)),
    'kartikeya': DivinePalette(id: 'kartikeya', name: 'Skanda', primary: Color(0xFFC1440E), secondary: Color(0xFF2A9D8F), glow: Color(0xFFFFB38A)),
    'venkateswara': DivinePalette(id: 'venkateswara', name: 'Tirumala', primary: Color(0xFF7A1F1D), secondary: Color(0xFFD4AF37), glow: Color(0xFFF5D67B)),
    'jagannath': DivinePalette(id: 'jagannath', name: 'Neelachal', primary: Color(0xFFC0392B), secondary: Color(0xFFF1C40F), glow: Color(0xFFFFD87A)),
  };

  static DivinePalette of(String? id) => all[id] ?? saffron;
}
