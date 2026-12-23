import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/uk_times.dart';

// Compares the UK profiles with every day of the London Unified Prayer
// Timetable and Birmingham Central Mosque's. The timetables stay local in tools/prayer_times/fixtures/ and each
// test is skipped without its file. Columns: date fajr sunrise zuhr asr(mithl 1)
// maghrib isha [asr(mithl 2)], in UK local time.

bool _summer(DateTime d) {
  DateTime lastSunday(int month) {
    final end = DateTime.utc(d.year, month + 1, 0);
    return end.subtract(Duration(days: end.weekday % 7));
  }

  return !d.isBefore(lastSunday(3)) && d.isBefore(lastSunday(10));
}

typedef Calculate = List<DateTime> Function(DateTime date);

/// Fixture rows the publisher evidently mistyped.
const _typos = {'isha 01-13', 'isha 10-31'};

List<DateTime> london(DateTime date) {
  final t = londonUnifiedTimes(date);
  final hanafi = londonUnifiedTimes(date, madhab: Madhab.hanafi);
  return [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha, hanafi.asr];
}

List<DateTime> birmingham(DateTime date) {
  final t = birminghamCentralTimes(date);
  return [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
}

void compare(String file, Calculate calculate) {
  final fixture = File('tools/prayer_times/fixtures/$file');
  test(
    file,
    () {
      const names = [
        'fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha', 'asr hanafi' //
      ];
      final diffs = List.generate(7, (_) => <int, int>{});
      final misses = <String>[];
      for (final line in fixture.readAsLinesSync()) {
        final cells = line.split(' ');
        final d = DateTime.parse(cells[0]);
        final date = DateTime.utc(d.year, d.month, d.day);
        final offset = _summer(date) ? 1 : 0;
        final ours = calculate(date);
        for (var i = 0; i < ours.length; i++) {
          final hm = cells[i + 1].split(':').map(int.parse).toList();
          final published =
              date.add(Duration(hours: hm[0] - offset, minutes: hm[1]));
          final diff = ours[i].toUtc().difference(published).inMinutes;
          diffs[i][diff] = (diffs[i][diff] ?? 0) + 1;
          if (diff.abs() > 3 &&
              !(file.startsWith('birmingham') &&
                  _typos.contains('${names[i]} ${cells[0].substring(5)}'))) {
            misses.add('${cells[0]} ${names[i]} $diff');
          }
        }
      }
      for (var i = 0; i < 7; i++) {
        if (diffs[i].isEmpty) continue;
        final sorted = diffs[i].keys.toList()..sort();
        // ignore: avoid_print
        print('${names[i]}: ${{for (final k in sorted) k: diffs[i][k]}}');
      }
      expect(misses, isEmpty,
          reason: '${misses.length} over 3 min, first: ${misses.take(30)}');
    },
    skip: fixture.existsSync() ? false : 'no local $file',
  );
}

void main() {
  compare('london_2026.txt', london);
  compare('london_2027.txt', london);
  compare('birmingham_2026.txt', birmingham);
  compare('birmingham_2027.txt', birmingham);

  test('the London area is the M25', () {
    expect(isLondonUnifiedArea('GB', 51.5171, -0.0656), isTrue); // Whitechapel
    expect(isLondonUnifiedArea('GB', 51.3762, -0.0982), isTrue); // Croydon
    expect(isLondonUnifiedArea('GB', 52.4862, -1.8904), isFalse); // Birmingham
    expect(isLondonUnifiedArea('FR', 51.5073, -0.12755), isFalse);
  });
}
