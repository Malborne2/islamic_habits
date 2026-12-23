import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/irn_norway.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';

// Compares a profile with every day of a published timetable. The timetables
// aren't ours to redistribute, so they stay local in
// tools/prayer_times/fixtures/ and each test is skipped without its file.
//
// Summer time in all these countries: last Sunday of March to that of October.
bool _summer(DateTime d) {
  DateTime lastSunday(int month) {
    final end = DateTime.utc(d.year, month + 1, 0);
    return end.subtract(Duration(days: end.weekday % 7));
  }

  return !d.isBefore(lastSunday(3)) && d.isBefore(lastSunday(10));
}

typedef Calculate = List<DateTime> Function(DateTime date);

void compare(String file, int standardOffsetHours, Calculate calculate) {
  final fixture = File('tools/prayer_times/fixtures/$file');
  test(
    file,
    () {
      const names = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];
      final diffs = List.generate(6, (_) => <int, int>{});
      final misses = <String>[];
      for (final line in fixture.readAsLinesSync()) {
        final cells = line.split(' ');
        final d = DateTime.parse(cells[0]);
        final date = DateTime.utc(d.year, d.month, d.day);
        final offset = standardOffsetHours + (_summer(date) ? 1 : 0);
        final ours = calculate(date);
        DateTime? previous;
        for (var i = 0; i < 6; i++) {
          if (cells[i + 1] == '-') continue;
          final hm = cells[i + 1].split(':').map(int.parse).toList();
          var published =
              date.add(Duration(hours: hm[0] - offset, minutes: hm[1]));
          // Far north, Isha can fall after midnight.
          if (previous != null && published.isBefore(previous)) {
            published = published.add(const Duration(days: 1));
          }
          previous = published;
          final diff = ours[i].toUtc().difference(published).inMinutes;
          diffs[i][diff] = (diffs[i][diff] ?? 0) + 1;
          if (diff.abs() > 3) misses.add('${cells[0]} ${names[i]} $diff');
        }
      }
      for (var i = 0; i < 6; i++) {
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
  Calculate irn(IrnCity city) => (date) {
        final t =
            irnTimes(city, Coordinates(city.latitude, city.longitude), date);
        return [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
      };

  // Vaasa Center Mosque, as picking the place automatically selects it.
  compare('vaasa_2026.txt', 2, (date) {
    PrayerSettings.latitude = 63.0901;
    PrayerSettings.longitude = 21.6263;
    PrayerSettings.applyPlace('FI', 63.0901, 21.6263);
    final t = PrayerSettings.timesFor(date);
    return [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
  });
  compare('oslo_2026.txt', 1, irn(irnCities.first));
  for (final city in irnCities) {
    compare('${city.name.toLowerCase()}_2027.txt', 1, irn(city));
  }
}
