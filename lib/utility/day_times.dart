import 'package:adhan/adhan.dart';

/// One day's prayer times, however they were calculated.
class DayTimes {
  final DateTime fajr, sunrise, dhuhr, asr, maghrib, isha;

  const DayTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  DateTime? timeForPrayer(Prayer prayer) => switch (prayer) {
        Prayer.fajr => fajr,
        Prayer.sunrise => sunrise,
        Prayer.dhuhr => dhuhr,
        Prayer.asr => asr,
        Prayer.maghrib => maghrib,
        Prayer.isha => isha,
        Prayer.none => null,
      };

  Prayer currentPrayer([DateTime? at]) {
    final now = at ?? DateTime.now();
    for (final prayer in const [
      Prayer.isha,
      Prayer.maghrib,
      Prayer.asr,
      Prayer.dhuhr,
      Prayer.sunrise,
      Prayer.fajr,
    ]) {
      if (!now.isBefore(timeForPrayer(prayer)!)) return prayer;
    }
    return Prayer.none;
  }

  /// [Prayer.none] once Isha has passed.
  Prayer nextPrayer([DateTime? at]) {
    final now = at ?? DateTime.now();
    for (final prayer in const [
      Prayer.fajr,
      Prayer.sunrise,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ]) {
      if (timeForPrayer(prayer)!.isAfter(now)) return prayer;
    }
    return Prayer.none;
  }
}
