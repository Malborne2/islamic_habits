import 'dart:io';
import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/france_times.dart';

// Compares the French profile with every day of the Grande Mosquée de Paris's
// 2026 timetable that could be collected: February, 1-19 March, May to August
// and December.
// The timetables aren't ours to redistribute, so they stay local in
// tools/prayer_times/fixtures/ and each test is skipped without its file.
const _cities = {
  'paris_gmp_2026': (48.8566, 2.3522),
};

const _names = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

DateTime _lastSunday(int year, int month) {
  final end = DateTime.utc(year, month + 1, 0);
  return end.subtract(Duration(days: end.weekday % 7));
}

/// The UTC offset in hours on a calendar date.
int _offset(DateTime d) =>
    !d.isBefore(_lastSunday(d.year, 3)) && d.isBefore(_lastSunday(d.year, 10))
        ? 2
        : 1;

void main() {
  for (final entry in _cities.entries) {
    final fixture = File('tools/prayer_times/fixtures/${entry.key}.txt');
    test(
      entry.key,
      () {
        final diffs = List.generate(6, (_) => <int, int>{});
        final misses = <String>[];
        var days = 0;
        var worst = 0;
        var earliestMaghrib = 0;
        for (final line in fixture.readAsLinesSync()) {
          if (line.isEmpty) continue;
          final cells = line.split(' ');
          final d = DateTime.parse(cells[0]);
          final date = DateTime.utc(d.year, d.month, d.day);
          final t = franceTimes(Coordinates(entry.value.$1, entry.value.$2), date);
          final ours = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
          days++;
          DateTime? previous;
          for (var i = 0; i < 6; i++) {
            final hm = cells[i + 1].split(':').map(int.parse).toList();
            var published = date
                .add(Duration(hours: hm[0] - _offset(date), minutes: hm[1]));
            if (previous != null && published.isBefore(previous)) {
              published = published.add(const Duration(days: 1));
            }
            previous = published;
            final diff = ours[i].toUtc().difference(published).inMinutes;
            diffs[i][diff] = (diffs[i][diff] ?? 0) + 1;
            worst = max(worst, diff.abs());
            if (i == 4) earliestMaghrib = min(earliestMaghrib, diff);
            if (diff.abs() > 3) misses.add('${cells[0]} ${_names[i]} $diff');
          }
        }
        for (var i = 0; i < 6; i++) {
          final keys = diffs[i].keys.toList()..sort();
          // ignore: avoid_print
          print('${entry.key} ${_names[i]}: '
              '${{for (final k in keys) k: diffs[i][k]}}');
        }
        expect(days, greaterThanOrEqualTo(201));
        expect(worst, lessThanOrEqualTo(3),
            reason: '${misses.length} over 3 min: ${misses.take(30)}');
        expect(earliestMaghrib, greaterThanOrEqualTo(0));
      },
      skip: fixture.existsSync() ? false : 'no local ${fixture.path}',
    );
  }
}
