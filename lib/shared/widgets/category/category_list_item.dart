import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// A premium list tile displaying a category horizontally.
///
/// Used in the "تصنيفات الخدمات" (Service Categories) page.
class CategoryListItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const CategoryListItem({
    super.key,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final radius = context.radius;
    final textStyles = context.textStyles;

    return Container(
      margin: EdgeInsets.only(bottom: spacing.sm),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: radius.medium,
        border: Border.all(
          color: colors.divider,
          width: 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius.medium),
        // Icon (represented as right-most in RTL)
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        // Label
        title: Text(
          label,
          style: textStyles.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        // Trailing arrow (pointing left in RTL)
        trailing: Icon(
          Icons.chevron_left_rounded,
          color: colors.textSecondary.withOpacity(0.6),
          size: 24,
        ),
      ),
    );
  }
}
