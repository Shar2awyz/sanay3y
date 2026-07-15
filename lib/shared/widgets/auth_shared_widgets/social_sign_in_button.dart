import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/theme/app_dimensions.dart';

/// A premium, responsive third-party sign-in button (specifically for Google Auth).
///
/// Features an SVG-alternative Google logo, loading states, and complies
/// with the design tokens.
class SocialSignInButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const SocialSignInButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final radius = context.radius;
    final textStyles = context.textStyles;

    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
        side: BorderSide(color: colors.divider, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: radius.medium),
        backgroundColor: colors.card,
        foregroundColor: colors.textPrimary,
        padding: EdgeInsets.symmetric(horizontal: spacing.md),
      ),
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.primary,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1024px-Google_%22G%22_logo.svg.png',
                  height: 20,
                  width: 20,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                     return Icon(Icons.g_mobiledata, color: colors.primary, size: 24);
                  },
                ),
                SizedBox(width: spacing.md),
                Text(
                  text,
                  style: textStyles.labelLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }
}
