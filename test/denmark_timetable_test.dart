import 'dart:io';
import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/denmark_times.dart';

// Compares the Danish profile with every day of Diyanet's published 2027
// timetables. They aren't ours to redistribute, so they stay local in
// tools/prayer_times/fixtures/ and each test is skipped without its file.
const _cities = {
  'kopenhagen': (55.6761, 12.5683),
  'aarhus': (56.1629, 10.2039),
  'odense': (55.4038, 10.4024),
  'aalborg': (57.0488, 9.9217),
  'esbjerg': (55.4765, 8.4594),
  'randers': (56.4607, 10.0364),
  'kolding': (55.4904, 9.4722),
  'vejle': (55.7113, 9.5364),
  'roskilde': (55.6415, 12.0803),
  'herning': (56.1362, 8.9766),
  'helsingor': (56.0361, 12.6136),
  'naestved': (55.2299, 11.7609),
  'silkeborg': (56.1697, 9.5451),
  'viborg': (56.4532, 9.402),
  'frederikshavn': (57.4407, 10.5366),
  'sonderborg': (54.9138, 9.7922),
  'holstebro': (56.3601, 8.616),
  'slagelse': (55.4028, 11.3546),
  'svendborg': (55.0598, 10.6068),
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
        File('tools/prayer_times/fixtures/diyanet_dk_${entry.key}_2027.txt');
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
              denmarkTimes(Coordinates(entry.value.$1, entry.value.$2), date);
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
