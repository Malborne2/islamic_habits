import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/azkar_habits.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Qatar'));
  });

  test('the link to the book and the prayer survives storage', () {
    final habit = newAzkarHabit('evening')..name = 'renamed';
    final restored = Habit.fromMap(habit.toMap());

    expect(restored.azkarSet, 'evening');
    expect(restored.reminderAfterPrayer, 2);
    expect(restored.hasReminder, isTrue);
  });

  test('bedtime has no reminder', () {
    expect(newAzkarHabit('sleep').hasReminder, isFalse);
  });

  test('a prayer reminder moves with the prayer and skips a finished day', () {
    final habit = newAzkarHabit('morning');
    final now = tz.TZDateTime(tz.local, 2026, 12, 24, 3);
    DateTime timeOn(DateTime date) =>
        tz.TZDateTime(tz.local, date.year, date.month, date.day, 5, date.day);

    final open = NotificationService.prayerReminderOccurrences(habit, now,
        timeOn: timeOn, doneToday: false);
    expect(open.first.date.day, 24);
    expect(open[1].date.minute, 25);
    expect(open, hasLength(30));
    expect(open.every((o) => o.repeat == null), isTrue);

    final done = NotificationService.prayerReminderOccurrences(habit, now,
        timeOn: timeOn, doneToday: true);
    expect(done.first.date.day, 25);
  });
}
