import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/screens/prayer_timings_screen.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  testWidgets('delays move in steps of five minutes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    // Saving reschedules the reminders, which needs a plugin to talk to.
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dexterous.com/flutter/local_notifications'),
        (call) async => null);
    PrayerSettings.iqamaMinutes = [17, 20, 20, 10, 20];
    await tester.pumpWidget(const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PrayerTimingsScreen()));

    // A value from before the steps moves to a multiple of five.
    await tester.tap(find.byKey(const ValueKey('plus-0')));
    await tester.pump();
    expect(PrayerSettings.iqamaMinutes[0], 20);
    await tester.tap(find.byKey(const ValueKey('minus-0')));
    await tester.pump();
    expect(PrayerSettings.iqamaMinutes[0], 15);

    await tester.tap(find.text('Ask after iqama'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('plus-3')));
    await tester.pump();
    expect(PrayerSettings.reminderMinutes[3], 15);
    expect(PrayerSettings.iqamaMinutes[3], 10);
  });
}
