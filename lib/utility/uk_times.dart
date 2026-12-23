import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// The London Unified Prayer Timetable (londonsalahtimes.com), followed by the
// East London Mosque among others. It is one timetable for everywhere inside
// the M25. The publisher documents the sun times (calculated at Charing Cross,
// with fixed safety margins); Fajr and Isha come from Hizbul Ulama's UK
// observations, whose seasonal curve was fitted to the 2027 timetable. Checked
// in test/uk_timetable_test.dart.

const _charingCrossLatitude = 51.5073;
const _charingCrossLongitude = -0.12755;

/// Whether a place is inside the area the timetable is published for.
bool isLondonUnifiedArea(
    String countryCode, double latitude, double longitude) {
  if (countryCode != 'GB') return false;
  final north = (latitude - _charingCrossLatitude) * 111.2;
  final east = (longitude - _charingCrossLongitude) *
      111.2 *
      cos(_charingCrossLatitude * pi / 180);
  return north * north + east * east <= 32 * 32;
}

/// Minutes from Fajr to sunrise, as (month, day, minutes) turning points.
const _fajrBeforeSunrise = [
  (1, 1, 97),
  (3, 14, 98),
  (3, 20, 95),
  (4, 17, 91),
  (6, 15, 122),
  (8, 19, 95),
  (9, 30, 88),
  (11, 5, 99),
  (12, 4, 103),
];

/// Minutes from Maghrib to Isha.
const _ishaAfterMaghrib = [
  (1, 1, 97),
  (1, 24, 98),
  (3, 10, 82),
  (5, 11, 70),
  (6, 13, 81),
  (7, 26, 63),
  (9, 27, 76),
  (11, 18, 95),
];

/// Straight lines between the turning points; next 1 January repeats the first.
int _onDate(List<(int, int, int)> points, DateTime date) {
  var from = DateTime.utc(date.year, points.first.$1, points.first.$2);
  var fromValue = points.first.$3;
  for (final (month, day, value) in [
    ...points.skip(1),
    (13, 1, points.first.$3)
  ]) {
    final to = DateTime.utc(date.year, month, day);
    if (date.isBefore(to)) {
      final share = date.difference(from).inDays / to.difference(from).inDays;
      return (fromValue + (value - fromValue) * share).round();
    }
    from = to;
    fromValue = value;
  }
  return fromValue;
}

DayTimes londonUnifiedTimes(DateTime day,
    {Madhab madhab = Madhab.shafi, PrayerAdjustments? adjustments}) {
  final date = DateTime.utc(day.year, day.month, day.day);
  // Only the sun times are taken from this; the angles are unused.
  final base = PrayerTimes(
    Coordinates(_charingCrossLatitude, _charingCrossLongitude),
    DateComponents(date.year, date.month, date.day),
    CalculationParameters(fajrAngle: 18, ishaAngle: 17)..madhab = madhab,
  );
  Duration minutes(int m) => Duration(minutes: m);

  final user = adjustments ?? PrayerAdjustments();
  final sunrise = base.sunrise.subtract(minutes(3));
  final maghrib = base.maghrib.add(minutes(3));
  return DayTimes(
    fajr: sunrise
        .subtract(minutes(_onDate(_fajrBeforeSunrise, date)))
        .add(minutes(user.fajr)),
    sunrise: sunrise,
    dhuhr: base.dhuhr.add(minutes(5 + user.dhuhr)),
    asr: base.asr.add(minutes(2 + user.asr)),
    // A minute past the publisher's margin, so rounding never makes it early.
    maghrib: maghrib.add(minutes(1 + user.maghrib)),
    isha: maghrib.add(minutes(_onDate(_ishaAfterMaghrib, date) + user.isha)),
  );
}

// Birmingham Central Mosque's own timetable (centralmosque.org.uk/timetable):
// plain sunrise and sunset, Zuhr 5 minutes after noon, Hanafi Asr, and its own
// seasonal curve for Fajr and Isha, the same by date in 2026 and 2027.

const _birminghamLatitude = 52.4862;
const _birminghamLongitude = -1.8904;

/// Whether a place is in the city of Birmingham.
bool isBirminghamArea(String countryCode, double latitude, double longitude) {
  if (countryCode != 'GB') return false;
  final north = (latitude - _birminghamLatitude) * 111.2;
  final east = (longitude - _birminghamLongitude) *
      111.2 *
      cos(_birminghamLatitude * pi / 180);
  return north * north + east * east <= 15 * 15;
}

const _birminghamFajrBeforeSunrise = [
  (1, 1, 92),
  (1, 2, 94),
  (1, 16, 87),
  (1, 30, 87),
  (2, 28, 79),
  (4, 14, 100),
  (5, 9, 105),
  (6, 8, 136),
  (6, 11, 134),
  (7, 9, 138),
  (7, 30, 124),
  (8, 1, 119),
  (8, 22, 103),
  (10, 1, 87),
  (11, 11, 87),
  (11, 26, 91),
  (12, 6, 86),
];

const _birminghamIshaAfterMaghrib = [
  (1, 1, 100),
  (1, 2, 101),
  (1, 30, 101),
  (2, 1, 97),
  (3, 13, 84),
  (4, 18, 76),
  (4, 22, 69),
  (4, 30, 61),
  (7, 31, 59),
  (8, 7, 68),
  (10, 1, 80),
  (11, 20, 98),
];

DayTimes birminghamCentralTimes(DateTime day,
    {Madhab madhab = Madhab.hanafi, PrayerAdjustments? adjustments}) {
  final date = DateTime.utc(day.year, day.month, day.day);
  final base = PrayerTimes(
    Coordinates(_birminghamLatitude, _birminghamLongitude),
    DateComponents(date.year, date.month, date.day),
    CalculationParameters(fajrAngle: 18, ishaAngle: 17)..madhab = madhab,
  );
  Duration minutes(int m) => Duration(minutes: m);

  final user = adjustments ?? PrayerAdjustments();
  return DayTimes(
    fajr: base.sunrise
        .subtract(minutes(_onDate(_birminghamFajrBeforeSunrise, date)))
        .add(minutes(user.fajr)),
    sunrise: base.sunrise,
    dhuhr: base.dhuhr.add(minutes(5 + user.dhuhr)),
    asr: base.asr.add(minutes(user.asr)),
    maghrib: base.maghrib.add(minutes(1 + user.maghrib)),
    isha: base.maghrib
        .add(minutes(_onDate(_birminghamIshaAfterMaghrib, date) + user.isha)),
  );
}
