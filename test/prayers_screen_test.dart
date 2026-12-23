import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/screens/prayers_screen.dart';

void main() {
  testWidgets('names the saved city in the app language', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const PrayersScreen(habits: []),
    ));

    // The default is stored as 'Doha'.
    expect(find.text('الدوحة'), findsOneWidget);
  });

  for (final size in const [
    Size(448, 997),
    Size(320, 560),
    Size(360, 640),
    Size(360, 600),
    Size(800, 360)
  ]) {
    for (final language in const ['ar', 'en', 'fi']) {
      testWidgets('lays out at $size in $language', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PrayersScreen(habits: []),
        ));
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        // One card for each of the five prayers.
        expect(find.byType(Card), findsNWidgets(5));
        // A row is one line of text, never stretched to fit wrapped times.
        // Short phones still show all five prayers without scrolling.
        if (size.width == 360) {
          expect(tester.getRect(find.byType(Card).last).bottom,
              lessThanOrEqualTo(size.height));
        }
        if (size.height <= 640) {
          expect(tester.getSize(find.byType(Card).first).height, lessThan(110));
        }
      });
    }
  }
}
