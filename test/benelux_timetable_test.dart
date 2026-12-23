import 'dart:io';
import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/benelux_times.dart';

// Compares the Dutch and Belgian profile with every day of Stichting
// as-Soennah's published 2027 timetables.
// The timetables aren't ours to redistribute, so they stay local in
// tools/prayer_times/fixtures/ and each test is skipped without its file.
const _cities = {
  'yaqeen_denhaag_2027': (52.0767, 4.2986),
  'yaqeen_amsterdam_2027': (52.3676, 4.9041),
  'yaqeen_rotterdam_2027': (51.9244, 4.4777),
  'yaqeen_utrecht_2027': (52.0908, 5.1222),
  'yaqeen_eindhoven_2027': (51.4408, 5.4778),
  'yaqeen_groningen_2027': (53.2192, 6.5667),
  'yaqeen_maastricht_2027': (50.8514, 5.691),
  'yaqeen_enschede_2027': (52.2215, 6.8937),
  'yaqeen_brussel_2027': (50.8503, 4.3517),
  'yaqeen_antwerpen_2027': (51.2194, 4.4025),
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
          final t = beneluxTimes(Coordinates(entry.value.$1, entry.value.$2), date);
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
        expect(days, greaterThanOrEqualTo(365));
        expect(worst, lessThanOrEqualTo(3),
            reason: '${misses.length} over 3 min: ${misses.take(30)}');
        expect(earliestMaghrib, greaterThanOrEqualTo(0));
      },
      skip: fixture.existsSync() ? false : 'no local ${fixture.path}',
    );
  }
}
