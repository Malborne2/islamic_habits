import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/auto_prayer_settings.dart';
import 'package:islamic_habits/utility/country_methods.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:islamic_habits/utility/world_cities.dart';

void main() {
  test('every bundled city gives ordered prayer times in every season', () {
    for (final city in kWorldCities) {
      // Beyond this the sun may not rise or set at all.
      if (city.latitude.abs() > 65) continue;
      PrayerSettings.applyPlace(
          city.countryCode, city.latitude, city.longitude);
      PrayerSettings.latitude = city.latitude;
      PrayerSettings.longitude = city.longitude;
      for (final month in [3, 6, 9, 12]) {
        final t = PrayerSettings.timesFor(DateTime(2027, month, 21));
        final times = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
        for (var i = 1; i < times.length; i++) {
          expect(times[i].isAfter(times[i - 1]), isTrue,
              reason: '${city.label} month $month, index $i: $times');
        }
      }
    }
  });

  test('country choices', () {
    expect(countryMethodFor('FI').method, CalculationMethod.muslim_world_league);
    expect(countryMethodFor('SA').method, CalculationMethod.umm_al_qura);
    expect(countryMethodFor('PK').madhab, Madhab.hanafi);
    PrayerSettings.applyCountry('FR');
    final params = PrayerSettings.getParameters();
    expect([params.fajrAngle, params.ishaAngle], [15.0, 15.0]);
    expect(kCountryMethods.length, 75);
  });

  test('a map point takes the nearest city\'s country', () {
    expect(nearestCountryCode(63.1, 21.6), 'FI'); // Vaasa
    expect(nearestCountryCode(21.42, 39.83), 'SA'); // Makkah
  });
}
