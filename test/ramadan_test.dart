import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/components/habit_button.dart' show Status;
import 'package:hijri/hijri_calendar.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/ramadan.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

DateTime _hijri(int year, int month, int day) =>
    HijriCalendar().hijriToGregorian(year, month, day);

void main() {
  final first = _hijri(1448, 9, 1);
  final eid = _hijri(1448, 10, 1);

  test('finds the coming Ramadan, or the one under way', () {
    final before = ramadanFrom(_hijri(1448, 7, 10));
    expect(before.first, first);
    expect(before.days, anyOf(29, 30));
    expect(ramadanFrom(_hijri(1448, 9, 20)).first, first);
    expect(ramadanFrom(eid).first, _hijri(1449, 9, 1));
  });

  test('taraweeh is there only in Ramadan, and survives a backup', () {
    final habit = Habit.fromMap(newTaraweehHabit().toMap());
    expect(habit.ramadanPlan, kPlanTaraweeh);
    expect(habit.isHabitDay(first), isTrue);
    expect(habit.isHabitDay(eid), isFalse);
    expect(habit.isHabitDay(DateTime(first.year, first.month, first.day - 1)),
        isFalse);
  });

  Habit quran() => Habit(
      name: 'Reciting the Quran',
      color: const Color(0xFF27AE60),
      type: HabitType.NUMBER,
      successValue: 5,
      criteria: Criteria.AT_LEAST);

  String key(DateTime day) =>
      '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';

  test('a khatma raises the Quran goal for Ramadan and no other day', () {
    final habit = Habit.fromMap((quran()..ramadanGoals = {'1448': 21}).toMap());
    habit.habitData[key(first)] = {'0': 10};
    habit.habitData[key(eid)] = {'0': 10};
    expect(habit.goalOn(first), 21);
    expect(habit.getStatus(first), Status.FAIL);
    expect(habit.goalOn(eid), 5);
    expect(habit.getStatus(eid), Status.SUCCESS);
    // It carries over, and turning it off later leaves this year as it was.
    final next = _hijri(1449, 9, 3);
    expect(habit.goalOn(next), 21);
    habit.ramadanGoals!['1449'] = 0;
    expect(habit.goalOn(next), 5);
    expect(habit.goalOn(first), 21);
  });

  test('counts the pages of this Ramadan, for one khatma or more', () {
    expect(pagesPerDay(30), 21);
    expect(pagesPerDay(10, 404), 20);
    expect(pagesPerDay(5, 700), 0);
    expect(khatmasFor(21, 30), 1);
    expect(khatmasFor(42, 29), 2);
    expect(khatmasFor(5, 30), 1);
    final habit = quran();
    habit.habitData[key(first)] = {'0': 25};
    habit.habitData[key(eid)] = {'0': 9};
    expect(khatmaPagesRead(habit, first, ramadanFrom(first).days), 25);
  });

  test('reminds a week before and on the eve', () {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    List<({tz.TZDateTime date, bool eve, DateTime first})> at(DateTime now) =>
        NotificationService.ramadanReminders(
            tz.TZDateTime.from(now, tz.local),
            timeOn: (date) => DateTime.utc(date.year, date.month, date.day, 20));

    final early = at(_hijri(1448, 6, 1));
    expect(early.map((r) => r.eve), [false, true]);
    expect(early.every((r) => r.first == first), isTrue);
    expect(early.last.date.day,
        DateTime(first.year, first.month, first.day - 1).day);
    expect(at(_hijri(1448, 8, 27)).map((r) => r.eve), [true]);
    // Under way: the next ones are for the year after.
    expect(at(_hijri(1448, 9, 5)).first.first, _hijri(1449, 9, 1));
  });
}
