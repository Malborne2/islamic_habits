import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('follows the system until the user chooses', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = ThemeBloc();
    await pumpEventQueue();

    expect(bloc.state.mode, ThemeMode.system);
    // Loading must not store a choice on the user's behalf.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('Theme'), isNull);
  });

  test('keeps a choice made before, and stores a new one', () async {
    SharedPreferences.setMockInitialValues({'Theme': 'PurpleDark'});
    final bloc = ThemeBloc();
    await pumpEventQueue();
    expect(bloc.state.mode, ThemeMode.dark);

    bloc.add(const ThemeChanged(mode: ThemeMode.system));
    await pumpEventQueue();
    final prefs = await SharedPreferences.getInstance();
    expect(themeModeFromSaved(prefs.getString('Theme')), ThemeMode.system);
  });
}
