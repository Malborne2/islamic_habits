import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// Prayer times as Islamiska förbundet i Sverige publishes them
// (islamiskaforbundet.se/bonetider). It follows the European unified timetable
// drawn up with Diyanet: the summer rules aren't fully documented, so the
// numbers here were fitted to its 2027 timetables for 27 towns and are checked
// in test/sweden_timetable_test.dart. Denmark uses the same structure, see
// denmark_times.dart.
//
// Outside summer: Fajr 18 degrees, Isha 16 degrees, and the margins of adhan's
// Turkey preset. In summer Fajr is held to a share of the night before sunrise
// and Isha to a share of the night after Maghrib. The share is smallest near
// the solstice, grows by a fixed step a day further out, and differs from town
// to town. Far north, the day is never shorter than 5 or longer than 19 hours.

/// North of 66 degrees (Kiruna, Gällivare, Pajala) the published times are up
/// to 15 minutes from anything this reproduces, so the profile stops there.
bool isSwedenTimesArea(String countryCode, double latitude) =>
    countryCode == 'SE' && latitude < 66;

/// One town: its night shares at the solstice, and how they grow. [fc] and
/// [ic] are the middle of the flat period in days after 21 June, [fw] and [iw]
/// half its length, [fs] and [isl] the growth a day outside it.
class NightShareTown {
  final double lat, lon, fajr, fs, isha, isl;
  final int fc, fw, ic, iw;
  const NightShareTown(this.lat, this.lon, this.fc, this.fw, this.fs, this.fajr,
      this.ic, this.iw, this.isl, this.isha);
}

/// The town's own values within 15 km, otherwise an average weighted towards
/// the nearest towns.
NightShareTown _townAt(
    List<NightShareTown> towns, double latitude, double longitude) {
  var fc = 0.0, fw = 0.0, fs = 0.0, fajr = 0.0;
  var ic = 0.0, iw = 0.0, isl = 0.0, isha = 0.0, total = 0.0;
  final lonScale = cos(latitude * pi / 180);
  for (final town in towns) {
    final north = (town.lat - latitude) * 111.2;
    final east = (town.lon - longitude) * 111.2 * lonScale;
    final km = sqrt(north * north + east * east);
    if (km <= 15) return town;
    // Latitude matters far more than longitude, so near-latitude towns count.
    final d = sqrt(north * north + east * east / 9) + 10;
    final weight = 1 / (d * d);
    fc += weight * town.fc;
    fw += weight * town.fw;
    fs += weight * town.fs;
    fajr += weight * town.fajr;
    ic += weight * town.ic;
    iw += weight * town.iw;
    isl += weight * town.isl;
    isha += weight * town.isha;
    total += weight;
  }
  return NightShareTown(
      latitude,
      longitude,
      (fc / total).round(),
      (fw / total).round(),
      fs / total,
      fajr / total,
      (ic / total).round(),
      (iw / total).round(),
      isl / total,
      isha / total);
}

/// adhan can't build a day without a sunrise, so the Turkey preset with Isha at
/// 16 degrees is evaluated as far north as the sun still rises and sets, and
/// Asr is then worked out for the real latitude.
({
  DateTime fajr,
  DateTime sunrise,
  DateTime dhuhr,
  DateTime asr,
  DateTime maghrib,
  DateTime isha
}) _preset(Coordinates at, DateTime date, double declination) {
  final params = CalculationMethod.turkey.getParameters()..ishaAngle = 16;
  final components = DateComponents(date.year, date.month, date.day);
  final limit = 89.0 - declination.abs() - 0.5;
  final polar = at.latitude.abs() > limit;
  final t = PrayerTimes(
      polar ? Coordinates(limit, at.longitude) : at, components, params);
  var asr = t.asr;
  if (polar) {
    const rad = pi / 180;
    final phi = at.latitude * rad, delta = declination * rad;
    final altitude = atan(1 / (1 + tan((phi - delta).abs())));
    final cosine =
        (sin(altitude) - sin(phi) * sin(delta)) / (cos(phi) * cos(delta));
    final hours = acos(cosine.clamp(-1.0, 1.0)) / rad / 15;
    // The preset puts Dhuhr 5 minutes after the sun is highest.
    asr = t.dhuhr.add(Duration(minutes: (hours * 60).round() - 5));
  }
  return (
    fajr: t.fajr,
    sunrise: t.sunrise,
    dhuhr: t.dhuhr,
    asr: asr,
    maghrib: t.maghrib,
    isha: t.isha
  );
}

