import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/benelux_times.dart';
import 'package:islamic_habits/utility/day_times.dart';
import 'package:islamic_habits/utility/denmark_times.dart';
import 'package:islamic_habits/utility/france_times.dart';
import 'package:islamic_habits/utility/germany_times.dart';
import 'package:islamic_habits/utility/irn_norway.dart';
import 'package:islamic_habits/utility/sweden_times.dart';
import 'package:islamic_habits/utility/uk_times.dart';
import 'package:islamic_habits/utility/vaasa_times.dart';

// Published local timetables that replace the method settings where they apply.
// The ids are persisted.
const irnNorway = 'irnNorway';
const londonUnified = 'londonUnified';
const birminghamCentral = 'birminghamCentral';
const diyanetGermany = 'diyanetGermany';
const vaasaMosque = 'vaasaMosque';
const parisMosque = 'parisMosque';
const asSoennah = 'asSoennah';
const diyanetDenmark = 'diyanetDenmark';
const islamiskaForbundet = 'islamiskaForbundet';

/// The publishers' own names, so they aren't translated.
const localTimetableNames = {
  irnNorway: 'Islamsk Råd Norge',
  londonUnified: 'London Unified Prayer Timetable',
  birminghamCentral: 'Birmingham Central Mosque',
  diyanetGermany: 'Diyanet (DITIB)',
  vaasaMosque: 'Vaasa Islamic Society',
  parisMosque: 'Grande Mosquée de Paris',
  asSoennah: 'Stichting as-Soennah',
  diyanetDenmark: 'Diyanet',
  islamiskaForbundet: 'Islamiska förbundet',
};

String? localTimetableFor(
    String countryCode, double latitude, double longitude) {
  if (irnCityFor(countryCode, latitude, longitude) != null) return irnNorway;
  if (isLondonUnifiedArea(countryCode, latitude, longitude)) {
    return londonUnified;
  }
  if (isBirminghamArea(countryCode, latitude, longitude)) {
    return birminghamCentral;
  }
  if (isGermanyTimesArea(countryCode)) return diyanetGermany;
  if (isVaasaArea(countryCode, latitude, longitude)) return vaasaMosque;
  if (isParisArea(countryCode, latitude, longitude)) return parisMosque;
  if (isBeneluxTimesArea(countryCode)) return asSoennah;
  if (isDenmarkTimesArea(countryCode)) return diyanetDenmark;
  if (isSwedenTimesArea(countryCode, latitude)) return islamiskaForbundet;
  return null;
}

/// Null if [id] is unknown or doesn't cover the point, so the caller can fall
/// back to the calculation method.
DayTimes? localTimes(
  String? id,
  DateTime date, {
  required double latitude,
  required double longitude,
  required Madhab madhab,
  required PrayerAdjustments adjustments,
}) {
  switch (id) {
    case irnNorway:
      final city = irnCityFor('NO', latitude, longitude);
      return city == null
          ? null
          : irnTimes(city, Coordinates(latitude, longitude), date,
              adjustments: adjustments);
    case londonUnified:
      return londonUnifiedTimes(date, madhab: madhab, adjustments: adjustments);
    case birminghamCentral:
      return birminghamCentralTimes(date,
          madhab: madhab, adjustments: adjustments);
    case diyanetGermany:
      return germanyTimes(Coordinates(latitude, longitude), date,
          adjustments: adjustments);
    case vaasaMosque:
      return vaasaTimes(Coordinates(latitude, longitude), date,
          madhab: madhab, adjustments: adjustments);
    case parisMosque:
      return franceTimes(Coordinates(latitude, longitude), date,
          madhab: madhab, adjustments: adjustments);
    case asSoennah:
      return beneluxTimes(Coordinates(latitude, longitude), date,
          madhab: madhab, adjustments: adjustments);
    case diyanetDenmark:
      return denmarkTimes(Coordinates(latitude, longitude), date,
          adjustments: adjustments);
    case islamiskaForbundet:
      return swedenTimes(Coordinates(latitude, longitude), date,
          adjustments: adjustments);
  }
  return null;
}
