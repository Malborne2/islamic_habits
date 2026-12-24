import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// Prayer times as Islamsk Råd Norge (Islamic Council Norway) publishes them on
// bonnetid.no. IRN doesn't document its method: these rules were worked out
// from its timetables and are checked against them in
// test/timetable_fit_test.dart.
//
// The rules are the same everywhere; the clock times Fajr is held at around
// summer and the pace of the summer Isha differ from city to city.

class IrnCity {
  final String name;
  final double latitude, longitude;

  /// Minutes after midnight, before and after the summer solstice.
  final int springFajr, autumnFajr;

  /// How many minutes a day Isha moves once it has reached 22:00, and the
  /// minutes to add where the ramp starts (spring) and ends (autumn).
  final double springRate, autumnRate;
  final int springOffset, autumnOffset;

  /// Degrees from where the person is to where IRN's timetable fits the sun,
  /// found by fitting sunrise and sunset over a year.
  final double latitudeShift, longitudeShift;
  const IrnCity(this.name, this.latitude, this.longitude, this.springFajr,
      this.autumnFajr,
      {required this.springRate,
      required this.autumnRate,
      this.springOffset = 0,
      this.autumnOffset = 0,
      this.latitudeShift = 0,
      this.longitudeShift = 0});
}

/// The cities checked against IRN's 2027 timetables.
const irnCities = [
  IrnCity('Oslo', 59.9139, 10.7522, 3 * 60 + 33, 3 * 60 + 16,
      springRate: 1.04, autumnRate: 1.09, springOffset: 3, autumnOffset: 0),
  IrnCity('Bergen', 60.3913, 5.3221, 4 * 60, 3 * 60 + 42,
      springRate: 1.27, autumnRate: 1.33, springOffset: 7, autumnOffset: 0),
  IrnCity('Trondheim', 63.4305, 10.3951, 4 * 60 + 11, 3 * 60 + 40,
      springRate: 1.57,
      autumnRate: 1.59,
      springOffset: 7,
      autumnOffset: 2,
      latitudeShift: -0.08,
      longitudeShift: 0.2),
  IrnCity('Stavanger', 58.97, 5.7331, 3 * 60 + 48, 3 * 60 + 33,
      springRate: 1.13, autumnRate: 1.17, springOffset: 4, autumnOffset: 1),
  IrnCity('Kristiansand', 58.1467, 7.9956, 3 * 60 + 27, 3 * 60 + 19,
      springRate: 0.97, autumnRate: 0.99, springOffset: 0, autumnOffset: 0),
];

// IRN picks Oslo's held times anew each year; 2026 is the only other one known.
const _oslo2026 = (3 * 60 + 37, 3 * 60 + 17);

/// The checked city close enough to share its timetable, if any.
IrnCity? irnCityFor(String countryCode, double latitude, double longitude) {
  if (countryCode != 'NO') return null;
  for (final city in irnCities) {
    final north = (latitude - city.latitude) * 111.2;
    final east =
        (longitude - city.longitude) * 111.2 * cos(city.latitude * pi / 180);
    if (north * north + east * east <= 30 * 30) return city;
  }
  return null;
}

DateTime _lastSunday(int year, int month) {
  final end = DateTime.utc(year, month + 1, 0);
  return end.subtract(Duration(days: end.weekday % 7));
}

/// Norway's summer time, for a calendar date given in UTC.
bool _isSummerTime(DateTime date) =>
    !date.isBefore(_lastSunday(date.year, 3)) &&
    date.isBefore(_lastSunday(date.year, 10));

/// The instant of a Norwegian wall-clock time, whatever zone the phone is in.
DateTime _norwayTime(DateTime date, int minutes) => date
    .add(Duration(minutes: minutes - (_isSummerTime(date) ? 120 : 60)))
    .toLocal();

PrayerTimes _astronomical(Coordinates at, DateTime date) => PrayerTimes(
      at,
      DateComponents(date.year, date.month, date.day),
      CalculationParameters(fajrAngle: 16, ishaAngle: 15)
        // IRN: the earlier Asr in summer time, the Hanafi one otherwise.
        ..madhab = _isSummerTime(date) ? Madhab.shafi : Madhab.hanafi,
    );

