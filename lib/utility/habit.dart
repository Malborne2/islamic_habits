import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:islamic_habits/components/habit_button.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/fasting.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/functions.dart';

class Habit {
  int? id;
  String name;
  String description;
  Color color;
  HabitType type;
  DateTime createdTime;
  Map<String, Map<String, double>> habitData;
  Criteria criteria;
  double successValue;
  int successTarget;
  static int startOfWeek = DateTime.friday;
  HabitDays habitDays;
  List<int>? habitPeriod;
  String numberUnit;

  // Optional icon chosen from flutter_islamic_icons. Stored as the glyph's
  // code point so the database stays independent of the package's constant
  // names; null keeps the original colored-dot look for older habits.
  int? iconCodePoint;

  // Archived habits keep all of their history but are hidden from Home,
  // the drawer's habit list, reminders, and statistics.
  bool archived;

  // Optional per-habit daily reminder. reminderMinutes is stored as minutes
  // since midnight (0..1439) so it survives backup/restore and stays
  // timezone-independent; it is only meaningful when reminderEnabled is
  // true. Both fields default to "off" for habits saved by older builds.
  bool reminderEnabled;
  int? reminderMinutes;

  // The azkar chapter this habit is ticked by, if any. Kept apart from the
  // name so renaming the habit does not break the link.
  String? azkarSet;

  // When set, the reminder follows this prayer (0 = Fajr) from day to day
  // instead of ringing at reminderMinutes.
  int? reminderAfterPrayer;

  // Set on the fasting habit only: which fasts it covers. Its days then come
  // from these rather than from habitDays.
  List<String>? fastingOptions;

  // Set on the habits of the Ramadan plan, which are there only in that month.
  String? ramadanPlan;

  // On the Quran habit: the pages a day that replace successValue in Ramadan,
  // by the hijri year they were set for. A year carries over to the ones after
  // it, 0 turns it off, and earlier years keep what they had.
  Map<String, double>? ramadanGoals;

  // Manual display order, set by "Reorder habits" on the All habits screen.
  // Null means "never reordered", in which case the habit keeps its original
  // creation (database key) order and sorts after explicitly ordered habits.
  int? sortOrder;

  Habit({
    required this.name,
    required this.color,
    this.habitPeriod,
    this.successTarget = 40,
    required this.successValue,
    this.type = HabitType.YES_NO,
    this.habitDays = HabitDays.EVERYDAY,
    required this.criteria,
    this.description = '',
    this.numberUnit = 'pages',
    this.iconCodePoint,
    this.archived = false,
    this.reminderEnabled = false,
    this.reminderMinutes,
    this.sortOrder,
    this.azkarSet,
    this.reminderAfterPrayer,
    this.fastingOptions,
    this.ramadanPlan,
    this.ramadanGoals,
    DateTime? createdTime,
    Map<String, Map<String, double>>? habitData,
  })  : createdTime = createdTime ?? DateTime.now(),
        habitData = habitData ?? {};

  bool get hasReminder => reminderEnabled && reminderMinutes != null;

  TimeOfDay? get reminderTime => reminderMinutes == null
      ? null
      : TimeOfDay(
          hour: reminderMinutes! ~/ 60,
          minute: reminderMinutes! % 60,
        );

  set reminderTime(TimeOfDay? time) {
    if (time == null) {
      reminderMinutes = null;
      reminderEnabled = false;
    } else {
      reminderMinutes = time.hour * 60 + time.minute;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'color': color.toARGB32(),
      'type': type.toString(),
      'createdTime': createdTime.millisecondsSinceEpoch,
      'dataKeys': habitData.keys.toList(),
      'habitTimeStamp': habitData.values.map((f) => f.keys.first).toList(),
      'habitData': habitData.values.map((f) => f.values.first).toList(),
      'criteria': criteria.toString(),
      'successValue': successValue,
      'successTarget': successTarget,
      'habitDays': habitDays.toString(),
      'habitPeriod': habitPeriod,
      'numberUnit': numberUnit,
      'iconCodePoint': iconCodePoint,
      'archived': archived,
      'reminderEnabled': reminderEnabled,
      'reminderMinutes': reminderMinutes,
      'sortOrder': sortOrder,
      'azkarSet': azkarSet,
      'reminderAfterPrayer': reminderAfterPrayer,
      'fastingOptions': fastingOptions,
      'ramadanPlan': ramadanPlan,
      'ramadanGoals': ramadanGoals,
    };
  }

