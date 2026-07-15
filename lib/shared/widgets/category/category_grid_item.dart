import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// A premium grid item displaying a category with an icon, stylized box, and label.
///
/// Used in the "الخدمات الرئيسية" (Main Services) section on the Home Page.
class CategoryGridItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const CategoryGridItem({
    super.key,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final radius = context.radius;
    final textStyles = context.textStyles;

    return InkWell(
      onTap: onTap,
      borderRadius: radius.medium,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Styled Icon Box
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: iconColor.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: colors.divider.withOpacity(0.4),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ),
          ),
          SizedBox(height: spacing.sm),
          // Label
          Text(
            label,
            style: textStyles.labelMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
