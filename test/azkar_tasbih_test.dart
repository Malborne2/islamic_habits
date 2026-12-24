import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/azkar.dart';

void main() {
  final chapters =
      parseAzkar(File('assets/azkar/azkar.json').readAsStringSync());

  test('only the after-prayer and bedtime tasbih share a page', () {
    final shared = {
      for (final chapter in chapters)
        chapter.id: [
          for (final step in azkarSteps(chapter.items))
            if (step.length > 1) [for (final i in step) chapter.items[i].count]
        ]
    };
    expect(shared, {
      'morning': [],
      'evening': [],
      'afterPrayer': [
        [33, 33, 33]
      ],
      'sleep': [
        [33, 33, 34]
      ],
      'wake': [],
    });
  });

  test('the hundreds of the daily sets can be said on the beads', () {
    for (final id in ['morning', 'evening']) {
      final items = chapters.firstWhere((c) => c.id == id).items;
      expect([
        for (final item in items)
          if (item.beads != null) item.count
      ], id == 'morning' ? [100, 100] : [100]);
      // The salawat closes both sets.
      expect(items.last.count, 10);
      expect(items.last.translation('en'), contains('Muhammad'));
    }
  });

  test('beads said fill the phrases in turn', () {
    final chapter = chapters.firstWhere((c) => c.id == 'sleep');
    final step = azkarSteps(chapter.items).firstWhere((s) => s.length > 1);
    final counts = List.filled(chapter.items.length, 0);
    spreadCount(counts, step, chapter.items, 70);
    expect([for (final i in step) counts[i]], [33, 33, 4]);
  });
}