/// The sun's declination in degrees, roughly, on a day of the year.
double _declination(int dayOfYear) =>
    23.44 * sin(2 * pi * (284 + dayOfYear) / 365);

/// The shared calculation behind the Swedish and Danish timetables.
DayTimes nightShareTimes(
    List<NightShareTown> towns, Coordinates at, DateTime day,
    {PrayerAdjustments? adjustments}) {
  final date = DateTime.utc(day.year, day.month, day.day);
  final dayOfYear = date.difference(DateTime.utc(date.year)).inDays + 1;
  final declination = _declination(dayOfYear);
  final today = _preset(at, date, declination);
  // The published Asr, Maghrib and Isha are those of the astronomy of the day
  // before, while Fajr, sunrise and Dhuhr are the day's own.
  final before = _preset(
      at, date.subtract(const Duration(days: 1)), _declination(dayOfYear - 1));
  const oneDay = Duration(hours: 24);
  final base = (
    fajr: today.fajr,
    sunrise: today.sunrise,
    dhuhr: today.dhuhr,
    asr: before.asr.add(oneDay),
    maghrib: before.maghrib.add(oneDay),
    isha: before.isha.add(oneDay),
  );
  Duration minutes(int m) => Duration(minutes: m);

  DateTime between(DateTime t, DateTime low, DateTime high) => t.isBefore(low)
      ? low
      : t.isAfter(high)
          ? high
          : t;
  // Never less than 5 or more than 19 hours from sunrise to Maghrib. Only
  // reached north of about 60 degrees.
  final sunrise = between(base.sunrise, base.dhuhr.subtract(minutes(570)),
      base.dhuhr.subtract(minutes(150)));
  final maghrib = between(
      base.maghrib, base.dhuhr.add(minutes(150)), base.dhuhr.add(minutes(570)));

  // Sunset to sunrise, without the preset's 7 minute margins.
  final night = 24 * 60 - (maghrib.difference(sunrise).inMinutes - 2 * 7);
  final town = _townAt(towns, at.latitude, at.longitude);
  final fromSolstice = date.difference(DateTime.utc(date.year, 6, 21)).inDays;
  Duration share(int centre, int width, double slope, double atSolstice) {
    final beyond = max(0, (fromSolstice - centre).abs() - width);
    return minutes((night * (atSolstice + beyond * slope)).round());
  }

  final earliestFajr =
      sunrise.subtract(share(town.fc, town.fw, town.fs, town.fajr));
  final latestIsha = maghrib.add(share(town.ic, town.iw, town.isl, town.isha));
  // How far the sun gets below the horizon at midnight. Where it only just
  // reaches a twilight angle, the night share applies anyway.
  final depth = 90 - at.latitude.abs() - declination;
  final fajr = depth < 18.1 || base.fajr.isBefore(earliestFajr)
      ? earliestFajr
      : base.fajr;
  final isha =
      depth < 17 || base.isha.isAfter(latestIsha) ? latestIsha : base.isha;

  final user = adjustments ?? PrayerAdjustments();
  return DayTimes(
    fajr: fajr.add(minutes(user.fajr)),
    sunrise: sunrise,
    dhuhr: base.dhuhr.add(minutes(user.dhuhr)),
    asr: base.asr.add(minutes(user.asr)),
    // A minute later than the preset, so Maghrib errs late rather than early.
    maghrib: maghrib.add(minutes(1 + user.maghrib)),
    isha: isha.add(minutes(user.isha)),
  );
}

