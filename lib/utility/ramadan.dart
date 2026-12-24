import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:islamic_habits/utility/built_in_habits.dart';
import 'package:islamic_habits/utility/constants.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Taraweeh is a habit that is only there during the month, so it ends at Eid
/// and returns the next year. A khatma raises the Quran habit's goal instead.
const kPlanTaraweeh = 'taraweeh';

const kTaraweehName = 'Taraweeh';

const kQuranPages = 604;

bool isRamadan(DateTime date) => hijriOf(date).hMonth == 9;

/// The Ramadan that [today] is in, or else the next one.
({DateTime first, int days}) ramadanFrom(DateTime today) {
  var first = DateTime(today.year, today.month, today.day);
  if (isRamadan(first)) {
    while (isRamadan(DateTime(first.year, first.month, first.day - 1))) {
      first = DateTime(first.year, first.month, first.day - 1);
    }
  } else {
    while (!isRamadan(first)) {
      first = DateTime(first.year, first.month, first.day + 1);
    }
  }
  var days = 1;
  while (isRamadan(DateTime(first.year, first.month, first.day + days))) {
    days++;
  }
  return (first: first, days: days);
}

/// The khatmas that a goal of [goal] pages a day comes to, at least one.
int khatmasFor(double goal, int days) {
  final khatmas = (goal * days / kQuranPages).round();
  return khatmas < 1 ? 1 : khatmas;
}

/// The pages a day that read what is left of [total] in [days] days.
int pagesPerDay(int days, [int read = 0, int total = kQuranPages]) =>
    days <= 0 ? 0 : ((total - read).clamp(0, total) / days).ceil();

/// The pages logged on [quran] in the Ramadan that starts on [first].
int khatmaPagesRead(Habit quran, DateTime first, int days) {
  var read = 0.0;
  for (var i = 0; i < days; i++) {
    final day = DateTime(first.year, first.month, first.day + i);
    read += quran.getHabitDataValue(day) ?? 0;
  }
  return read.round();
}

Habit newTaraweehHabit() => Habit(
      name: kTaraweehName,
      color: kHabitColors[8],
      successValue: 1,
      criteria: Criteria.AT_LEAST,
      iconCodePoint: FlutterIslamicIcons.solidMosque.codePoint,
      ramadanPlan: kPlanTaraweeh,
    );

/// Adds taraweeh to Ramadan, or takes it out. Taking it out archives the
/// habit, so what was logged is kept.
Future<void> setTaraweeh(bool on) async {
  final dao = HabitDao();
  final own = (await dao.getAll())
      .where((habit) => habit.ramadanPlan == kPlanTaraweeh)
      .toList();
  if (on) {
    if (own.any((habit) => !habit.archived)) return;
    if (own.isEmpty) {
      await dao.addHabit(newTaraweehHabit());
    } else {
      await dao.updateHabit(own.first..archived = false);
    }
  } else {
    for (final habit in own.where((habit) => !habit.archived)) {
      await dao.updateHabit(habit..archived = true);
    }
  }
}

/// Sets the Quran habit's goal for the Ramadan of hijri year [year], or ends
/// it with 0. Setting one brings an archived habit back.
Future<void> setKhatmaGoal(int year, double pages) async {
  final dao = HabitDao();
  for (final habit in await dao.getAll()) {
    if (habit.name != kQuranName) continue;
    habit.ramadanGoals = {...?habit.ramadanGoals, '$year': pages};
    if (pages > 0) habit.archived = false;
    await dao.updateHabit(habit);
    return;
  }
}

const _remindersKey = 'RamadanReminders';

Future<bool> ramadanRemindersEnabled() async =>
    (await SharedPreferences.getInstance()).getBool(_remindersKey) ?? true;

Future<void> setRamadanRemindersEnabled(bool on) async =>
    (await SharedPreferences.getInstance()).setBool(_remindersKey, on);
