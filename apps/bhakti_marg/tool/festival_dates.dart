// Prints a daily panchang table used to derive festival dates (see gen_festivals.py).
// Run: dart run tool/festival_dates.dart
// ignore_for_file: avoid_print
import 'package:bhakti_marg/features/panchang/data/datasources/astro_calculator.dart';
import 'package:bhakti_marg/features/panchang/domain/entities/panchang.dart';

void main() {
  const c = AstroCalculator();
  const loc = PanchangLocation('Delhi', 28.61, 77.21);
  var d = DateTime(2026, 12, 20);
  int? prevSign;
  while (d.isBefore(DateTime(2028, 1, 31))) {
    final p = c.compute(d, loc);
    final jd = AstroCalculator.julianDay(p.sunrise);
    final sign = (((AstroCalculator.sunLongitude(jd) - AstroCalculator.ayanamsa(jd)) % 360 + 360) % 360 ~/ 30);
    final mark = prevSign != null && sign != prevSign ? ' <<SANKRANTI sign=$sign' : '';
    prevSign = sign;
    print('${d.toIso8601String().substring(0, 10)} ${p.vaar.padRight(9)} ${p.lunarMonth.padRight(12)} ${p.paksha.name[0]} ${p.tithiIndex.toString().padLeft(2)} ${p.tithiName.padRight(11)} ${p.nakshatra}$mark');
    d = d.add(const Duration(days: 1));
  }
}
