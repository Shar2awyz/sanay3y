import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local data source interface for caching the theme selection.
abstract class ThemeLocalDatasource {
  /// Caches the given [ThemeMode] locally.
  Future<void> cacheThemeMode(ThemeMode mode);

  /// Retrieves the cached [ThemeMode]. Defaults to [ThemeMode.system].
  ThemeMode getThemeMode();
}

/// SharedPreferences implementation of [ThemeLocalDatasource].
class ThemeLocalDatasourceImpl implements ThemeLocalDatasource {
  final SharedPreferences _sharedPreferences;
  static const String _themeModeKey = 'theme_mode_preference';

  ThemeLocalDatasourceImpl(this._sharedPreferences);

  @override
  Future<void> cacheThemeMode(ThemeMode mode) async {
    await _sharedPreferences.setString(_themeModeKey, mode.name);
  }

  @override
  ThemeMode getThemeMode() {
    final cachedValue = _sharedPreferences.getString(_themeModeKey);
    if (cachedValue == null) return ThemeMode.system;

    return ThemeMode.values.firstWhere(
      (mode) => mode.name == cachedValue,
      orElse: () => ThemeMode.system,
    );
  }
}
