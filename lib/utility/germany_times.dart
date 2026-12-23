import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// Prayer times as Diyanet (the timetable DITIB mosques follow) publishes them
// for German cities. Diyanet's summer rule for Fajr and Isha isn't fully
// documented: the night-share rule below was fitted to its 2027 timetables for
// 40 cities and is checked in test/germany_timetable_test.dart.
//
// Outside summer: Fajr 18 degrees, Isha 16 degrees, and the margins of adhan's
// Turkey preset. In summer Fajr is held to a share of the night before sunrise
// and Isha to a share of the night after Maghrib. The share is smallest around
// the solstice, grows by a fixed step a day further out, and differs from city
// to city.

bool isGermanyTimesArea(String countryCode) => countryCode == 'DE';

/// Night share at the solstice, as fitted per city.
const _cities = <({double lat, double lon, double fajr, double isha})>[
  (lat: 54.7937, lon: 9.447, fajr: 0.2015, isha: 0.179), // flensburg
  (lat: 54.3233, lon: 10.1394, fajr: 0.199, isha: 0.177), // kiel
  (lat: 54.0924, lon: 12.0991, fajr: 0.197, isha: 0.176), // rostock
  (lat: 53.8655, lon: 10.6866, fajr: 0.196, isha: 0.1745), // lubeck
  (lat: 53.5511, lon: 9.9937, fajr: 0.198, isha: 0.1765), // hamburg
  (lat: 53.3594, lon: 7.206, fajr: 0.196, isha: 0.1745), // emden
  (lat: 53.0793, lon: 8.8017, fajr: 0.1975, isha: 0.176), // bremen
  (lat: 52.52, lon: 13.405, fajr: 0.1895, isha: 0.1695), // berlin
  (lat: 52.3759, lon: 9.732, fajr: 0.198, isha: 0.176), // hannover
  (lat: 52.2799, lon: 8.0472, fajr: 0.192, isha: 0.171), // osnabruck
  (lat: 52.2689, lon: 10.5268, fajr: 0.192, isha: 0.171), // braunschweig
  (lat: 52.1205, lon: 11.6276, fajr: 0.1995, isha: 0.1775), // magdeburg
  (lat: 52.0302, lon: 8.5325, fajr: 0.194, isha: 0.1735), // bielefeld
  (lat: 51.9607, lon: 7.6261, fajr: 0.1975, isha: 0.176), // munster
  (lat: 51.7189, lon: 8.7575, fajr: 0.1985, isha: 0.177), // paderborn
  (lat: 51.5413, lon: 9.9158, fajr: 0.1985, isha: 0.1765), // gottingen
  (lat: 51.3127, lon: 9.4797, fajr: 0.199, isha: 0.177), // kassel
  (lat: 51.0504, lon: 13.7373, fajr: 0.194, isha: 0.172), // dresden
  (lat: 50.9848, lon: 11.0299, fajr: 0.197, isha: 0.1755), // erfurt
  (lat: 50.9375, lon: 6.9603, fajr: 0.1895, isha: 0.1675), // koln
  (lat: 50.8748, lon: 8.0243, fajr: 0.1945, isha: 0.173), // siegen
  (lat: 50.7753, lon: 6.0839, fajr: 0.188, isha: 0.167), // aachen
  (lat: 50.5841, lon: 8.6784, fajr: 0.1905, isha: 0.168), // giessen
  (lat: 50.5558, lon: 9.6808, fajr: 0.193, isha: 0.171), // fulda
  (lat: 50.1109, lon: 8.6821, fajr: 0.188, isha: 0.167), // frankfurt
  (lat: 49.7913, lon: 9.9534, fajr: 0.193, isha: 0.171), // wurzburg
  (lat: 49.4875, lon: 8.466, fajr: 0.1875, isha: 0.167), // mannheim
  (lat: 49.4521, lon: 11.0767, fajr: 0.191, isha: 0.17), // nurnberg
  (lat: 49.2402, lon: 6.9969, fajr: 0.192, isha: 0.17), // saarbrucken
  (lat: 49.1427, lon: 9.2109, fajr: 0.19, isha: 0.1685), // heilbronn
  (lat: 49.0134, lon: 12.1016, fajr: 0.191, isha: 0.17), // regensburg
  (lat: 49.0069, lon: 8.4037, fajr: 0.186, isha: 0.165), // karlsruhe
  (lat: 48.7758, lon: 9.1829, fajr: 0.1845, isha: 0.1635), // stuttgart
  (lat: 48.5667, lon: 13.4319, fajr: 0.1805, isha: 0.1595), // passau
  (lat: 48.4011, lon: 9.9876, fajr: 0.193, isha: 0.168), // ulm
  (lat: 48.3705, lon: 10.8978, fajr: 0.193, isha: 0.169), // augsburg
  (lat: 48.1374, lon: 11.5755, fajr: 0.2, isha: 0.1745), // munchen
  (lat: 47.999, lon: 7.842, fajr: 0.203, isha: 0.178), // freiburg
  (lat: 47.7267, lon: 10.3139, fajr: 0.2075, isha: 0.1825), // kempten
  (lat: 47.6779, lon: 9.1732, fajr: 0.208, isha: 0.1835), // konstanz
];

