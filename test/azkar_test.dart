import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/azkar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final chapters =
      parseAzkar(File('assets/azkar/azkar.json').readAsStringSync());

  test('every entry has text and a count, every id is unique', () {
    expect(chapters.map((c) => c.id).toSet(), hasLength(chapters.length));
    for (final chapter in chapters) {
      expect(chapter.items, isNotEmpty, reason: chapter.id);
      for (final item in chapter.items) {
        expect(item.arabic, isNotEmpty);
        expect(item.count, greaterThan(0));
        expect(item.transliteration('en'), isNotEmpty);
        expect(item.transliteration('ar'), isNull);
      }
    }
  });

  test('holds the daily sets only', () {
    expect(chapters.map((c) => c.id),
        ['morning', 'evening', 'afterPrayer', 'sleep', 'wake']);
  });

  test('counts are kept for the day only', () async {
    SharedPreferences.setMockInitialValues({});
    final morning = chapters.first;
    final counts = await AzkarStore.counts(morning, DateTime(2026, 12, 24));
    counts[0] = 1;
    await AzkarStore.saveCounts(morning, counts, DateTime(2026, 12, 24));

    expect((await AzkarStore.counts(morning, DateTime(2026, 12, 24, 23))).first,
        1);
    expect((await AzkarStore.counts(morning, DateTime(2026, 12, 25))).first, 0);
  });
}
