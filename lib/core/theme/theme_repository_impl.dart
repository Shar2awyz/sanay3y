import 'package:flutter/material.dart';
import 'theme_repository.dart';
import 'theme_local_datasource.dart';

/// Implementation of [ThemeRepository] that delegates operations to [ThemeLocalDatasource].
class ThemeRepositoryImpl implements ThemeRepository {
  final ThemeLocalDatasource _localDatasource;

  ThemeRepositoryImpl(this._localDatasource);

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    return _localDatasource.cacheThemeMode(mode);
  }

  @override
  ThemeMode getThemeMode() {
    return _localDatasource.getThemeMode();
  }
}
