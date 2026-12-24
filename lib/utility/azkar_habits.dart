import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:islamic_habits/components/habit_button.dart';
import 'package:islamic_habits/utility/constants.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/notification_service.dart';

/// The azkar sets that can be daily habits, by chapter id. [prayer] is the
/// prayer (0 = Fajr) the reminder follows; bedtime has none.
const kAzkarHabits = <String, ({String name, int? prayer, int color})>{
  'morning': (name: 'Morning Azkar', prayer: 0, color: 6),
  'evening': (name: 'Evening Azkar', prayer: 2, color: 7),
  'sleep': (name: 'Sleep Azkar', prayer: null, color: 8),
};

/// The sets everyone gets as habits.
const kDefaultAzkarSets = ['morning', 'evening'];

Habit newAzkarHabit(String set) {
  final spec = kAzkarHabits[set]!;
  return Habit(
    name: spec.name,
    color: kHabitColors[spec.color % kHabitColors.length],
    successValue: 1,
    criteria: Criteria.AT_LEAST,
    iconCodePoint: FlutterIslamicIcons.solidTasbihHand.codePoint,
    azkarSet: set,
    reminderAfterPrayer: spec.prayer,
    reminderEnabled: spec.prayer != null,
    // The real time is worked out each day; this is what is shown if the
    // link to the prayer is ever lost.
    reminderMinutes:
        spec.prayer == null ? null : (spec.prayer == 0 ? 6 : 16) * 60,
  );
}

/// Adds the habits for [sets] that don't exist yet, archived ones included.
Future<List<Habit>> addAzkarHabits(Iterable<String> sets) async {
  final dao = HabitDao();
  final existing = {for (final habit in await dao.getAll()) habit.azkarSet};
  final added = <Habit>[];
  for (final set in sets.where((set) => !existing.contains(set))) {
    final habit = newAzkarHabit(set);
    await dao.addHabit(habit);
    added.add(habit);
  }
  return added;
}

/// Whether [set] has a habit that is in use, not archived.
Future<bool> hasAzkarHabit(String set) async =>
    (await HabitDao().getActive()).any((habit) => habit.azkarSet == set);

/// Brings back the archived habit for [set], or makes one. Returns it.
Future<List<Habit>> useAzkarHabit(String set) async {
  final dao = HabitDao();
  for (final habit in await dao.getArchived()) {
    if (habit.azkarSet != set) continue;
    habit.archived = false;
    await dao.updateHabit(habit);
    return [habit];
  }
  return addAzkarHabits([set]);
}

/// Ticks today's habit for [set], if there is one. [shown] are habit objects
/// already on screen, which are brought up to date too.
Future<void> completeAzkarHabit(String set, List<Habit> shown,
    {DateTime? now}) async {
  final day = now ?? DateTime.now();
  var changed = false;
  for (final habit in await HabitDao().getActive()) {
    if (habit.azkarSet != set || habit.getStatus(day) == Status.SUCCESS) {
      continue;
    }
    habit.setHabitDataValue(day, habit.successValue);
    for (final other in shown.where((other) => other.id == habit.id)) {
      other.habitData = habit.habitData;
    }
    changed = true;
  }
  if (changed) NotificationService.habitDataRevision.value++;
}