/// Fitted per town.
const _swedishTowns = <NightShareTown>[
  // stockholm
  NightShareTown(
      59.3293, 18.0686, 3, 57, 0.00098, 0.2027, -3, 57, 0.0011, 0.1804),
  // goteborg
  NightShareTown(
      57.7089, 11.9746, 3, 51, 0.00086, 0.2027, -3, 54, 0.0011, 0.1802),
  // malmo
  NightShareTown(
      55.605, 13.0038, 3, 45, 0.00074, 0.2029, 0, 45, 0.0008, 0.1804),
  // uppsala
  NightShareTown(
      59.8586, 17.6389, 3, 60, 0.00128, 0.1918, 0, 57, 0.00116, 0.1713),
  // vasteras
  NightShareTown(
      59.6099, 16.5448, 3, 57, 0.00092, 0.2048, -3, 57, 0.00092, 0.1825),
  // orebro
  NightShareTown(
      59.2753, 15.2134, 3, 57, 0.00128, 0.1839, 0, 57, 0.00134, 0.1641),
  // linkoping
  NightShareTown(
      58.4108, 15.6214, 6, 54, 0.00092, 0.1967, 0, 57, 0.00134, 0.1753),
  // helsingborg
  NightShareTown(
      56.0465, 12.6945, 3, 48, 0.00092, 0.1958, 0, 48, 0.00098, 0.1739),
  // jonkoping
  NightShareTown(
      57.7826, 14.1618, 3, 51, 0.00092, 0.1995, -3, 51, 0.00098, 0.1772),
  // norrkoping
  NightShareTown(
      58.5877, 16.1924, 3, 57, 0.00122, 0.1892, 0, 54, 0.00122, 0.168),
  // lund
  NightShareTown(55.7047, 13.191, 3, 45, 0.0008, 0.198, 0, 45, 0.00086, 0.176),
  // umea
  NightShareTown(
      63.8258, 20.263, 3, 63, 0.00128, 0.183, 0, 63, 0.00134, 0.1626),
  // gavle
  NightShareTown(
      60.6749, 17.1413, 3, 54, 0.00092, 0.2003, 0, 57, 0.00098, 0.1797),
  // boras
  NightShareTown(
      57.721, 12.9401, 3, 54, 0.00104, 0.2026, -3, 54, 0.00104, 0.181),
  // sodertalje
  NightShareTown(
      59.1955, 17.6253, 3, 57, 0.0011, 0.1936, 0, 57, 0.00128, 0.1717),
  // karlstad
  NightShareTown(
      59.3793, 13.5036, 3, 57, 0.00098, 0.2019, -3, 57, 0.00104, 0.1791),
  // vaxjo
  NightShareTown(
      56.8777, 14.8091, 3, 48, 0.00086, 0.1985, -3, 48, 0.00086, 0.1766),
  // halmstad
  NightShareTown(
      56.6745, 12.8578, 3, 48, 0.00092, 0.1936, 0, 48, 0.00098, 0.1724),
  // sundsvall
  NightShareTown(
      62.3908, 17.3069, 3, 60, 0.00098, 0.2023, 0, 57, 0.00086, 0.1798),
  // lulea
  NightShareTown(
      65.5848, 22.1547, 3, 72, 0.00134, 0.1943, 0, 69, 0.00134, 0.1713),
  // kalmar
  NightShareTown(
      56.6634, 16.3566, 3, 48, 0.00098, 0.1925, 0, 48, 0.00098, 0.1718),
  // ostersund
  NightShareTown(
      63.1792, 14.6357, 3, 66, 0.00122, 0.2015, -3, 66, 0.00134, 0.1786),
  // visby
  NightShareTown(
      57.6348, 18.2948, 3, 54, 0.00122, 0.1888, 0, 51, 0.0011, 0.168),
  // skelleftea
  NightShareTown(
      64.7507, 20.9528, 3, 69, 0.00128, 0.1981, 0, 69, 0.00134, 0.1762),
  // trollhattan
  NightShareTown(
      58.2837, 12.2886, 3, 54, 0.00122, 0.1865, 0, 54, 0.00128, 0.1662),
  // karlskrona
  NightShareTown(
      56.1612, 15.5869, 3, 48, 0.0008, 0.2035, -3, 48, 0.00086, 0.1809),
  // kristianstad
  NightShareTown(
      56.0294, 14.1567, 3, 48, 0.00086, 0.1965, 0, 48, 0.00092, 0.1749),
];

DayTimes swedenTimes(Coordinates at, DateTime day,
        {PrayerAdjustments? adjustments}) =>
    nightShareTimes(_swedishTowns, at, day, adjustments: adjustments);