  static Habit fromMap(Map<String, dynamic> map) {
    Map<String, Map<String, double>> habitData = {};
    if (map['dataKeys'] != null && (map['habitData'] as List).isNotEmpty) {
      final keys = map['dataKeys'] as List;
      final timestamps = map['habitTimeStamp'] as List;
      final values = map['habitData'] as List;
      for (int i = 0; i < keys.length; i++) {
        habitData[keys[i] as String] = {
          timestamps[i] as String: (values[i] as num).toDouble()
        };
      }
    }
    // startOfWeek is a global app preference (see SharedPreferencesHelper /
    // Settings), not per-habit data — it used to be stored on every habit
    // record and reassigned to this static field on every load, which meant
    // simply reloading the habit list (e.g. reopening "All habits") could
    // silently revert the user's current Settings choice back to whatever
    // value happened to be saved on an old habit record.

    return Habit(
      name: map['name'] as String,
      description: map['description'] as String,
      color: Color(map['color'] as int),
      type: HabitType.values.firstWhere((e) => e.toString() == map['type']),
      createdTime:
          DateTime.fromMillisecondsSinceEpoch(map['createdTime'] as int),
      habitData: habitData,
      criteria:
          Criteria.values.firstWhere((e) => e.toString() == map['criteria']),
      successValue: (map['successValue'] as num).toDouble(),
      successTarget: map['successTarget'] as int,
      habitDays:
          HabitDays.values.firstWhere((e) => e.toString() == map['habitDays']),
      habitPeriod: (map['habitPeriod'] as List?)?.cast<int>(),
      numberUnit: map['numberUnit'] as String? ?? 'pages',
      iconCodePoint: map['iconCodePoint'] as int?,
      archived: map['archived'] as bool? ?? false,
      reminderEnabled: (map['reminderEnabled'] as bool? ?? false) &&
          map['reminderMinutes'] != null,
      reminderMinutes: map['reminderMinutes'] as int?,
      sortOrder: map['sortOrder'] as int?,
      azkarSet: map['azkarSet'] as String?,
      reminderAfterPrayer: map['reminderAfterPrayer'] as int?,
      fastingOptions: (map['fastingOptions'] as List?)?.cast<String>(),
      ramadanPlan: map['ramadanPlan'] as String?,
      ramadanGoals: (map['ramadanGoals'] as Map?)?.map(
          (year, pages) => MapEntry(year as String, (pages as num).toDouble())),
    );
  }

  /// The Ramadan goal in force on [day], or null outside Ramadan and without
  /// one.
  double? ramadanGoalOn(DateTime day) {
    final goals = ramadanGoals;
    if (goals == null || goals.isEmpty) return null;
    final hijri = hijriOf(day);
    if (hijri.hMonth != 9) return null;
    int? latest;
    for (final year in goals.keys.map(int.parse)) {
      if (year <= hijri.hYear && (latest == null || year > latest)) {
        latest = year;
      }
    }
    final goal = latest == null ? null : goals['$latest'];
    return goal == null || goal <= 0 ? null : goal;
  }

  /// What [day] has to reach.
  double goalOn(DateTime day) => ramadanGoalOn(day) ?? successValue;

