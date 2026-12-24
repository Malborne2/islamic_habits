import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:islamic_habits/utility/azkar_habits.dart';
import 'package:islamic_habits/utility/constants.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/fasting.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:islamic_habits/utility/ramadan.dart';

const kQuranName = 'Reciting the Quran';
const kFastingName = 'Fasting';

/// The five prayers and the Quran, in the order they are listed. The app knows
/// them by name, so they cannot be renamed.
final _namedHabits = [
  for (final prayer in kPrayersNames) '$prayer Prayer',
  kQuranName,
];

bool hasFixedName(Habit habit) => _namedHabits.contains(habit.name);

/// A habit everyone gets. These can be archived but not deleted.
bool isBuiltIn(Habit habit) =>
    hasFixedName(habit) ||
    habit.fastingOptions != null ||
    kDefaultAzkarSets.contains(habit.azkarSet);

Habit newFastingHabit() => Habit(
      name: kFastingName,
      color: kHabitColors[11],
      successValue: 1,
      criteria: Criteria.AT_LEAST,
      iconCodePoint: FlutterIslamicIcons.solidIftar.codePoint,
      fastingOptions: List.of(kFastingOptions),
      // The evening before, so that there is time to plan suhoor.
      reminderEnabled: true,
      reminderAfterPrayer: 4,
      reminderMinutes: 21 * 60,
    );

/// Gives back their names to built-in habits that were renamed while that was
/// still possible. They are recognised by their place among the six habits
/// that were created together when the app was first opened.
Future<void> _restoreNames(HabitDao dao) async {
  final habits = await dao.getAll();
  final byId = {for (final habit in habits) habit.id!: habit};
  // Any of the six that still has its name shows where the others are.
  final anchors = habits.where(hasFixedName).toList()
    ..sort((a, b) => a.id!.compareTo(b.id!));
  if (anchors.isEmpty) return;
  final anchor = anchors.first;
  final first = anchor.id! - _namedHabits.indexOf(anchor.name);

  for (var i = 0; i < _namedHabits.length; i++) {
    final name = _namedHabits[i];
    final habit = byId[first + i];
    if (habit == null ||
        habit.name == name ||
        hasFixedName(habit) ||
        habit.azkarSet != null ||
        habit.type !=
            (i < kPrayersNames.length ? HabitType.YES_NO : HabitType.NUMBER) ||
        habit.createdTime.difference(anchor.createdTime).abs() >
            const Duration(seconds: 5)) {
      continue;
    }
    // An app version in between may have added a second one under the right
    // name: keep the older habit, with the days logged on either.
    for (final copy in habits.where((other) => other.name == name)) {
      for (final day in copy.habitData.entries) {
        habit.habitData.putIfAbsent(day.key, () => day.value);
      }
      await dao.remove(copy);
    }
    habit.name = name;
    await dao.updateHabit(habit);
  }
}

/// An early Ramadan plan made the khatma a habit of its own. Its pages and
/// goal belong on the Quran habit.
Future<void> _foldOldKhatma(HabitDao dao) async {
  final habits = await dao.getAll();
  for (final khatma in habits.where((h) => h.ramadanPlan == 'khatma')) {
    for (final quran in habits.where((h) => h.name == kQuranName)) {
      for (final day in khatma.habitData.entries) {
        quran.habitData.putIfAbsent(day.key, () => day.value);
      }
      if (!khatma.archived && (quran.ramadanGoals?.isEmpty ?? true)) {
        final year = hijriOf(ramadanFrom(DateTime.now()).first).hYear;
        quran.ramadanGoals = {'$year': khatma.successValue};
      }
      await dao.updateHabit(quran);
      await dao.remove(khatma);
    }
  }
}

/// Adds every built-in habit that is missing: on a new install, after an
/// update and after restoring an older backup.
Future<void> ensureBuiltInHabits() async {
  final dao = HabitDao();
  await _restoreNames(dao);
  await _foldOldKhatma(dao);
  final habits = await dao.getAll();
  final names = {for (final habit in habits) habit.name};

  for (var i = 0; i < _namedHabits.length; i++) {
    final name = _namedHabits[i];
    if (names.contains(name)) continue;
    final prayer = i < kPrayersNames.length;
    await dao.addHabit(Habit(
        name: name,
        color: kHabitColors[i % kHabitColors.length],
        habitData: {},
        successValue: prayer ? 1 : 5,
        criteria: Criteria.AT_LEAST,
        type: prayer ? HabitType.YES_NO : HabitType.NUMBER));
  }
  await addAzkarHabits(kDefaultAzkarSets);
  if (!habits.any((habit) => habit.fastingOptions != null)) {
    await dao.addHabit(newFastingHabit());
  }
}
