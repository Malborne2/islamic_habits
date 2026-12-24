import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:islamic_habits/utility/built_in_habits.dart';
import 'package:islamic_habits/utility/fasting.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:islamic_habits/utility/hijri_names.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

DateTime _hijri(int month, int day) =>
    HijriCalendar().hijriToGregorian(1448, month, day);

List<FastingReason> _why(DateTime date) =>
    fastingReasons(date, kFastingOptions);

void main() {
  tearDown(() => kHijriOffset = 0);

  test('the chosen fasts, and nothing on the days not for them', () {
    expect(_why(_hijri(1, 9)).first, FastingReason.tasua);
    expect(_why(_hijri(1, 10)).first, FastingReason.ashura);
    expect(_why(_hijri(12, 9)).first, FastingReason.arafah);
    for (final day in [13, 14, 15]) {
      expect(_why(_hijri(7, day)), contains(FastingReason.whiteDay));
    }
    // Ramadan, the Eids and the days after al-Adha.
    for (final date in [
      for (var day = 1; day <= 29; day++) _hijri(9, day),
      _hijri(10, 1),
      for (var day = 10; day <= 13; day++) _hijri(12, day),
    ]) {
      expect(_why(date), isEmpty, reason: '$date');
    }
    expect(fastingReasons(_hijri(1, 10), [kFastWhiteDays]), isEmpty);
  });

  test('the correction moves the dates but not the weekday', () {
    final date = _hijri(1, 10);
    kHijriOffset = -1;
    expect(_why(date).first, FastingReason.tasua);
    expect(hijriOf(date).wkDay, date.weekday);
    expect(formatHijri(hijriOf(date), 'd', 'en'), '9');
  });

  test('the habit only counts on its days, and survives a backup', () {
    final habit = newFastingHabit();
    final copy = Habit.fromMap(habit.toMap());
    expect(copy.fastingOptions, kFastingOptions);
    expect(copy.isHabitDay(_hijri(1, 10)), isTrue);
    expect(copy.isHabitDay(_hijri(10, 1)), isFalse);
  });

  test('reminders ring the evening before each fast', () {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Qatar'));
    final habit = newFastingHabit()..fastingOptions = [kFastTasuaAshura];
    final ashura = _hijri(1, 10);
    final from = tz.TZDateTime(
        tz.local, ashura.year, ashura.month, ashura.day - 10, 12);
    final reminders = NotificationService.fastingReminderOccurrences(habit, from,
        timeOn: (eve) => DateTime.utc(eve.year, eve.month, eve.day, 17));
    expect(reminders.map((r) => r.fastDay), [_hijri(1, 9), ashura]);
    for (final reminder in reminders) {
      expect(reminder.fastDay!.difference(reminder.date).inHours,
          inInclusiveRange(0, 24));
    }
  });
}
