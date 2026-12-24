import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the reminder follows each iqama, sooner for Maghrib', () {
    final delays = [
      for (var i = 0; i < 5; i++) PrayerSettings.reminderDelay(i).inMinutes
    ];
    expect(delays, [40, 35, 35, 20, 35]);
  });

  test('a chosen wait is kept', () async {
    SharedPreferences.setMockInitialValues({});
    await PrayerSettings.setReminderMinutes(3, 5);
    PrayerSettings.reminderMinutes = List.of(
        PrayerSettings.kDefaultReminderMinutes);
    await PrayerSettings.load();
    expect(PrayerSettings.reminderDelay(3).inMinutes, 15);
  });
}
