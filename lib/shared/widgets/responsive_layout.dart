import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';

/// A helper widget that builds different layouts based on screen width.
///
/// It uses standard project breakpoints:
/// - Mobile: < 600.0
/// - Tablet: >= 600.0 and < 900.0
/// - Desktop: >= 900.0
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  /// Helper to check if the viewport is Mobile.
  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width < AppDimensions.mobileBreakpoint;
  }

  /// Helper to check if the viewport is Tablet.
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= AppDimensions.mobileBreakpoint && width < AppDimensions.tabletBreakpoint;
  }

  /// Helper to check if the viewport is Desktop/Web.
  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= AppDimensions.tabletBreakpoint) {
          return desktop ?? tablet ?? mobile;
        }
        if (constraints.maxWidth >= AppDimensions.mobileBreakpoint) {
          return tablet ?? mobile;
        }
        return mobile;
      },
    );
  }
}