const _latitudes = [47.7, 48.2, 48.6, 49.2, 50.0, 51.0, 52.5, 54.8];

/// How the night share grows away from the solstice, by latitude: [centre] is
/// the middle of the flat period in days after 21 June, [start] half its
/// length and [slope] the growth a day outside it.
class _Summer {
  final List<double> centre, start, slope;

  const _Summer({
    required this.centre,
    required this.start,
    required this.slope,
  });
}

const _fajrSummer = _Summer(
  centre: [-24, -17, -7, -4, 1, 2, 5, 6],
  start: [-3, 9, 19, 26, 28, 31, 35, 41],
  slope: [0.00028, 0.0004, 0.0007, 0.00067, 0.0007, 0.00064, 0.0007, 0.0007],
);

const _ishaSummer = _Summer(
  centre: [26, 19, 11, 6, 3, 1, -1, -2],
  start: [3, 3, 16, 25, 28, 31, 36, 43],
  slope: [
    0.00032,
    0.00044,
    0.00068,
    0.00071,
    0.0008,
    0.00071,
    0.00077,
    0.00083
  ],
);

double _atLatitude(List<double> values, double latitude) {
  if (latitude <= _latitudes.first) return values.first;
  for (var i = 1; i < _latitudes.length; i++) {
    if (latitude <= _latitudes[i]) {
      final part =
          (latitude - _latitudes[i - 1]) / (_latitudes[i] - _latitudes[i - 1]);
      return values[i - 1] + part * (values[i] - values[i - 1]);
    }
  }
  return values.last;
}

/// The solstice night shares of a place: the city's own within 15 km,
/// otherwise an average weighted towards the nearest cities.
({double fajr, double isha}) _sharesAt(double latitude, double longitude) {
  var fajr = 0.0, isha = 0.0, total = 0.0;
  final lonScale = cos(latitude * pi / 180);
  for (final city in _cities) {
    final north = (city.lat - latitude) * 111.2;
    final east = (city.lon - longitude) * 111.2 * lonScale;
    final km = sqrt(north * north + east * east);
    if (km <= 15) return (fajr: city.fajr, isha: city.isha);
    final weight = 1 / ((km + 10) * (km + 10));
    fajr += weight * city.fajr;
    isha += weight * city.isha;
    total += weight;
  }
  return (fajr: fajr / total, isha: isha / total);
}

DayTimes germanyTimes(Coordinates at, DateTime day,
    {PrayerAdjustments? adjustments}) {
  final date = DateTime.utc(day.year, day.month, day.day);
  final params = CalculationMethod.turkey.getParameters()..ishaAngle = 16;
  final base =
      PrayerTimes(at, DateComponents(date.year, date.month, date.day), params);

  // Astronomical sunset to sunrise, without the preset's 7 minute margins.
  final night =
      24 * 60 - (base.maghrib.difference(base.sunrise).inMinutes - 2 * 7);
  final fromSolstice = date.difference(DateTime.utc(date.year, 6, 21)).inDays;
  Duration share(_Summer rule, double atSolstice) {
    final beyond = max(
        0.0,
        (fromSolstice - _atLatitude(rule.centre, at.latitude)).abs() -
            _atLatitude(rule.start, at.latitude));
    final ratio = atSolstice + beyond * _atLatitude(rule.slope, at.latitude);
    return Duration(minutes: (night * ratio).round());
  }

  final shares = _sharesAt(at.latitude, at.longitude);
  final earliestFajr = base.sunrise.subtract(share(_fajrSummer, shares.fajr));
  final latestIsha = base.maghrib.add(share(_ishaSummer, shares.isha));
  // How far the sun gets below the horizon at midnight. Where it only just
  // reaches a twilight angle, adhan's time for that angle isn't usable, and the
  // night share applies anyway.
  final declination = 23.44 *
      sin(2 *
          pi *
          (284 + date.difference(DateTime.utc(date.year)).inDays + 1) /
          365);
  final depth = 90 - at.latitude.abs() - declination;
  final fajr = depth < 18.1 || base.fajr.isBefore(earliestFajr)
      ? earliestFajr
      : base.fajr;
  final isha =
      depth < 17 || base.isha.isAfter(latestIsha) ? latestIsha : base.isha;

  final user = adjustments ?? PrayerAdjustments();
  Duration minutes(int m) => Duration(minutes: m);
  return DayTimes(
    fajr: fajr.add(minutes(user.fajr)),
    sunrise: base.sunrise,
    dhuhr: base.dhuhr.add(minutes(user.dhuhr)),
    asr: base.asr.add(minutes(user.asr)),
    // A minute later than the preset, so Maghrib errs late rather than early.
    maghrib: base.maghrib.add(minutes(1 + user.maghrib)),
    isha: isha.add(minutes(user.isha)),
  );
}
