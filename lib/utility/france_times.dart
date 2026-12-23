import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// Prayer times as the Grande Mosquée de Paris publishes them in its 2026
// timetable "Paris et ses banlieues". It is adhan's Moonsighting Committee
// preset (seasonal Fajr, Dhuhr +5, Maghrib +3) with Isha 90 minutes after
// sunset. Checked in test/france_timetable_test.dart.
//
// The mosque only publishes Paris, so only Paris and its suburbs use it; the
// rest of France keeps the calculation method. French mosques are split: many
// follow Musulmans de France instead.

bool isParisArea(String countryCode, double latitude, double longitude) {
  if (countryCode != 'FR') return false;
  final north = (latitude - 48.8566) * 111.2;
  final east = (longitude - 2.3522) * 111.2 * cos(48.8566 * pi / 180);
  return sqrt(north * north + east * east) <= 30;
}

DayTimes franceTimes(Coordinates at, DateTime day,
    {Madhab madhab = Madhab.shafi, PrayerAdjustments? adjustments}) {
  final params = CalculationMethod.moon_sighting_committee.getParameters()
    ..ishaInterval = 90
    ..madhab = madhab;
  final base =
      PrayerTimes(at, DateComponents(day.year, day.month, day.day), params);

  final user = adjustments ?? PrayerAdjustments();
  DateTime plus(DateTime t, int m) => t.add(Duration(minutes: m));
  return DayTimes(
    fajr: plus(base.fajr, user.fajr),
    sunrise: base.sunrise,
    dhuhr: plus(base.dhuhr, user.dhuhr),
    asr: plus(base.asr, user.asr),
    // A minute later than the preset, so Maghrib errs late rather than early.
    maghrib: plus(base.maghrib, 1 + user.maghrib),
    isha: plus(base.isha, user.isha),
  );
}
