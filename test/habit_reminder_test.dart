import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Europe/Helsinki'));

  // A Wednesday morning, before the 20:00 reminder.
  tz.TZDateTime now() => tz.TZDateTime(tz.local, 2026, 12, 23, 9);

  Habit habit(HabitDays days, [List<int>? period]) => Habit(
        name: 'Test',
        color: Colors.green,
        successValue: 1,
        criteria: Criteria.AT_LEAST,
        habitDays: days,
        habitPeriod: period,
      )..createdTime = DateTime(2026, 12, 23);

  List<HabitReminderOccurrence> slots(Habit h, {required bool done}) =>
      NotificationService.habitReminderOccurrences(h, now(), 20, 0,
          doneToday: done);

  List<int> days(List<HabitReminderOccurrence> o) =>
      [for (final s in o) s.date.day];

  test('a daily habit rings today until it is done', () {
    final open = slots(habit(HabitDays.EVERYDAY), done: false);
    expect(open, hasLength(7));
    expect(days(open), contains(23));

    final done = slots(habit(HabitDays.EVERYDAY), done: true);
    expect(done, hasLength(7));
    expect(days(done), isNot(contains(23)));
    // Today's weekday comes back next week, as a single alarm.
    final wednesday = done.singleWhere((s) => s.date.day == 30);
    expect(wednesday.repeat, isNull);
    expect(done.where((s) => s.repeat != null), hasLength(6));
  });

  test('a weekday habit skips only today', () {
    final h = habit(
        HabitDays.DAYS_OF_WEEK, [DateTime.wednesday, DateTime.friday]);
    expect(days(slots(h, done: false)), [23, 25]);
    expect(days(slots(h, done: true)), [30, 25]);
  });

  test('an interval habit starts from its next turn once done', () {
    final h = habit(HabitDays.REPEATING, [3]);
    expect(slots(h, done: false).first.date.day, 23);
    expect(slots(h, done: true).first.date.day, 26);
  });
}
