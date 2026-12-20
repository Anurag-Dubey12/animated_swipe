import 'package:equatable/equatable.dart';

enum Paksha { shukla, krishna }

class TimeWindow extends Equatable {
  const TimeWindow(this.start, this.end);
  final DateTime start;
  final DateTime end;
  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);
  @override
  List<Object?> get props => [start, end];
}

class Panchang extends Equatable {
  const Panchang({
    required this.date,
    required this.vaar,
    required this.tithiIndex,
    required this.tithiName,
    required this.paksha,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.lunarMonth,
    required this.moonIllumination,
    required this.sunrise,
    required this.sunset,
    required this.rahuKaal,
    required this.brahmaMuhurta,
    required this.abhijitMuhurta,
    required this.locationName,
  });

  final DateTime date;
  final String vaar;
  /// 0..29 (0 = Shukla Pratipada, 14 = Purnima, 29 = Amavasya).
  final int tithiIndex;
  final String tithiName;
  final Paksha paksha;
  final String nakshatra;
  final String yoga;
  final String karana;
  /// Amanta lunar month name (approximate; adhika masa is not detected).
  final String lunarMonth;
  /// 0 (new moon) .. 1 (full moon).
  final double moonIllumination;
  final DateTime sunrise;
  final DateTime sunset;
  final TimeWindow rahuKaal;
  final TimeWindow brahmaMuhurta;
  final TimeWindow abhijitMuhurta;
  final String locationName;

  String get pakshaLabel => paksha == Paksha.shukla ? 'Shukla Paksha' : 'Krishna Paksha';
  bool get isEkadashi => tithiIndex == 10 || tithiIndex == 25;
  bool get isPurnima => tithiIndex == 14;
  bool get isAmavasya => tithiIndex == 29;

  @override
  List<Object?> get props => [date, tithiIndex, nakshatra, yoga, karana, sunrise, sunset, locationName];
}

enum VratType {
  ekadashi('Ekadashi', 'एकादशी'),
  purnima('Purnima', 'पूर्णिमा'),
  amavasya('Amavasya', 'अमावस्या'),
  pradosh('Pradosh Vrat', 'प्रदोष व्रत'),
  sankashtiChaturthi('Sankashti Chaturthi', 'संकष्टी चतुर्थी'),
  vinayakaChaturthi('Vinayaka Chaturthi', 'विनायक चतुर्थी');

  const VratType(this.label, this.labelHi);
  final String label;
  final String labelHi;
}

class VratDay extends Equatable {
  const VratDay({required this.date, required this.type, required this.paksha, required this.lunarMonth});
  final DateTime date;
  final VratType type;
  final Paksha paksha;
  final String lunarMonth;
  @override
  List<Object?> get props => [date, type];
}

class PanchangLocation extends Equatable {
  const PanchangLocation(this.name, this.latitude, this.longitude);
  final String name;
  final double latitude;
  final double longitude;

  static const presets = [
    PanchangLocation('New Delhi', 28.6139, 77.2090),
    PanchangLocation('Varanasi', 25.3176, 82.9739),
    PanchangLocation('Ujjain', 23.1765, 75.7885),
    PanchangLocation('Mumbai', 19.0760, 72.8777),
    PanchangLocation('Kolkata', 22.5726, 88.3639),
    PanchangLocation('Chennai', 13.0827, 80.2707),
    PanchangLocation('Bengaluru', 12.9716, 77.5946),
    PanchangLocation('Hyderabad', 17.3850, 78.4867),
    PanchangLocation('Ahmedabad', 23.0225, 72.5714),
    PanchangLocation('Jaipur', 26.9124, 75.7873),
    PanchangLocation('Pune', 18.5204, 73.8567),
    PanchangLocation('Patna', 25.5941, 85.1376),
    PanchangLocation('Kathmandu', 27.7172, 85.3240),
    PanchangLocation('Dubai', 25.2048, 55.2708),
    PanchangLocation('Singapore', 1.3521, 103.8198),
    PanchangLocation('London', 51.5072, -0.1276),
    PanchangLocation('New York', 40.7128, -74.0060),
    PanchangLocation('Toronto', 43.6532, -79.3832),
    PanchangLocation('San Francisco', 37.7749, -122.4194),
    PanchangLocation('Sydney', -33.8688, 151.2093),
  ];

  static PanchangLocation byName(String? name) =>
      presets.firstWhere((l) => l.name == name, orElse: () => presets.first);

  @override
  List<Object?> get props => [name, latitude, longitude];
}
