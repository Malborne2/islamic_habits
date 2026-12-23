import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';

// Prayer times as Stichting as-Soennah (al-yaqeen.com, The Hague) publishes
// them for Dutch and Belgian cities: 15 degrees for Fajr and Isha, held in
// summer to the share of the night they take on 8 May, Dhuhr a minute after noon. Checked
// against its 2027 timetables in test/benelux_timetable_test.dart.
//
// This is one organisation's timetable, not a national standard: other mosques
// in both countries use 18/17 degrees or Diyanet.

bool isBeneluxTimesArea(String countryCode) =>
    countryCode == 'NL' || countryCode == 'BE';

PrayerTimes _angles(Coordinates at, DateTime day, Madhab madhab) => PrayerTimes(
      at,
      DateComponents(day.year, day.month, day.day),
      CalculationParameters(fajrAngle: 15, ishaAngle: 15)..madhab = madhab,
    );

/// Minutes from Maghrib to the next sunrise, taking tomorrow's sunrise to be
/// today's.
int _night(PrayerTimes t) =>
    24 * 60 - t.maghrib.difference(t.sunrise).inMinutes;

/// Summer limit on Fajr before sunrise and Isha after Maghrib, as a share of
/// the night: the share 15 degrees takes on 8 May, found by fitting the
/// published timetables.
double _summerShare(Coordinates at, int year) {
  final t = _angles(at, DateTime(year, 5, 8), Madhab.shafi);
  return t.sunrise.difference(t.fajr).inMinutes / _night(t);
}

DayTimes beneluxTimes(Coordinates at, DateTime day,
    {Madhab madhab = Madhab.shafi, PrayerAdjustments? adjustments}) {
  final base = _angles(at, day, madhab);

  final share =
      Duration(minutes: (_night(base) * _summerShare(at, day.year)).round());
  // Where the sun never gets 15 degrees down, adhan's own fallback is half the
  // night, which the share always replaces.
  final earliestFajr = base.sunrise.subtract(share);
  final latestIsha = base.maghrib.add(share);
  final fajr = base.fajr.isBefore(earliestFajr) ? earliestFajr : base.fajr;
  final isha = base.isha.isAfter(latestIsha) ? latestIsha : base.isha;

  final user = adjustments ?? PrayerAdjustments();
  DateTime plus(DateTime t, int m) => t.add(Duration(minutes: m));
  return DayTimes(
    fajr: plus(fajr, user.fajr),
    sunrise: base.sunrise,
    dhuhr: plus(base.dhuhr, 1 + user.dhuhr),
    asr: plus(base.asr, user.asr),
    // A minute late, so Maghrib errs late rather than early.
    maghrib: plus(base.maghrib, 1 + user.maghrib),
    isha: plus(isha, user.isha),
  );
}
