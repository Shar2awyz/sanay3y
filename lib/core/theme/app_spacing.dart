import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// A [ThemeExtension] defining the design system's spacing tokens.
///
/// This provides standard gutter, padding, and layout spacing values via `context.spacing`.
class AppSpacing extends ThemeExtension<AppSpacing> {
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;

  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
  });

  /// Factory constructor providing the default design system spacing scale (based on an 8dp grid).
  factory AppSpacing.standard() {
    return const AppSpacing(
      xs: 4.0,   // Extra Small (e.g. tight elements)
      sm: 8.0,   // Small (e.g. text items in lists)
      md: 16.0,  // Medium (standard padding/gaps)
      lg: 24.0,  // Large (layout boundaries)
      xl: 32.0,  // Extra Large (large visual separation)
      xxl: 48.0, // Double Extra Large (section headers)
    );
  }

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: ui.lerpDouble(xs, other.xs, t)!,
      sm: ui.lerpDouble(sm, other.sm, t)!,
      md: ui.lerpDouble(md, other.md, t)!,
      lg: ui.lerpDouble(lg, other.lg, t)!,
      xl: ui.lerpDouble(xl, other.xl, t)!,
      xxl: ui.lerpDouble(xxl, other.xxl, t)!,
    );
  }
}