  Status getStatus(DateTime day) {
    if (!habitData.containsKey(DateFormat('yyyy-MM-dd').format(day))) {
      return Status.NO_DATA;
    } else {
      if (type == HabitType.YES_NO) {
        if (habitData[DateFormat('yyyy-MM-dd').format(day)]!.values.first == 1)
          return Status.SUCCESS;
        else
          return Status.FAIL;
      } else if (criteria == Criteria.EXACTLY &&
              habitData[DateFormat('yyyy-MM-dd').format(day)]!.values.first ==
                  goalOn(day) ||
          criteria == Criteria.AT_LEAST &&
              habitData[DateFormat('yyyy-MM-dd').format(day)]!.values.first >=
                  goalOn(day) ||
          criteria == Criteria.NOT_MORE_THAN &&
              habitData[DateFormat('yyyy-MM-dd').format(day)]!.values.first <=
                  goalOn(day))
        return Status.SUCCESS;
      else
        return Status.FAIL;
    }
  }

  double? getHabitDataValue(DateTime day) {
    if (!habitData.containsKey(DateFormat('yyyy-MM-dd').format(day)))
      return null;
    else
      return habitData[DateFormat('yyyy-MM-dd').format(day)]!.values.first;
  }

  bool hasData(DateTime day) {
    return habitData.containsKey(DateFormat('yyyy-MM-dd').format(day));
  }

  double? getSuccessPercentage(DateTime day) {
    if (!habitData.containsKey(DateFormat('yyyy-MM-dd').format(day)) ||
        type == HabitType.YES_NO)
      return null;
    else
      return 100 *
          habitData[DateFormat('yyyy-MM-dd').format(day)]!.values.first /
          goalOn(day);
  }

  DateTime _dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

  // Whether [day] counts as "not yet decided" because it is today's habit
  // day and no data has been logged for it yet.
  bool _isPendingToday(DateTime day) =>
      isToday(day) && getStatus(day) == Status.NO_DATA;

  // The earliest day stats should consider: normally the habit's creation
  // date, but if data was backfilled for an earlier day (e.g. right after
  // creating the habit), that day should still count toward the stats.
  DateTime _earliestTrackedDay() {
    DateTime earliest = _dateOnly(createdTime);
    for (final key in habitData.keys) {
      final date = DateFormat('yyyy-MM-dd').parse(key);
      if (date.isBefore(earliest)) earliest = date;
    }
    return earliest;
  }

  int getCurrentStreak() {
    int streak = 0;
    DateTime day = _dateOnly(DateTime.now());
    final earliestDay = _earliestTrackedDay();
    while (!day.isBefore(earliestDay)) {
      if (!countsOn(day)) {
        day = addDays(day, -1);
        continue;
      }
      if (getStatus(day) == Status.SUCCESS) {
        streak++;
      } else if (!_isPendingToday(day)) {
        break;
      }
      day = addDays(day, -1);
    }
    return streak;
  }

  int getMaximumStreak() {
    int maxStreak = 0;
    int current = 0;
    DateTime day = _earliestTrackedDay();
    final today = _dateOnly(DateTime.now());
    while (!day.isAfter(today)) {
      if (countsOn(day)) {
        if (getStatus(day) == Status.SUCCESS) {
          current++;
          if (current > maxStreak) maxStreak = current;
        } else if (!_isPendingToday(day)) {
          current = 0;
        }
      }
      day = addDays(day, 1);
    }
    return maxStreak;
  }

  // Percentage of habit days, since the habit was created, that were
  // completed successfully. Today is excluded while it has no data yet.
  double getOverallSuccessRate() {
    int total = 0;
    int success = 0;
    DateTime day = _earliestTrackedDay();
    final today = _dateOnly(DateTime.now());
    while (!day.isAfter(today)) {
      if (countsOn(day) && !_isPendingToday(day)) {
        total++;
        if (getStatus(day) == Status.SUCCESS) success++;
      }
      day = addDays(day, 1);
    }
    return total == 0 ? 0 : 100 * success / total;
  }

