import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'theme_repository.dart';
import 'theme_state.dart';

/// Cubit responsible for managing the active [ThemeMode] and persisting choices.
class ThemeCubit extends Cubit<ThemeState> {
  final ThemeRepository _themeRepository;

  ThemeCubit(this._themeRepository)
      : super(ThemeState(_themeRepository.getThemeMode()));

  /// Updates the application theme mode and caches it.
  Future<void> setThemeMode(ThemeMode mode) async {
    await _themeRepository.saveThemeMode(mode);
    emit(ThemeState(mode));
  }

  /// Convenience utility to toggle the theme between Light and Dark modes.
  void toggleTheme() {
    if (state.themeMode == ThemeMode.light) {
      setThemeMode(ThemeMode.dark);
    } else {
      setThemeMode(ThemeMode.light);
    }
  }
}
