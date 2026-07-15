import 'package:flutter/material.dart';

/// A [ThemeExtension] defining the design system's border radii.
///
/// This provides standard [BorderRadius] objects accessible via `context.radius`.
class AppRadius extends ThemeExtension<AppRadius> {
  final BorderRadius small;
  final BorderRadius medium;
  final BorderRadius large;
  final BorderRadius extraLarge;
  final BorderRadius pill;

  const AppRadius({
    required this.small,
    required this.medium,
    required this.large,
    required this.extraLarge,
    required this.pill,
  });

  /// Factory constructor providing the default design system radius configurations.
  factory AppRadius.standard() {
    return const AppRadius(
      small: BorderRadius.all(Radius.circular(4.0)),
      medium: BorderRadius.all(Radius.circular(8.0)),
      large: BorderRadius.all(Radius.circular(12.0)),
      extraLarge: BorderRadius.all(Radius.circular(16.0)),
      pill: BorderRadius.all(Radius.circular(99.0)),
    );
  }

  @override
  AppRadius copyWith({
    BorderRadius? small,
    BorderRadius? medium,
    BorderRadius? large,
    BorderRadius? extraLarge,
    BorderRadius? pill,
  }) {
    return AppRadius(
      small: small ?? this.small,
      medium: medium ?? this.medium,
      large: large ?? this.large,
      extraLarge: extraLarge ?? this.extraLarge,
      pill: pill ?? this.pill,
    );
  }

  @override
  AppRadius lerp(ThemeExtension<AppRadius>? other, double t) {
    if (other is! AppRadius) return this;
    return AppRadius(
      small: BorderRadius.lerp(small, other.small, t)!,
      medium: BorderRadius.lerp(medium, other.medium, t)!,
      large: BorderRadius.lerp(large, other.large, t)!,
      extraLarge: BorderRadius.lerp(extraLarge, other.extraLarge, t)!,
      pill: BorderRadius.lerp(pill, other.pill, t)!,
    );
  }
}