  // For NUMBER habits this is the average recorded value over the last
  // [days] days; for YES_NO habits it is the success rate over the same
  // period, both restricted to days on/after the habit's creation.
  double getAverageOverPeriod(int days) {
    final today = _dateOnly(DateTime.now());
    DateTime start = addDays(today, -(days - 1));
    final earliestDay = _earliestTrackedDay();
    if (start.isBefore(earliestDay)) start = earliestDay;

    if (type == HabitType.NUMBER) {
      double sum = 0;
      int count = 0;
      DateTime day = start;
      while (!day.isAfter(today)) {
        if (isHabitDay(day)) {
          final value = getHabitDataValue(day);
          if (value != null) {
            sum += value;
            count++;
          }
        }
        day = addDays(day, 1);
      }
      return count == 0 ? 0 : sum / count;
    } else {
      int total = 0;
      int success = 0;
      DateTime day = start;
      while (!day.isAfter(today)) {
        if (countsOn(day) && !_isPendingToday(day)) {
          total++;
          if (getStatus(day) == Status.SUCCESS) success++;
        }
        day = addDays(day, 1);
      }
      return total == 0 ? 0 : 100 * success / total;
    }
  }

  void setHabitDataValue(DateTime day, double? value) {
    final key = DateFormat('yyyy-MM-dd').format(day);
    if (value == null) {
      habitData.remove(key);
    } else if (habitData.containsKey(key)) {
      habitData[key]![habitData[key]!.keys.first] = value;
    } else {
      habitData[key] = {
        DateTime.now().millisecondsSinceEpoch.toString(): value
      };
    }
    HabitDao().updateHabit(this);
    if (key == DateFormat('yyyy-MM-dd').format(DateTime.now())) {
      NotificationService.onTodayLogged(this);
    }
  }

  /// A fast that is there to take or leave: a white day, Arafah, Tasu'a or
  /// Ashura that is not also a Monday or Thursday. Missing it breaks nothing.
  bool isBonusDay(DateTime day) {
    final fasts = fastingOptions;
    if (fasts == null) return false;
    final reasons = fastingReasons(day, fasts);
    return reasons.isNotEmpty &&
        !reasons.contains(FastingReason.monday) &&
        !reasons.contains(FastingReason.thursday);
  }

  /// Whether [day] is marked in the calendar as a special day of fasting.
  bool isSpecialFast(DateTime day) {
    final fasts = fastingOptions;
    if (fasts == null) return false;
    return fastingReasons(day, fasts).any((reason) =>
        reason != FastingReason.monday && reason != FastingReason.thursday);
  }

  /// Whether [day] goes into streaks and rates: every day of the habit, but a
  /// bonus day only once it has been done.
  bool countsOn(DateTime day) =>
      isHabitDay(day) &&
      (!isBonusDay(day) || getStatus(day) == Status.SUCCESS);

  bool isHabitDay(DateTime today) {
    // A khatma is read every day of the month.
    if (ramadanGoalOn(today) != null) return true;

    if (ramadanPlan != null) return hijriOf(today).hMonth == 9;

    final fasts = fastingOptions;
    if (fasts != null) return fastingReasons(today, fasts).isNotEmpty;

    switch (habitDays) {
      case HabitDays.EVERYDAY:
        return true;

      case HabitDays.DAYS_OF_WEEK:
        if (habitPeriod != null && habitPeriod!.contains(today.weekday))
          return true;
        return false;

      case HabitDays.REPEATING:
        if (habitPeriod != null &&
            today.difference(createdTime).inDays % habitPeriod!.first == 0)
          return true;
        return false;

      // Any day may be logged; success is a weekly count rather than a
      // fixed calendar day, so every day counts as a habit day here.
      case HabitDays.TIMES_PER_WEEK:
        return true;
    }
  }
}

enum HabitType {
  YES_NO,
  NUMBER,
}

enum Criteria {
  AT_LEAST,
  EXACTLY,
  NOT_MORE_THAN,
}

enum HabitDays {
  EVERYDAY,
  DAYS_OF_WEEK,
  REPEATING,
  TIMES_PER_WEEK,
}
