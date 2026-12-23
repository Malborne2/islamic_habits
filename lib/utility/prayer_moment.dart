import 'package:islamic_habits/utility/day_times.dart';

/// What the prayer times screen is counting down to.
class PrayerMoment {
  /// 0 = Fajr ... 4 = Isha.
  final int prayer;

  /// The iqama while [awaitingIqama], otherwise the adhan.
  final DateTime target;

  /// The adhan of [prayer], which also says which day it belongs to.
  final DateTime adhan;

  /// True between an adhan and its iqama.
  final bool awaitingIqama;

  const PrayerMoment(this.prayer, this.target, this.adhan,
      {this.awaitingIqama = false});
}

List<DateTime> fivePrayers(DayTimes t) =>
    [t.fajr, t.dhuhr, t.asr, t.maghrib, t.isha];

/// [iqamaMinutes] holds one value per prayer, Fajr to Isha.
PrayerMoment prayerMoment(
    DateTime now, DayTimes today, DayTimes tomorrow, List<int> iqamaMinutes) {
  final times = fivePrayers(today);
  for (var i = 0; i < 5; i++) {
    if (times[i].isAfter(now)) return PrayerMoment(i, times[i], times[i]);
    final iqama = times[i].add(Duration(minutes: iqamaMinutes[i]));
    if (iqama.isAfter(now)) {
      return PrayerMoment(i, iqama, times[i], awaitingIqama: true);
    }
  }
  return PrayerMoment(0, tomorrow.fajr, tomorrow.fajr);
}
