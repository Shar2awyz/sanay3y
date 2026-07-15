import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extensions.dart';
import '../../core/theme/app_dimensions.dart';

/// A standard, highly customizable, responsive button for the application.
///
/// Supports loading indicator, full-width or auto-sized layout, outlined,
/// text, and filled variants, and utilizes the design system's dimensions,
/// colors, typography, and spacing tokens.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final bool isOutlined;
  final bool isText;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isOutlined = false,
    this.isText = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final radius = context.radius;
    final textStyles = context.textStyles;

    // Loading spinner aligned with the theme color rules
    final Widget loadingIndicator = SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: isOutlined || isText 
            ? (textColor ?? colors.primary) 
            : (textColor ?? colors.surface),
      ),
    );

    // Dynamic color resolution
    final resolvedTextColor = textColor ?? 
        (isOutlined || isText ? colors.primary : colors.surface);
    final resolvedBgColor = backgroundColor ?? colors.primary;

    final Widget buttonContent = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (isLoading) ...[
          loadingIndicator,
          SizedBox(width: spacing.sm),
        ] else if (icon != null) ...[
          Icon(icon, size: 20, color: resolvedTextColor),
          SizedBox(width: spacing.sm),
        ],
        Text(
          text,
          style: textStyles.labelLarge.copyWith(
            color: resolvedTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final ShapeBorder shape = RoundedRectangleBorder(borderRadius: radius.medium);
    final double buttonHeight = AppDimensions.buttonHeight;

    if (isText) {
      return TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(isFullWidth ? double.infinity : 0, buttonHeight),
          shape: shape as OutlinedBorder,
          foregroundColor: resolvedTextColor,
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
        ),
        child: buttonContent,
      );
    }

    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(isFullWidth ? double.infinity : 0, buttonHeight),
          side: BorderSide(color: resolvedBgColor, width: 1.5),
          shape: shape as OutlinedBorder,
          foregroundColor: resolvedTextColor,
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
        ),
        child: buttonContent,
      );
    }

    // Default: Filled/Elevated Button
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: resolvedBgColor,
        foregroundColor: resolvedTextColor,
        elevation: AppDimensions.elevationLow,
        minimumSize: Size(isFullWidth ? double.infinity : 0, buttonHeight),
        shape: shape as OutlinedBorder,
        padding: EdgeInsets.symmetric(horizontal: spacing.md),
      ),
      child: buttonContent,
    );
  }
}
