import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// A premium card to display craftsman info in lists (e.g. Craftsmen page and Home page).
///
/// Features RTL layout compatibility, light/dark mode support,
/// profile pictures, ratings, experience tags, pricing details, and a portfolio sample photo.
class CraftsmanCard extends StatelessWidget {
  final String name;
  final double rating;
  final int experienceYears;
  final double basePrice;
  final String profileImageUrl;
  final String sampleWorkImageUrl;
  final String portfolioCountBadge;
  final VoidCallback? onTap;

  const CraftsmanCard({
    super.key,
    required this.name,
    required this.rating,
    required this.experienceYears,
    required this.basePrice,
    required this.profileImageUrl,
    required this.sampleWorkImageUrl,
    this.portfolioCountBadge = '3 صور',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final radius = context.radius;
    final textStyles = context.textStyles;

    return Card(
      margin: EdgeInsets.only(bottom: spacing.md),
      elevation: 0,
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius.medium,
        side: BorderSide(color: colors.divider, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius.medium,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Sample Work/Portfolio Image (with overlay badge)
              Stack(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      borderRadius: radius.small,
                      image: DecorationImage(
                        image: NetworkImage(sampleWorkImageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: spacing.xs,
                    left: spacing.xs,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.sm,
                        vertical: spacing.xs * 0.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 11,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            portfolioCountBadge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: spacing.md),

              // Center: Craftsman Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rating & Availability
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFF59E0B), // Brand Gold
                          size: 18,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          rating.toStringAsFixed(1),
                          style: textStyles.labelLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Small divider dot
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colors.textSecondary.withOpacity(0.4),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'نشط الآن',
                          style: textStyles.labelMedium.copyWith(
                            color: colors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),

                    // Name
                    Text(
                      name,
                      style: textStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: spacing.xs),

                    // Experience
                    Row(
                      children: [
                        Icon(
                          Icons.handyman_outlined,
                          color: colors.warning,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$experienceYears سنة خبرة',
                          style: textStyles.labelMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),

                    // Starting Price
                    Row(
                      children: [
                        Text(
                          'تبدأ الخدمة من ',
                          style: textStyles.labelMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        Text(
                          '${basePrice.toStringAsFixed(0)} جنيه',
                          style: textStyles.labelLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: spacing.sm),

              // Right: Profile Avatar
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.divider,
                    width: 2,
                  ),
                  image: DecorationImage(
                    image: NetworkImage(profileImageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
