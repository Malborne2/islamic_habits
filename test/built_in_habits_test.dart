import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/ramadan.dart';
import 'package:islamic_habits/utility/azkar_habits.dart';
import 'package:islamic_habits/utility/built_in_habits.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:shared_preferences/shared_preferences.dart';

Habit _named(String name, {Map<String, Map<String, double>>? data}) => Habit(
    name: name,
    color: Colors.red,
    habitData: data ?? {},
    successValue: 1,
    criteria: Criteria.AT_LEAST);

void main() {
  final dao = HabitDao();

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('habits');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => dir.path);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await dao.clear();
  });

  Future<Habit> byName(String name) async =>
      (await dao.getAll()).firstWhere((h) => h.name == name);

  test('missing habits are added, and built-in ones can only be archived',
      () async {
    // What an old backup holds: one prayer and the user's own habit.
    await dao.addHabit(_named('Al Fajir Prayer'));
    // Added later than the first launch, so not taken for a renamed prayer.
    await dao.addHabit(_named('Running')
      ..createdTime = DateTime.now().add(const Duration(days: 1)));
    await ensureBuiltInHabits();
    final all = await dao.getAll();
    expect(all, hasLength(10));
    expect(all.where((h) => !isBuiltIn(h)).map((h) => h.name), ['Running']);

    for (final habit in all) {
      await dao.deleteHabit(habit);
    }
    expect((await dao.getAll()).map((h) => h.name),
        isNot(contains('Running')));
    expect(await dao.getAll(), hasLength(9));

    await dao.updateHabit((await byName('Morning Azkar'))..archived = true);
    await ensureBuiltInHabits();
    expect(await dao.getAll(), hasLength(9));
    expect(await hasAzkarHabit('morning'), isFalse);

    // The button in the book brings the archived one back.
    final restored = await useAzkarHabit('morning');
    expect(restored.single.archived, isFalse);
    expect(await hasAzkarHabit('morning'), isTrue);
    expect(await dao.getAll(), hasLength(9));
  });

  test('a renamed Quran habit gets its name and keeps its days', () async {
    await ensureBuiltInHabits();
    final quran = await byName('Reciting the Quran');
    await dao.updateHabit(quran
      ..name = 'Wird'
      ..habitData = {
        '2026-12-01': {'0': 5}
      });
    // An earlier version then added another under the built-in name.
    await dao.addHabit(_named('Reciting the Quran', data: {
      '2026-12-02': {'0': 7}
    }));

    await ensureBuiltInHabits();
    final all = await dao.getAll();
    expect(all.map((h) => h.name), isNot(contains('Wird')));
    final back = all.singleWhere((h) => h.name == 'Reciting the Quran');
    expect(back.id, quran.id);
    expect(back.habitData.keys, containsAll(['2026-12-01', '2026-12-02']));
  });

  test('the old khatma habit goes into the Quran habit', () async {
    await ensureBuiltInHabits();
    await dao.addHabit(_named('Ramadan Khatma', data: {
      '2027-02-10': {'0': 30}
    })
      ..ramadanPlan = 'khatma'
      ..successValue = 42);
    await ensureBuiltInHabits();
    final all = await dao.getAll();
    expect(all.where((h) => h.ramadanPlan == 'khatma'), isEmpty);
    final quran = await byName('Reciting the Quran');
    expect(quran.getHabitDataValue(DateTime(2027, 2, 10)), 30);
    expect(quran.ramadanGoalOn(DateTime(2027, 2, 10)), 42);
  });

  test('taraweeh is listed only in Ramadan', () async {
    await dao.addHabit(newTaraweehHabit());
    expect((await dao.getUnarchived()), hasLength(1));
    expect(await dao.getActive(), hasLength(isRamadan(DateTime.now()) ? 1 : 0));
  });
}
