import 'package:flutter/material.dart';
import 'dark_colors.dart';
import 'app_text_styles.dart';
import 'app_spacing.dart';
import 'app_radius.dart';
import 'app_duration.dart';
import 'app_shadows.dart';
import 'app_dimensions.dart';

/// Builder for the dark theme configuration.
ThemeData getDarkTheme() {
  const colors = DarkColors();
  final textStyles = AppTextStyles.generate(
    textPrimaryColor: colors.textPrimary,
    textSecondaryColor: colors.textSecondary,
  );
  final spacing = AppSpacing.standard();
  final radius = AppRadius.standard();
  final durations = AppDuration.standard();
  final shadows = AppShadows.dark();

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: colors.primary,
      secondary: colors.secondary,
      error: colors.error,
      surface: colors.surface,
      onSurface: colors.textPrimary,
    ),
    scaffoldBackgroundColor: colors.background,
    dividerColor: colors.divider,

    // Custom theme extensions registration
    extensions: [
      colors,
      textStyles,
      spacing,
      radius,
      durations,
      shadows,
    ],

    // AppBar configuration
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: textStyles.titleLarge.copyWith(color: colors.textPrimary),
      iconTheme: IconThemeData(color: colors.textPrimary),
    ),

    // Card styling
    cardTheme: CardThemeData(
      color: colors.card,
      elevation: AppDimensions.elevationLow,
      shape: RoundedRectangleBorder(borderRadius: radius.medium),
      margin: EdgeInsets.zero,
    ),

    // Buttons styling
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: colors.background, // Text color on dark theme primary button
        backgroundColor: colors.primary,
        elevation: AppDimensions.elevationLow,
        minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
        shape: RoundedRectangleBorder(borderRadius: radius.medium),
        textStyle: textStyles.labelLarge,
        padding: EdgeInsets.symmetric(horizontal: spacing.md),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.primary),
        minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
        shape: RoundedRectangleBorder(borderRadius: radius.medium),
        textStyle: textStyles.labelLarge,
        padding: EdgeInsets.symmetric(horizontal: spacing.md),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        shape: RoundedRectangleBorder(borderRadius: radius.medium),
        textStyle: textStyles.labelLarge,
        padding: EdgeInsets.symmetric(horizontal: spacing.md),
      ),
    ),

    // Floating Action Button
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary, // Using primary in dark mode for pop
      foregroundColor: colors.background,
      elevation: AppDimensions.elevationMedium,
      shape: RoundedRectangleBorder(borderRadius: radius.large),
    ),

    // Navigation Bar
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.primary.withValues(alpha: 0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textStyles.labelMedium.copyWith(color: colors.primary, fontWeight: FontWeight.bold);
        }
        return textStyles.labelMedium.copyWith(color: colors.textSecondary);
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: colors.primary);
        }
        return IconThemeData(color: colors.textSecondary);
      }),
    ),

    // Inputs (TextField decoration)
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.card,
      contentPadding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
      hintStyle: textStyles.bodyMedium.copyWith(color: colors.hint),
      labelStyle: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
      errorStyle: textStyles.labelMedium.copyWith(color: colors.error),
      border: OutlineInputBorder(
        borderRadius: radius.medium,
        borderSide: BorderSide(color: colors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius.medium,
        borderSide: BorderSide(color: colors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius.medium,
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius.medium,
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius.medium,
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius.medium,
        borderSide: BorderSide(color: colors.disabled.withValues(alpha: 0.3)),
      ),
    ),

    // Checkbox Theme
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        if (states.contains(WidgetState.disabled)) return colors.disabled;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(colors.background),
      shape: RoundedRectangleBorder(borderRadius: radius.small),
    ),

    // Switch Theme
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.background;
        if (states.contains(WidgetState.disabled)) return colors.disabled;
        return colors.textSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        if (states.contains(WidgetState.disabled)) return colors.disabled.withValues(alpha: 0.12);
        return colors.divider;
      }),
    ),

    // Radio Theme
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        if (states.contains(WidgetState.disabled)) return colors.disabled;
        return colors.textSecondary;
      }),
    ),

    // Progress Indicator Theme
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.divider,
    ),

    // Bottom Sheet Theme
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: AppDimensions.elevationHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: radius.large.topLeft),
      ),
      showDragHandle: true,
    ),

    // Dialog Theme
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: AppDimensions.elevationHigh,
      shape: RoundedRectangleBorder(borderRadius: radius.large),
      titleTextStyle: textStyles.titleLarge.copyWith(color: colors.textPrimary),
      contentTextStyle: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
    ),

    // SnackBar Theme
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.surface,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius.medium),
      contentTextStyle: textStyles.bodyMedium.copyWith(color: colors.textPrimary),
    ),
  );
}
