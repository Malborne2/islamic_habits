import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/components/prayer_sheets.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    PrayerSettings.iqamaMinutes = [17, 20, 20, 10, 20];
    PrayerSettings.reminderMinutes =
        List.of(PrayerSettings.kDefaultReminderMinutes);
    PrayerSettings.iqamaAlertSound = IqamaAlertSound.sound;
  });

  Future<void> pump(WidgetTester tester, Widget body) async {
    // Saving reschedules the reminders, which needs a plugin to talk to.
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dexterous.com/flutter/local_notifications'),
        (call) async => null);
    await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: body)));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('one prayer\'s iqama moves in steps of five', (tester) async {
    await pump(
        tester,
        Builder(
            builder: (context) => TextButton(
                onPressed: () => showIqamaSheet(context, 0),
                child: const Text('open'))));
    await tap(tester, find.text('open'));

    // A value from before the steps moves to a multiple of five.
    await tap(tester, find.byKey(const ValueKey('plus-iqama')));
    expect(PrayerSettings.iqamaMinutes[0], 20);
    await tap(tester, find.byKey(const ValueKey('minus-iqama')));
    expect(PrayerSettings.iqamaMinutes, [15, 20, 20, 10, 20]);
  });

  testWidgets('the alert plays its sound unless told otherwise',
      (tester) async {
    await pump(tester, const PrayerNotificationRows());
    expect(find.text('5 min · Sound'), findsOneWidget);
    await tap(tester, find.text('Before iqama'));
    await tap(tester, find.text('Vibrate'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('PrayerIqamaAlertSound'), 'vibrate');
  });

  testWidgets('one delay for all prayers, or one each', (tester) async {
    await pump(tester, const PrayerNotificationRows());
    expect(find.text('10–15 min after iqama'), findsOneWidget);
    await tap(tester, find.text('Ask if you prayed'));
    expect(find.textContaining(': 10 min'), findsOneWidget);

    await tap(tester, find.byKey(const ValueKey('plus-ask')));
    expect(PrayerSettings.reminderMinutes, [20, 20, 20, 20, 20]);

    await tap(tester, find.text('Different for each prayer'));
    await tap(tester, find.byKey(const ValueKey('minus-3')));
    expect(PrayerSettings.reminderMinutes, [20, 20, 20, 15, 20]);
  });

  testWidgets('all iqama times can be changed from settings', (tester) async {
    await pump(tester, const IqamaTimesRow());
    expect(find.text('17 · 20 · 20 · 10 · 20'), findsOneWidget);
    await tap(tester, find.text('Iqama times'));
    await tap(tester, find.byKey(const ValueKey('plus-iqama-3')));
    expect(PrayerSettings.iqamaMinutes, [17, 20, 20, 15, 20]);
  });
}
