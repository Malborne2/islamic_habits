import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/day_times.dart';
import 'package:islamic_habits/utility/prayer_moment.dart';

DayTimes _day(int d) {
  DateTime at(int h, int m) => DateTime(2026, 12, d, h, m);
  return DayTimes(
    fajr: at(5, 0),
    sunrise: at(6, 20),
    dhuhr: at(12, 0),
    asr: at(15, 0),
    maghrib: at(17, 0),
    isha: at(18, 30),
  );
}

void main() {
  const iqama = [20, 15, 15, 5, 15];
  PrayerMoment at(int h, int m) =>
      prayerMoment(DateTime(2026, 12, 24, h, m), _day(24), _day(25), iqama);

  test('counts down to the next adhan', () {
    final moment = at(8, 0);
    expect(moment.prayer, 1);
    expect(moment.awaitingIqama, isFalse);
    expect(moment.target, DateTime(2026, 12, 24, 12, 0));
  });

  test('counts down to the iqama from the adhan until the iqama', () {
    for (final minute in [0, 4]) {
      final moment = at(17, minute);
      expect(moment.prayer, 3);
      expect(moment.awaitingIqama, isTrue);
      expect(moment.target, DateTime(2026, 12, 24, 17, 5));
    }
    expect(at(17, 5).prayer, 4);
    expect(at(17, 5).awaitingIqama, isFalse);
  });

  test("moves on to tomorrow's Fajr after Isha", () {
    final moment = at(20, 0);
    expect(moment.prayer, 0);
    expect(moment.target, DateTime(2026, 12, 25, 5, 0));
  });
}
