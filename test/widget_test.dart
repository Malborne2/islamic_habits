import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the app builds its first screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(IslamicHabits());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
