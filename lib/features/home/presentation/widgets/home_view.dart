import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../shared/widgets/category/category_grid_item.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import '../../../craftsmen/presentation/cubit/craftsmen_cubit.dart';
import '../../../craftsmen/presentation/cubit/craftsmen_state.dart';

/// The main content view of the Home Page (الصفحة الرئيسية).
///
/// Features a location picker, search bar, interactive main services grid,
/// a visual marketing banner for offers, and horizontal listings of top-rated craftsmen.
class HomeView extends StatelessWidget {
  final ValueChanged<int> onTabChange;

  const HomeView({
    super.key,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final radius = context.radius;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header: Location Selector & Help/Notification
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Location Picker
                    InkWell(
                      onTap: () {},
                      borderRadius: radius.small,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing.sm,
                          vertical: spacing.xs,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Color(0xFFF59E0B), // Brand Gold
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'القاهرة، مصر',
                              style: textStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.textSecondary,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Notification Button
                    Container(
                      decoration: BoxDecoration(
                        color: colors.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.divider),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.notifications_none_rounded),
                        color: colors.textPrimary,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.md),

                // 2. Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: radius.medium,
                    border: Border.all(color: colors.divider),
                    boxShadow: [
                      BoxShadow(
                        color: colors.textPrimary.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث عن خدمة أو حرفي...',
                      hintStyle: textStyles.bodyMedium.copyWith(color: colors.hint),
                      prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary),
                      suffixIcon: Icon(Icons.tune_rounded, color: colors.warning),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: spacing.md,
                        vertical: spacing.md,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: spacing.lg),

                // 3. Main Services Grid Header
                Text(
                  'الخدمات الرئيسية',
                  style: textStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: spacing.md),

                // Main Services Grid
                BlocBuilder<CategoriesCubit, CategoriesState>(
                  builder: (context, state) {
                    if (state is CategoriesLoading) {
                      return Container(
                        height: 180,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(color: Color(0xFFF59E0B)),
                      );
                    } else if (state is CategoriesError) {
                      return Container(
                        height: 100,
                        alignment: Alignment.center,
                        child: Text(
                          'حدث خطأ أثناء تحميل الخدمات',
                          style: textStyles.bodyMedium.copyWith(color: colors.error),
                        ),
                      );
                    } else if (state is CategoriesLoaded) {
                      final categories = state.categories;
                      // Display first 7 items, plus "More" at index 7 (total 8 items)
                      final displayCount = categories.length > 7 ? 8 : categories.length + 1;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: displayCount,
                        itemBuilder: (context, index) {
                          // Handle "More" item at the end of the grid
                          if (index == displayCount - 1) {
                            return CategoryGridItem(
                              label: 'المزيد',
                              icon: Icons.widgets_rounded,
                              iconColor: const Color(0xFF64748B),
                              backgroundColor: Theme.of(context).brightness == Brightness.dark
                                  ? colors.card
                                  : const Color(0xFFF1F5F9),
                              onTap: () => onTabChange(2), // Redirect to categories page
                            );
                          }

                          final cat = categories[index];
                          return CategoryGridItem(
                            label: cat.name,
                            icon: cat.iconData,
                            iconColor: cat.iconColor,
                            backgroundColor: Theme.of(context).brightness == Brightness.dark
                                ? colors.card
                                : cat.backgroundColor,
                            onTap: () {
                              context.push('/craftsmen/${cat.name}');
                            },
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                SizedBox(height: spacing.lg),

                // 4. Marketing Offer Banner
                Text(
                  'العروض',
                  style: textStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: spacing.md),
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: radius.medium,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFEF3C7), // Amber 100
                        Color(0xFFFDE68A), // Amber 200
                      ],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF59E0B).withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: radius.medium,
                    child: Stack(
                      children: [
                        // Background design circles
                        Positioned(
                          left: -30,
                          top: -30,
                          child: CircleAvatar(
                            radius: 70,
                            backgroundColor: const Color(0xFFFBBF24).withOpacity(0.2), // Amber 300
                          ),
                        ),
                        // Content
                        Padding(
                          padding: EdgeInsets.all(spacing.md),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left: Image of appliance
                              Image.network(
                                'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=150',
                                width: 90,
                                height: 90,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.ac_unit_rounded,
                                  size: 40,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              // Right: Offer Text
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0F172A), // Slate 900
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'عرض محدود',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'خصم 20% على\nتركيب التكييف الجديد',
                                      style: textStyles.titleMedium.copyWith(
                                        color: const Color(0xFF0F172A),
                                        fontWeight: FontWeight.w900,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: spacing.lg),

                // 5. Top Rated Craftsmen Horizontal Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الأكثر تقييماً',
                      style: textStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        onTabChange(2); // Redirect to Categories
                      },
                      child: Text(
                        'عرض الكل',
                        style: textStyles.labelLarge.copyWith(
                          color: colors.warning,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.sm),

                // Horizontal List of Top Rated Craftsmen
                BlocBuilder<CraftsmenCubit, CraftsmenState>(
                  builder: (context, state) {
                    if (state is CraftsmenLoading) {
                      return Container(
                        height: 155,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(color: Color(0xFFF59E0B)),
                      );
                    } else if (state is CraftsmenError) {
                      return Container(
                        height: 100,
                        alignment: Alignment.center,
                        child: Text(
                          'حدث خطأ أثناء تحميل الحرفيين الأكثر تقييماً',
                          style: textStyles.bodyMedium.copyWith(color: colors.error),
                        ),
                      );
                    } else if (state is CraftsmenLoaded) {
                      final craftsmen = state.craftsmen;
                      if (craftsmen.isEmpty) {
                        return Container(
                          height: 100,
                          alignment: Alignment.center,
                          child: Text(
                            'لا يوجد حرفيون حالياً',
                            style: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
                          ),
                        );
                      }
                      return SizedBox(
                        height: 155,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: craftsmen.length,
                          itemBuilder: (context, index) {
                            final item = craftsmen[index];
                            return Container(
                              width: 140,
                              margin: EdgeInsets.only(
                                left: index == craftsmen.length - 1 ? 0 : spacing.md,
                              ),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: radius.medium,
                                border: Border.all(color: colors.divider),
                              ),
                              child: InkWell(
                                onTap: () {
                                  context.push('/craftsmen/${item.category}');
                                },
                                borderRadius: radius.medium,
                                child: Padding(
                                  padding: EdgeInsets.all(spacing.sm),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Craftsman Profile Image
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundImage: NetworkImage(item.profileImageUrl),
                                      ),
                                      SizedBox(height: spacing.sm),
                                      // Name
                                      Text(
                                        item.name,
                                        style: textStyles.labelLarge.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: colors.textPrimary,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: spacing.xs),
                                      // Specialty
                                      Text(
                                        item.category,
                                        style: textStyles.labelMedium.copyWith(
                                          fontSize: 9,
                                          color: colors.textSecondary,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: spacing.xs),
                                      // Rating
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.star_rounded,
                                            color: Color(0xFFF59E0B),
                                            size: 14,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            item.rating.toStringAsFixed(1),
                                            style: textStyles.labelMedium.copyWith(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                SizedBox(height: spacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
