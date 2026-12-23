import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
}

/// The user picked a theme.
class ThemeChanged extends ThemeEvent {
  final ThemeMode mode;

  const ThemeChanged({required this.mode});

  @override
  List<Object?> get props => [mode];
}

/// The stored choice was read at startup.
class ThemeLoaded extends ThemeEvent {
  final ThemeMode mode;

  const ThemeLoaded({required this.mode});

  @override
  List<Object?> get props => [mode];
}
