import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/notification_service.dart';

void main() {
  test('each day of the scheduled window has its own notification ids', () {
    final ids = <int>{};
    // Across a month boundary.
    for (var day = 0; day < 7; day++) {
      final date = DateTime(2026, 12, 28 + day);
      for (var prayer = 0; prayer < 5; prayer++) {
        ids.add(NotificationService.prayerReminderId(date, prayer));
        ids.add(NotificationService.adhanId(date, prayer));
        ids.add(NotificationService.iqamaAlertId(date, prayer));
      }
    }
    expect(ids.length, 105);
    // Below the habit reminders, and clear of the Settings test (99).
    expect(ids.every((id) => id < 1000 && id != 99), isTrue);
  });

  test('the iqama alert comes five minutes before the iqama', () {
    final adhan = DateTime(2026, 12, 24, 12);
    expect(NotificationService.iqamaAlertTime(adhan, 20),
        DateTime(2026, 12, 24, 12, 15));
    expect(NotificationService.iqamaAlertTime(adhan, 5), adhan);
    expect(NotificationService.iqamaAlertTime(adhan, 3), isNull);
  });

  test('the id does not depend on the time of day', () {
    expect(
        NotificationService.prayerReminderId(DateTime(2026, 3, 29, 23, 59), 4),
        NotificationService.prayerReminderId(DateTime(2026, 3, 29), 4));
  });

  test('an answer is logged on the day that was asked about', () {
    final payload =
        NotificationService.prayerPayload(4, DateTime(2026, 12, 24, 23));
    final parsed = NotificationService.parsePrayerPayload(payload);
    expect(parsed.prayer, 'Al Isha');
    expect(parsed.date, DateTime(2026, 12, 24));
  });

  test('a reminder scheduled by an older version still parses', () {
    final parsed = NotificationService.parsePrayerPayload('Al Fajir');
    expect(parsed.prayer, 'Al Fajir');
    expect(parsed.date, isNull);
  });
}
