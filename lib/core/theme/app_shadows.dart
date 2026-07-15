import 'package:flutter/material.dart';

/// A [ThemeExtension] defining the design system's shadows.
///
/// Provides different shadow strengths (`low`, `medium`, `high`) adapted to light/dark themes,
/// accessible via `context.shadows`.
class AppShadows extends ThemeExtension<AppShadows> {
  final BoxShadow low;
  final BoxShadow medium;
  final BoxShadow high;

  const AppShadows({
    required this.low,
    required this.medium,
    required this.high,
  });

  /// Factory constructor for light mode shadows (soft, subtle).
  factory AppShadows.light() {
    return const AppShadows(
      low: BoxShadow(
        color: Color(0x0F0F172A), // Slate 900 at ~6% opacity
        offset: Offset(0, 1),
        blurRadius: 3,
        spreadRadius: 0,
      ),
      medium: BoxShadow(
        color: Color(0x1F0F172A), // Slate 900 at ~12% opacity
        offset: Offset(0, 4),
        blurRadius: 6,
        spreadRadius: -1,
      ),
      high: BoxShadow(
        color: Color(0x2F0F172A), // Slate 900 at ~18% opacity
        offset: Offset(0, 10),
        blurRadius: 15,
        spreadRadius: -3,
      ),
    );
  }

  /// Factory constructor for dark mode shadows (denser, darker to show on dark backgrounds).
  factory AppShadows.dark() {
    return const AppShadows(
      low: BoxShadow(
        color: Color(0x3D000000), // Pure Black at ~24% opacity
        offset: Offset(0, 1),
        blurRadius: 3,
        spreadRadius: 0,
      ),
      medium: BoxShadow(
        color: Color(0x5C000000), // Pure Black at ~36% opacity
        offset: Offset(0, 4),
        blurRadius: 6,
        spreadRadius: -1,
      ),
      high: BoxShadow(
        color: Color(0x7A000000), // Pure Black at ~48% opacity
        offset: Offset(0, 10),
        blurRadius: 15,
        spreadRadius: -3,
      ),
    );
  }

  @override
  AppShadows copyWith({
    BoxShadow? low,
    BoxShadow? medium,
    BoxShadow? high,
  }) {
    return AppShadows(
      low: low ?? this.low,
      medium: medium ?? this.medium,
      high: high ?? this.high,
    );
  }

  @override
  AppShadows lerp(ThemeExtension<AppShadows>? other, double t) {
    if (other is! AppShadows) return this;
    return AppShadows(
      low: BoxShadow.lerp(low, other.low, t)!,
      medium: BoxShadow.lerp(medium, other.medium, t)!,
      high: BoxShadow.lerp(high, other.high, t)!,
    );
  }
}
