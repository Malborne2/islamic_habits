import 'dart:io';
import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/germany_times.dart';

// Compares the German profile with every day of Diyanet's published 2027
// timetables. They aren't ours to redistribute, so they stay local in
// tools/prayer_times/fixtures/ and each test is skipped without its file.
const _cities = {
  'flensburg': (54.7937, 9.447),
  'kiel': (54.3233, 10.1394),
  'rostock': (54.0924, 12.0991),
  'lubeck': (53.8655, 10.6866),
  'hamburg': (53.5511, 9.9937),
  'emden': (53.3594, 7.206),
  'bremen': (53.0793, 8.8017),
  'berlin': (52.52, 13.405),
  'hannover': (52.3759, 9.732),
  'osnabruck': (52.2799, 8.0472),
  'braunschweig': (52.2689, 10.5268),
  'magdeburg': (52.1205, 11.6276),
  'bielefeld': (52.0302, 8.5325),
  'munster': (51.9607, 7.6261),
  'paderborn': (51.7189, 8.7575),
  'gottingen': (51.5413, 9.9158),
  'kassel': (51.3127, 9.4797),
  'dresden': (51.0504, 13.7373),
  'erfurt': (50.9848, 11.0299),
  'koln': (50.9375, 6.9603),
  'siegen': (50.8748, 8.0243),
  'aachen': (50.7753, 6.0839),
  'giessen': (50.5841, 8.6784),
  'fulda': (50.5558, 9.6808),
  'frankfurt': (50.1109, 8.6821),
  'wurzburg': (49.7913, 9.9534),
  'mannheim': (49.4875, 8.466),
  'nurnberg': (49.4521, 11.0767),
  'saarbrucken': (49.2402, 6.9969),
  'heilbronn': (49.1427, 9.2109),
  'regensburg': (49.0134, 12.1016),
  'karlsruhe': (49.0069, 8.4037),
  'stuttgart': (48.7758, 9.1829),
  'passau': (48.5667, 13.4319),
  'ulm': (48.4011, 9.9876),
  'augsburg': (48.3705, 10.8978),
  'munchen': (48.1374, 11.5755),
  'freiburg': (47.999, 7.842),
  'kempten': (47.7267, 10.3139),
  'konstanz': (47.6779, 9.1732),
};

const _names = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

DateTime _lastSunday(int year, int month) {
  final end = DateTime.utc(year, month + 1, 0);
  return end.subtract(Duration(days: end.weekday % 7));
}

/// Germany's UTC offset in hours on a calendar date.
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
        File('tools/prayer_times/fixtures/diyanet_${entry.key}_2027.txt');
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
              germanyTimes(Coordinates(entry.value.$1, entry.value.$2), date);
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
        // The target is 3 minutes. A handful of summer days reach 4: never
        // more than 4, and on at most five days a city.
        expect(worst, lessThanOrEqualTo(4), reason: '$misses');
        expect(misses.length, lessThanOrEqualTo(5), reason: '$misses');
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
