import 'dart:math' as math;

import '../../domain/entities/panchang.dart';

/// Compact, dependency-free Vedic almanac maths.
///
/// Sun and Moon longitudes use truncated Meeus series (Moon ~0.1-0.3 deg), and
/// sunrise uses the NOAA algorithm. Results match published panchangs to within
/// minutes for most days, which is plenty for a devotional app, but they are
/// presented as approximate and users are pointed to their local panchang for
/// exact muhurat.
class AstroCalculator {
  const AstroCalculator();

  static const tithiNames = [
    'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami', 'Shashthi', 'Saptami', 'Ashtami',
    'Navami', 'Dashami', 'Ekadashi', 'Dwadashi', 'Trayodashi', 'Chaturdashi',
  ];
  static const nakshatras = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha',
    'Magha', 'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
    'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha', 'Purva Bhadrapada',
    'Uttara Bhadrapada', 'Revati',
  ];
  static const yogas = [
    'Vishkambha', 'Priti', 'Ayushman', 'Saubhagya', 'Shobhana', 'Atiganda', 'Sukarma', 'Dhriti', 'Shula',
    'Ganda', 'Vriddhi', 'Dhruva', 'Vyaghata', 'Harshana', 'Vajra', 'Siddhi', 'Vyatipata', 'Variyana',
    'Parigha', 'Shiva', 'Siddha', 'Sadhya', 'Shubha', 'Shukla', 'Brahma', 'Indra', 'Vaidhriti',
  ];
  static const _movableKaranas = ['Bava', 'Balava', 'Kaulava', 'Taitila', 'Garaja', 'Vanija', 'Vishti'];
  static const lunarMonths = [
    'Chaitra', 'Vaishakha', 'Jyeshtha', 'Ashadha', 'Shravana', 'Bhadrapada', 'Ashwin', 'Kartika',
    'Margashirsha', 'Pausha', 'Magha', 'Phalguna',
  ];
  static const vaars = ['Somvar', 'Mangalvar', 'Budhvar', 'Guruvar', 'Shukravar', 'Shanivar', 'Ravivar'];
  /// Rahu Kaal is the Nth eighth of daytime, by weekday (Mon..Sun).
  static const _rahuSegment = [2, 7, 5, 6, 4, 3, 8];

  static double _norm(double deg) => (deg % 360 + 360) % 360;
  static double _rad(double deg) => deg * math.pi / 180;
  static double _sin(double deg) => math.sin(_rad(deg));

  static double julianDay(DateTime t) => t.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5;

  static double sunLongitude(double jd) {
    final d = jd - 2451545.0;
    final g = 357.529 + 0.98560028 * d;
    final q = 280.459 + 0.98564736 * d;
    return _norm(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g));
  }

  static double moonLongitude(double jd) {
    final d = jd - 2451545.0;
    final l0 = 218.3164477 + 13.17639648 * d;
    final dd = 297.8501921 + 12.19074912 * d;
    final m = 357.5291092 + 0.98560028 * d;
    final mp = 134.9633964 + 13.06499295 * d;
    final f = 93.2720950 + 13.22935024 * d;
    final lon = l0 +
        6.289 * _sin(mp) +
        1.274 * _sin(2 * dd - mp) +
        0.658 * _sin(2 * dd) +
        0.214 * _sin(2 * mp) -
        0.186 * _sin(m) -
        0.114 * _sin(2 * f) +
        0.059 * _sin(2 * dd - 2 * mp) +
        0.057 * _sin(2 * dd - m - mp) +
        0.053 * _sin(2 * dd + mp) +
        0.046 * _sin(2 * dd - m) -
        0.041 * _sin(m - mp) -
        0.035 * _sin(dd) -
        0.030 * _sin(m + mp);
    return _norm(lon);
  }

  /// Lahiri ayanamsa (linear approximation, good to ~1' this century).
  static double ayanamsa(double jd) => 23.853 + (jd - 2451545.0) / 365.25 * 0.013969;

  static double elongation(double jd) => _norm(moonLongitude(jd) - sunLongitude(jd));

  int tithiIndexAt(DateTime t) => (elongation(julianDay(t)) / 12).floor() % 30;

  /// Sunrise / sunset (local DateTime) with the NOAA algorithm.
  ({DateTime sunrise, DateTime sunset}) sunTimes(DateTime date, double lat, double lng) {
    final jd = julianDay(DateTime.utc(date.year, date.month, date.day, 12));
    final n = jd - 2451545.0 + 0.0008;
    final jStar = n - lng / 360;
    final m = _norm(357.5291 + 0.98560028 * jStar);
    final c = 1.9148 * _sin(m) + 0.02 * _sin(2 * m) + 0.0003 * _sin(3 * m);
    final lambda = _norm(m + c + 180 + 102.9372);
    final jTransit = 2451545.0 + jStar + 0.0053 * _sin(m) - 0.0069 * _sin(2 * lambda);
    final decl = math.asin(_sin(lambda) * _sin(23.4397));
    final cosH = (math.sin(_rad(-0.833)) - math.sin(_rad(lat)) * math.sin(decl)) / (math.cos(_rad(lat)) * math.cos(decl));
    final h = math.acos(cosH.clamp(-1.0, 1.0)) * 180 / math.pi;
    DateTime fromJd(double j) =>
        DateTime.fromMillisecondsSinceEpoch(((j - 2440587.5) * 86400000).round(), isUtc: true).toLocal();
    return (sunrise: fromJd(jTransit - h / 360), sunset: fromJd(jTransit + h / 360));
  }

  String lunarMonthAt(DateTime t) {
    // Walk back to the previous new moon, then name the month by the sidereal
    // sign of the Sun at that new moon (amanta system).
    var jd = julianDay(t);
    jd -= elongation(jd) / 12.190749;
    for (var i = 0; i < 5; i++) {
      var e = elongation(jd);
      if (e > 180) e -= 360; // signed residual around the conjunction
      jd -= e / 12.190749;
    }
    final sunSid = _norm(sunLongitude(jd) - ayanamsa(jd));
    final rasi = (sunSid / 30).floor();
    return lunarMonths[(rasi + 1) % 12];
  }

  Panchang compute(DateTime date, PanchangLocation loc) {
    final day = DateTime(date.year, date.month, date.day);
    final sun = sunTimes(day, loc.latitude, loc.longitude);
    final jd = julianDay(sun.sunrise);
    final sunLon = sunLongitude(jd);
    final moonLon = moonLongitude(jd);
    final ay = ayanamsa(jd);
    final elong = _norm(moonLon - sunLon);
    final tithi = (elong / 12).floor() % 30;
    final paksha = tithi < 15 ? Paksha.shukla : Paksha.krishna;
    final tithiName = tithi == 14
        ? 'Purnima'
        : tithi == 29
            ? 'Amavasya'
            : tithiNames[tithi % 15];
    final moonSid = _norm(moonLon - ay);
    final sunSid = _norm(sunLon - ay);
    const span = 360 / 27;
    final nak = (moonSid / span).floor() % 27;
    final yoga = (_norm(sunSid + moonSid) / span).floor() % 27;
    final k = (elong / 6).floor() % 60;
    final karana = switch (k) {
      0 => 'Kimstughna',
      57 => 'Shakuni',
      58 => 'Chatushpada',
      59 => 'Naga',
      _ => _movableKaranas[(k - 1) % 7],
    };
    final dayLen = sun.sunset.difference(sun.sunrise);
    final eighth = dayLen ~/ 8;
    final seg = _rahuSegment[day.weekday - 1] - 1;
    final rahuStart = sun.sunrise.add(eighth * seg);
    final noon = sun.sunrise.add(dayLen ~/ 2);
    return Panchang(
      date: day,
      vaar: vaars[day.weekday - 1],
      tithiIndex: tithi,
      tithiName: tithiName,
      paksha: paksha,
      nakshatra: nakshatras[nak],
      yoga: yogas[yoga],
      karana: karana,
      lunarMonth: lunarMonthAt(sun.sunrise),
      moonIllumination: (1 - math.cos(_rad(elong))) / 2,
      sunrise: sun.sunrise,
      sunset: sun.sunset,
      rahuKaal: TimeWindow(rahuStart, rahuStart.add(eighth)),
      brahmaMuhurta: TimeWindow(sun.sunrise.subtract(const Duration(minutes: 96)), sun.sunrise.subtract(const Duration(minutes: 48))),
      abhijitMuhurta: TimeWindow(noon.subtract(const Duration(minutes: 24)), noon.add(const Duration(minutes: 24))),
      locationName: loc.name,
    );
  }

  /// Vrat days between [from] and [to] (inclusive), using the tithi
  /// prevailing at sunrise, with kshaya (skipped) tithis assigned to the day
  /// on which they occur.
  List<VratDay> vratDays(DateTime from, DateTime to, PanchangLocation loc) {
    const targets = {
      10: VratType.ekadashi,
      25: VratType.ekadashi,
      14: VratType.purnima,
      29: VratType.amavasya,
      12: VratType.pradosh,
      27: VratType.pradosh,
      18: VratType.sankashtiChaturthi,
      3: VratType.vinayakaChaturthi,
    };
    final result = <VratDay>[];
    var day = DateTime(from.year, from.month, from.day);
    final prevSunrise = sunTimes(day.subtract(const Duration(days: 1)), loc.latitude, loc.longitude).sunrise;
    var prev = tithiIndexAt(prevSunrise);
    while (!day.isAfter(to)) {
      final sunrise = sunTimes(day, loc.latitude, loc.longitude).sunrise;
      final idx = tithiIndexAt(sunrise);
      for (final entry in targets.entries) {
        final t = entry.key;
        final hit = idx == t && prev != t;
        final skipped = prev == (t + 29) % 30 && idx == (t + 1) % 30;
        if (hit || skipped) {
          result.add(VratDay(
            date: day,
            type: entry.value,
            paksha: t < 15 ? Paksha.shukla : Paksha.krishna,
            lunarMonth: lunarMonthAt(sunrise),
          ));
        }
      }
      prev = idx;
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return result;
  }
}
