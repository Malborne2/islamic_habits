import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:islamic_habits/utility/shared_prefrences_helper.dart';
import 'bloc.dart';

// What is stored for each choice. The light and dark names date from the first
// themes and are kept so existing installs keep the choice they made.
const _keys = {
  ThemeMode.system: 'System',
  ThemeMode.light: 'PurpleLight',
  ThemeMode.dark: 'PurpleDark',
};

/// Nothing stored means the user never chose, so the phone's setting decides.
ThemeMode themeModeFromSaved(String? saved) => switch (saved) {
      'PurpleLight' => ThemeMode.light,
      'PurpleDark' || 'DarkNormal' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(const ThemeState(mode: ThemeMode.system)) {
    on<ThemeChanged>((event, emit) {
      SharedPreferencesHelper.setAppTheme(_keys[event.mode]!);
      emit(ThemeState(mode: event.mode));
    });
    on<ThemeLoaded>((event, emit) => emit(ThemeState(mode: event.mode)));
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    final saved = await SharedPreferencesHelper.getAppTheme();
    add(ThemeLoaded(mode: themeModeFromSaved(saved)));
  }
}
