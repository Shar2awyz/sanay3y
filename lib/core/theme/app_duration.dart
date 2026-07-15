import 'package:flutter/material.dart';

/// A [ThemeExtension] defining the design system's animation duration tokens.
///
/// Exposes standard speeds (`fast`, `normal`, `slow`) accessible via `context.durations`.
class AppDuration extends ThemeExtension<AppDuration> {
  final Duration fast;
  final Duration normal;
  final Duration slow;

  const AppDuration({
    required this.fast,
    required this.normal,
    required this.slow,
  });

  /// Factory constructor providing the default design system durations.
  factory AppDuration.standard() {
    return const AppDuration(
      fast: Duration(milliseconds: 150),   // UI Toggles, hover/ripple effects
      normal: Duration(milliseconds: 300), // Modal transitions, tab switches
      slow: Duration(milliseconds: 500),   // Full-page transitions, complex animations
    );
  }

  @override
  AppDuration copyWith({
    Duration? fast,
    Duration? normal,
    Duration? slow,
  }) {
    return AppDuration(
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      slow: slow ?? this.slow,
    );
  }

  @override
  AppDuration lerp(ThemeExtension<AppDuration>? other, double t) {
    if (other is! AppDuration) return this;
    
    final double fastMs = fast.inMilliseconds.toDouble();
    final double otherFastMs = other.fast.inMilliseconds.toDouble();
    
    final double normalMs = normal.inMilliseconds.toDouble();
    final double otherNormalMs = other.normal.inMilliseconds.toDouble();
    
    final double slowMs = slow.inMilliseconds.toDouble();
    final double otherSlowMs = other.slow.inMilliseconds.toDouble();

    return AppDuration(
      fast: Duration(milliseconds: (fastMs + (otherFastMs - fastMs) * t).round()),
      normal: Duration(milliseconds: (normalMs + (otherNormalMs - normalMs) * t).round()),
      slow: Duration(milliseconds: (slowMs + (otherSlowMs - slowMs) * t).round()),
    );
  }
}
