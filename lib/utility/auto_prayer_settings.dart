import 'dart:math';

import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/country_methods.dart';
import 'package:islamic_habits/utility/world_cities.dart';

// Used for countries the table doesn't list.
const CountryMethod kFallbackMethod =
    CountryMethod(CalculationMethod.muslim_world_league);

CountryMethod countryMethodFor(String countryCode) =>
    kCountryMethods[countryCode] ?? kFallbackMethod;

/// Far from the equator the twilight angle may never be reached, so Fajr and
/// Isha are bounded by a share of the night based on the method's own angle.
/// adhan throws if that rule is combined with a fixed-interval Isha.
HighLatitudeRule highLatitudeRuleFor(CountryMethod choice) {
  final hasIshaAngle = choice.method == CalculationMethod.other
      ? choice.ishaAngle != null
      : choice.method.getParameters().ishaAngle != null;
  return hasIshaAngle
      ? HighLatitudeRule.twilight_angle
      : HighLatitudeRule.middle_of_the_night;
}

/// Country of the bundled city closest to a point, for places picked on the
/// map. Offline and needs no location permission.
String nearestCountryCode(double latitude, double longitude) {
  final lonScale = cos(latitude * pi / 180);
  var best = kWorldCities.first;
  var bestDistance = double.infinity;
  for (final city in kWorldCities) {
    final dLat = city.latitude - latitude;
    var dLon = (city.longitude - longitude).abs();
    if (dLon > 180) dLon = 360 - dLon;
    final distance = dLat * dLat + dLon * lonScale * dLon * lonScale;
    if (distance < bestDistance) {
      best = city;
      bestDistance = distance;
    }
  }
  return best.countryCode;
}
