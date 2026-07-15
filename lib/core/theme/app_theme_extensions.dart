import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_spacing.dart';
import 'app_radius.dart';
import 'app_duration.dart';
import 'app_shadows.dart';

/// Extension on [BuildContext] to simplify syntax for retrieving
/// custom theme parameters from the current [ThemeData].
///
/// Enables calling:
/// - `context.colors.primary`
/// - `context.textStyles.bodyMedium`
/// - `context.spacing.md`
/// - `context.radius.large`
/// - `context.durations.normal`
/// - `context.shadows.medium`
extension AppThemeBuildContextExtension on BuildContext {
  /// Quick reference to [ThemeData] of the context.
  ThemeData get theme => Theme.of(this);

  /// Retrieves the active [AppColors] theme extension.
  AppColors get colors => theme.extension<AppColors>()!;

  /// Retrieves the active [AppTextStyles] theme extension.
  AppTextStyles get textStyles => theme.extension<AppTextStyles>()!;

  /// Retrieves the active [AppSpacing] theme extension.
  AppSpacing get spacing => theme.extension<AppSpacing>()!;

  /// Retrieves the active [AppRadius] theme extension.
  AppRadius get radius => theme.extension<AppRadius>()!;

  /// Retrieves the active [AppDuration] theme extension.
  AppDuration get durations => theme.extension<AppDuration>()!;

  /// Retrieves the active [AppShadows] theme extension.
  AppShadows get shadows => theme.extension<AppShadows>()!;
}
