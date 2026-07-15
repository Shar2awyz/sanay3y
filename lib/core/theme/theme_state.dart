import 'package:flutter/material.dart';

/// Represents the state of the [ThemeCubit].
class ThemeState {
  /// The active theme mode.
  final ThemeMode themeMode;

  const ThemeState(this.themeMode);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThemeState &&
          runtimeType == other.runtimeType &&
          themeMode == other.themeMode;

  @override
  int get hashCode => themeMode.hashCode;
}
