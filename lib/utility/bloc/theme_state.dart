import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ThemeState extends Equatable {
  final ThemeMode mode;

  const ThemeState({required this.mode});

  @override
  List<Object?> get props => [mode];
}
