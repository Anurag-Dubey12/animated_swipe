import 'package:bhakti_marg/features/panchang/data/datasources/astro_calculator.dart';
import 'package:bhakti_marg/features/panchang/domain/entities/panchang.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calc = AstroCalculator();
  const delhi = PanchangLocation('New Delhi', 28.61, 77.21);

  test('Chaitra Shukla Pratipada 2027 (Gudi Padwa / Ugadi) falls on 7 April', () {
    final p = calc.compute(DateTime(2027, 4, 7), delhi);
    expect(p.lunarMonth, 'Chaitra');
    expect(p.paksha, Paksha.shukla);
    expect(p.tithiIndex, 0);
  });

  test('Kartik Purnima 2027 (Guru Nanak Gurpurab) falls on 14 November', () {
    final p = calc.compute(DateTime(2027, 11, 14), delhi);
    expect(p.tithiName, 'Purnima');
    expect(p.lunarMonth, 'Kartika');
  });

  test('sunrise and sunset in Delhi are plausible all year', () {
    for (var m = 1; m <= 12; m++) {
      final p = calc.compute(DateTime(2027, m, 15), delhi);
      // Times come back in device time; the test machine may not be in IST.
      DateTime ist(DateTime t) => t.toUtc().add(const Duration(hours: 5, minutes: 30));
      expect(ist(p.sunrise).hour, inInclusiveRange(5, 7), reason: 'sunrise in month $m');
      expect(ist(p.sunset).hour, inInclusiveRange(17, 19), reason: 'sunset in month $m');
      expect(p.rahuKaal.start.isAfter(p.sunrise.subtract(const Duration(seconds: 1))), isTrue);
    }
  });

  test('about two Ekadashis a month are found', () {
    final vrats = calc.vratDays(DateTime(2027, 1, 1), DateTime(2027, 12, 31), delhi);
    final ekadashis = vrats.where((v) => v.type == VratType.ekadashi).length;
    expect(ekadashis, inInclusiveRange(23, 26));
  });
}
