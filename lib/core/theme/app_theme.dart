import 'package:flutter/material.dart';
import 'light_theme.dart';
import 'dark_theme.dart';

/// Centralized entry point for retrieving light and dark themes.
class AppTheme {
  const AppTheme._();

  /// The Material 3 Light Theme.
  static ThemeData get light => getLightTheme();

  /// The Material 3 Dark Theme.
  static ThemeData get dark => getDarkTheme();
}
