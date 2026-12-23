import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// The calendar of the Vaasa Islamic Society's mosque: Muslim World League with
// the twilight-angle summer rule, except that the Asr shadow angle is taken from
// the sun's position on the following day. The winter sun barely rises that far
// north, so that detail alone moves Asr by up to 11 minutes. Checked against
// every day of its calendar in test/timetable_fit_test.dart.

const _latitude = 63.0901, _longitude = 21.6263;

bool isVaasaArea(String countryCode, double latitude, double longitude) {
  if (countryCode != 'FI') return false;
  final north = (latitude - _latitude) * 111.2;
  final east = (longitude - _longitude) * 111.2 * cos(_latitude * pi / 180);
  return sqrt(north * north + east * east) <= 30;
}

double _radians(double degrees) => degrees * pi / 180;

/// The sun's declination in radians.
double _declination(DateTime utc) {
  final t =
      (utc.millisecondsSinceEpoch / 86400000 + 2440587.5 - 2451545) / 36525;
  final meanLongitude = 280.46646 + 36000.76983 * t;
  final anomaly = _radians(357.52911 + 35999.05029 * t);
  final node = _radians(125.04 - 1934.136 * t);
  final longitude = _radians(meanLongitude +
      (1.914602 - 0.004817 * t) * sin(anomaly) +
      0.019993 * sin(2 * anomaly) -
      0.00569 -
      0.00478 * sin(node));
  final obliquity = _radians(23.439291 - 0.0130042 * t + 0.00256 * cos(node));
  return asin(sin(obliquity) * sin(longitude));
}

DayTimes vaasaTimes(
  Coordinates at,
  DateTime date, {
  required Madhab madhab,
  required PrayerAdjustments adjustments,
}) {
  final params = CalculationMethod.muslim_world_league.getParameters()
    ..highLatitudeRule = HighLatitudeRule.twilight_angle
    ..madhab = madhab
    ..adjustments = adjustments;
  final t = PrayerTimes(at, DateComponents.from(date), params);

  final latitude = _radians(at.latitude);
  final day = DateTime.utc(date.year, date.month, date.day);
  final today = _declination(day.add(const Duration(hours: 10)));
  final tomorrow = _declination(day.add(const Duration(hours: 33)));
  final shadow = madhab == Madhab.hanafi ? 2 : 1;
  final altitude = atan(1 / (shadow + tan((latitude - tomorrow).abs())));
  final hourAngle = acos(((sin(altitude) - sin(latitude) * sin(today)) /
          (cos(latitude) * cos(today)))
      .clamp(-1.0, 1.0));
  // Dhuhr is a minute after the sun's transit; each radian is 720/pi minutes.
  final asr = t.dhuhr.add(Duration(
      minutes: (hourAngle * 720 / pi).round() -
          1 -
          adjustments.dhuhr +
          adjustments.asr));

  return DayTimes(
    fajr: t.fajr,
    sunrise: t.sunrise,
    dhuhr: t.dhuhr,
    asr: asr,
    maghrib: t.maghrib,
    isha: t.isha,
  );
}
