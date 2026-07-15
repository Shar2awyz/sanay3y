import 'package:flutter/material.dart';

/// Repository interface for theme settings management.
abstract class ThemeRepository {
  /// Saves the active [ThemeMode].
  Future<void> saveThemeMode(ThemeMode mode);

  /// Retrieves the saved [ThemeMode].
  ThemeMode getThemeMode();
}
