import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/built_in_habits.dart';
import 'package:islamic_habits/components/buttonsList.dart';
import 'package:islamic_habits/components/habit_button.dart';
import 'package:islamic_habits/utility/habit.dart';

void main() {
  testWidgets('a "no" on a day off is neither red nor breaks the chain',
      (tester) async {
    // Monday, Wednesday (missed, a day off) and Thursday.
    final habit = Habit(
      name: 'Twice a week',
      color: Colors.teal,
      successValue: 1,
      criteria: Criteria.AT_LEAST,
      habitDays: HabitDays.DAYS_OF_WEEK,
      habitPeriod: [DateTime.monday, DateTime.thursday],
      habitData: {
        '2026-01-05': {'0': 1},
        '2026-01-07': {'0': 0},
        '2026-01-08': {'0': 1},
      },
    );
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ButtonsList(
                length: 7,
                startDate: DateTime(2026, 1, 5),
                startOfWeek: DateTime.monday,
                habit: habit,
                failColor: Colors.red,
                isHabitDetail: false))));

    final wednesday = tester
        .widgetList<HabitButton>(find.byType(HabitButton))
        .firstWhere((button) => button.day.day == 7);
    expect(wednesday.status, Status.NO_DATA);
    expect(wednesday.outlineOnly, isTrue);
    expect(habit.getMaximumStreak(), 2);
  });

  testWidgets('a missed white day breaks nothing and is marked',
      (tester) async {
    // In December 2026 the 22nd and 23rd are white days, a Tuesday and a
    // Wednesday; the 21st is a Monday and the 24th a Thursday.
    final habit = newFastingHabit()
      ..createdTime = DateTime(2026, 12, 21)
      ..habitData = {
        '2026-12-21': {'0': 1},
        '2026-12-24': {'0': 1},
      };
    expect(habit.isBonusDay(DateTime(2026, 12, 22)), isTrue);
    expect(habit.isBonusDay(DateTime(2026, 12, 24)), isFalse);
    expect(habit.isSpecialFast(DateTime(2026, 12, 24)), isTrue);
    expect(habit.countsOn(DateTime(2026, 12, 22)), isFalse);

    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ButtonsList(
                length: 7,
                startDate: DateTime(2026, 12, 21),
                startOfWeek: DateTime.monday,
                habit: habit,
                failColor: Colors.red,
                isHabitDetail: false))));

    final tuesday = tester
        .widgetList<HabitButton>(find.byType(HabitButton))
        .firstWhere((button) => button.day.day == 22);
    expect(tuesday.outlineOnly, isTrue);
    expect(find.byKey(const ValueKey('specialFast')), findsNWidgets(3));
  });
}
