import 'dart:io';
import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/sweden_times.dart';

// Compares the Swedish profile with every day of Islamiska förbundet's
// published 2027 timetables. They aren't ours to redistribute, so they stay local in
// tools/prayer_times/fixtures/ and each test is skipped without its file.
// Kiruna is left out (north of the profile's area), and so is Ystad, whose
// published times are those of a point about 3 minutes further west.
const _cities = {
  'stockholm': (59.3293, 18.0686),
  'goteborg': (57.7089, 11.9746),
  'malmo': (55.605, 13.0038),
  'uppsala': (59.8586, 17.6389),
  'vasteras': (59.6099, 16.5448),
  'orebro': (59.2753, 15.2134),
  'linkoping': (58.4108, 15.6214),
  'helsingborg': (56.0465, 12.6945),
  'jonkoping': (57.7826, 14.1618),
  'norrkoping': (58.5877, 16.1924),
  'lund': (55.7047, 13.191),
  'umea': (63.8258, 20.263),
  'gavle': (60.6749, 17.1413),
  'boras': (57.721, 12.9401),
  'sodertalje': (59.1955, 17.6253),
  'karlstad': (59.3793, 13.5036),
  'vaxjo': (56.8777, 14.8091),
  'halmstad': (56.6745, 12.8578),
  'sundsvall': (62.3908, 17.3069),
  'lulea': (65.5848, 22.1547),
  'kalmar': (56.6634, 16.3566),
  'ostersund': (63.1792, 14.6357),
  'visby': (57.6348, 18.2948),
  'skelleftea': (64.7507, 20.9528),
  'trollhattan': (58.2837, 12.2886),
  'karlskrona': (56.1612, 15.5869),
  'kristianstad': (56.0294, 14.1567),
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
  final total = List.generate(6, (_) => <int, int>{});

  String sorted(Map<int, int> m) =>
      '${{for (final k in m.keys.toList()..sort()) k: m[k]}}';

  for (final entry in _cities.entries) {
    final fixture =
        File('tools/prayer_times/fixtures/if_${entry.key}_2027.txt');
    test(
      entry.key,
      () {
        final diffs = List.generate(6, (_) => <int, int>{});
        final misses = <String>[];
        var days = 0;
        var worst = 0;
        for (final line in fixture.readAsLinesSync()) {
          if (line.isEmpty) continue;
          final cells = line.split(' ');
          final d = DateTime.parse(cells[0]);
          final date = DateTime.utc(d.year, d.month, d.day);
          final t =
              swedenTimes(Coordinates(entry.value.$1, entry.value.$2), date);
          final ours = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
          days++;
          for (var i = 0; i < 6; i++) {
            final hm = cells[i + 1].split(':').map(int.parse).toList();
            final published = date
                .add(Duration(hours: hm[0] - _offset(date), minutes: hm[1]));
            var diff = ours[i].toUtc().difference(published).inMinutes;
            diffs[i][diff] = (diffs[i][diff] ?? 0) + 1;
            total[i][diff] = (total[i][diff] ?? 0) + 1;
            worst = max(worst, diff.abs());
            if (diff.abs() > 3) {
              misses.add('${cells[0]} ${_names[i]} $diff');
            }
          }
        }
        for (var i = 0; i < 6; i++) {
          // ignore: avoid_print
          print('${entry.key} ${_names[i]}: ${sorted(diffs[i])}');
        }
        expect(days, 365);
        // The target is 3 minutes. South of 60.5 degrees a few days reach 4;
        // further north the late spring and July days are up to 7 out.
        final south = entry.value.$1 < 60.5;
        expect(worst, lessThanOrEqualTo(south ? 4 : 7), reason: '$misses');
        if (south) {
          expect(misses.length, lessThanOrEqualTo(12), reason: '$misses');
        }
      },
      skip: fixture.existsSync() ? false : 'no local ${fixture.path}',
    );
  }

  tearDownAll(() {
    for (var i = 0; i < 6; i++) {
      // ignore: avoid_print
      print('ALL ${_names[i]}: ${sorted(total[i])}');
    }
  });
}
