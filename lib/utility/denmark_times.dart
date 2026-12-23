import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/day_times.dart';
import 'package:islamic_habits/utility/sweden_times.dart';

// Prayer times as Diyanet publishes them for Danish towns
// (namazvakitleri.diyanet.gov.tr), the European unified timetable; islam.dk's
// Ramadan table matches it too. The calculation is the one in
// sweden_times.dart, with shares fitted to Diyanet's 2027 timetables for 19
// towns and checked in test/denmark_timetable_test.dart.

bool isDenmarkTimesArea(String countryCode) => countryCode == 'DK';

/// Fitted per town.
const _danishTowns = <NightShareTown>[
  // kopenhagen
  NightShareTown(
      55.6761, 12.5683, 3, 45, 0.0008, 0.1995, 0, 45, 0.00086, 0.1776),
  // aarhus
  NightShareTown(
      56.1629, 10.2039, 6, 45, 0.00092, 0.1847, 0, 48, 0.0011, 0.1662),
  // odense
  NightShareTown(
      55.4038, 10.4024, 3, 45, 0.0008, 0.2002, 0, 45, 0.00086, 0.178),
  // aalborg
  NightShareTown(
      57.0488, 9.9217, 3, 51, 0.0011, 0.1869, 0, 48, 0.00104, 0.1656),
  // esbjerg
  NightShareTown(
      55.4765, 8.4594, 3, 45, 0.00086, 0.1955, 0, 45, 0.00092, 0.174),
  // randers
  NightShareTown(
      56.4607, 10.0364, 3, 48, 0.0008, 0.2031, 0, 51, 0.00104, 0.1811),
  // kolding
  NightShareTown(
      55.4904, 9.4722, 3, 45, 0.00086, 0.1934, 0, 45, 0.00098, 0.1723),
  // vejle
  NightShareTown(
      55.7113, 9.5364, 3, 45, 0.0008, 0.1975, 0, 45, 0.00092, 0.1756),
  // roskilde
  NightShareTown(
      55.6415, 12.0803, 3, 48, 0.00086, 0.2016, 0, 45, 0.00086, 0.1786),
  // herning
  NightShareTown(
      56.1362, 8.9766, 6, 48, 0.00098, 0.1882, 0, 48, 0.00116, 0.1667),
  // helsingor
  NightShareTown(
      56.0361, 12.6136, 3, 48, 0.00092, 0.1959, 0, 48, 0.00098, 0.1745),
  // naestved
  NightShareTown(
      55.2299, 11.7609, 3, 45, 0.00086, 0.1936, 0, 45, 0.00092, 0.1722),
  // silkeborg
  NightShareTown(
      56.1697, 9.5451, 6, 48, 0.00104, 0.1834, 0, 45, 0.0011, 0.1616),
  // viborg
  NightShareTown(56.4532, 9.402, 3, 48, 0.0011, 0.1828, 0, 48, 0.00116, 0.163),
  // frederikshavn
  NightShareTown(
      57.4407, 10.5366, 3, 51, 0.00086, 0.2011, -3, 51, 0.00092, 0.1789),
  // sonderborg
  NightShareTown(
      54.9138, 9.7922, 3, 45, 0.00092, 0.1955, 0, 45, 0.00092, 0.1739),
  // holstebro
  NightShareTown(56.3601, 8.616, 3, 48, 0.00092, 0.194, 0, 48, 0.00104, 0.1723),
  // slagelse
  NightShareTown(
      55.4028, 11.3546, 3, 45, 0.0008, 0.199, 0, 45, 0.00086, 0.1772),
  // svendborg
  NightShareTown(
      55.0598, 10.6068, 3, 45, 0.00074, 0.2017, 0, 45, 0.00086, 0.1798),
];

DayTimes denmarkTimes(Coordinates at, DateTime day,
        {PrayerAdjustments? adjustments}) =>
    nightShareTimes(_danishTowns, at, day, adjustments: adjustments);