/// Minutes from the start of [date] in Norway to the 15° Isha.
int _angleIshaMinutes(Coordinates at, DateTime date) =>
    _astronomical(at, date).isha.difference(_norwayTime(date, 0)).inMinutes;

const _rampStart = 22 * 60;

final _rampDates = <(double, double, int), (DateTime, DateTime)>{};

/// The last spring day before the 15° Isha reaches 22:00, and the last day in
/// autumn that it still does. Cached: finding them takes dozens of days.
(DateTime, DateTime) _ramp(Coordinates at, int year) =>
    _rampDates.putIfAbsent((at.latitude, at.longitude, year), () {
      var spring = DateTime.utc(year, 3, 15);
      while (_angleIshaMinutes(at, spring) < _rampStart) {
        spring = spring.add(const Duration(days: 1));
      }
      var autumn = DateTime.utc(year, 10, 15);
      while (_angleIshaMinutes(at, autumn) < _rampStart) {
        autumn = autumn.subtract(const Duration(days: 1));
      }
      return (spring, autumn);
    });

DayTimes irnTimes(IrnCity city, Coordinates at, DateTime day,
    {PrayerAdjustments? adjustments}) {
  final date = DateTime.utc(day.year, day.month, day.day);
  at = Coordinates(
      at.latitude + city.latitudeShift, at.longitude + city.longitudeShift);
  final base = _astronomical(at, date);
  Duration minutes(int m) => Duration(minutes: m);

  final dhuhrMargin = !date.isBefore(DateTime.utc(date.year, 3, 21)) &&
          date.isBefore(DateTime.utc(date.year, 9, 21))
      ? 10
      : 5;
  final maghrib = base.maghrib.add(minutes(5));

  // Fajr stops following 16° in summer: it is held at 03:33, then kept an hour
  // before sunrise, then held at 03:16 until 16° catches up again.
  final beforeSolstice = date.isBefore(DateTime.utc(date.year, 6, 22));
  final held = city.name == 'Oslo' && date.year == 2026
      ? _oslo2026
      : (city.springFajr, city.autumnFajr);
  final floor = _norwayTime(date, beforeSolstice ? held.$1 : held.$2);
  var fajr = base.fajr;
  // Only around summer: before the clocks go forward, 16° is naturally this
  // early far north.
  if (_isSummerTime(date) && date.month <= 9 && fajr.isBefore(floor)) {
    final hourBeforeSunrise = base.sunrise.subtract(minutes(60));
    fajr = hourBeforeSunrise.isBefore(floor) ? hourBeforeSunrise : floor;
  }

  // Once Isha reaches 22:00 it only moves about a minute a day, in both
  // directions, and is never less than 40 minutes after Maghrib.
  var isha = base.isha;
  final (spring, autumn) = _ramp(at, date.year);
  // Where 22:00 is first reached by the clocks going forward, the slow ramp is
  // already running under winter time, an hour earlier by the clock.
  final from = spring == _lastSunday(date.year, 3)
      ? DateTime.utc(date.year, 3, 1)
      : spring;
  if (!date.isBefore(from) && !date.isAfter(autumn)) {
    final rising = _rampStart +
        city.springOffset +
        (date.difference(spring).inDays * city.springRate).round();
    final falling = _rampStart +
        city.autumnOffset +
        (autumn.difference(date).inDays * city.autumnRate).round();
    // Both are counted on the summer clock.
    final ramp = _norwayTime(
        date, min(rising, falling) - (_isSummerTime(date) ? 0 : 60));
    if (ramp.isBefore(isha)) isha = ramp;
    final earliest = maghrib.add(minutes(40));
    if (isha.isBefore(earliest)) isha = earliest;
  }

  final user = adjustments ?? PrayerAdjustments();
  return DayTimes(
    fajr: fajr.add(minutes(user.fajr)),
    sunrise: base.sunrise,
    dhuhr: base.dhuhr.add(minutes(dhuhrMargin + user.dhuhr)),
    asr: base.asr.add(minutes(user.asr)),
    maghrib: maghrib.add(minutes(user.maghrib)),
    isha: isha.add(minutes(user.isha)),
  );
}
