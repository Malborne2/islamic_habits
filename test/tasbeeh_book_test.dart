import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/screens/tasbeeh_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a single phrase borrowed from the book counts swipes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TasbeehScreen(
          tasbih: TasbihRun(
              title: 'Book', counts: [100], said: 0, phrase: 'istighfar')),
    ));
    await tester.pump(const Duration(milliseconds: 100));

    final beads = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onPanEnd != null);
    for (var i = 0; i < 2; i++) {
      await tester.drag(beads, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 600));
    }

    expect(tester.takeException(), isNull);
    expect(find.text('2'), findsOneWidget);
  });
}
