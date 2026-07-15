import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../shared/models/showcase_item_model.dart';
import '../../../../shared/data/mock_data.dart';
import '../cubit/showcase_cubit.dart';
import '../cubit/showcase_state.dart';

/// The Portfolio / Showcase Page (معرض الأعمال).
///
/// Displays completed job works categorized by tabs. Uses a 3-column GridView
/// for pictures, allowing full-screen previews and direct routing to the craftsman's profile.
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({super.key});

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  late final ShowcaseCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<ShowcaseCubit>()..loadShowcaseItems();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    // Defined filters matching the user screen layout
    final List<String> filters = ['الكل', 'قبل وبعد', 'سباكة', 'دهانات', 'نقاشة'];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: colors.textPrimary,
            onPressed: () => context.pop(),
          ),
          title: Text(
            'معرض الأعمال',
            style: textStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.photo_library_outlined),
              color: colors.textPrimary,
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            // 1. Horizontal scroll category chips
            BlocBuilder<ShowcaseCubit, ShowcaseState>(
              bloc: _cubit,
              builder: (context, state) {
                String activeFilter = 'الكل';
                if (state is ShowcaseLoaded) {
                  activeFilter = state.activeFilter;
                }

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filters.map((filter) {
                        final isActive = filter == activeFilter;
                        return Padding(
                          padding: EdgeInsets.only(left: spacing.sm),
                          child: _buildFilterChip(
                            label: filter,
                            isActive: isActive,
                            onTap: () => _cubit.filterShowcase(filter),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: spacing.xs),

            // 2. Main works grid content
            Expanded(
              child: BlocBuilder<ShowcaseCubit, ShowcaseState>(
                bloc: _cubit,
                builder: (context, state) {
                  if (state is ShowcaseLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF59E0B),
                      ),
                    );
                  } else if (state is ShowcaseError) {
                    return Center(
                      child: Text(
                        'حدث خطأ أثناء تحميل المعرض: ${state.message}',
                        style: textStyles.bodyMedium.copyWith(color: colors.error),
                      ),
                    );
                  } else if (state is ShowcaseLoaded) {
                    final activeFilter = state.activeFilter;
                    final filteredList = state.items.where((item) {
                      if (activeFilter == 'الكل') return true;
                      if (activeFilter == 'قبل وبعد') return item.isBeforeAfter;
                      return item.category == activeFilter;
                    }).toList();

                    if (filteredList.isEmpty) {
                      return Center(
                        child: Text(
                          'لا توجد أعمال لعرضها في هذا القسم حالياً.',
                          style: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.85, // Slightly tall rectangles matching design
                      ),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return _buildShowcaseGridItem(context, item);
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final radius = context.radius;

    return ChoiceChip(
      label: Text(label),
      selected: isActive,
      onSelected: (_) => onTap(),
      labelStyle: textStyles.labelMedium.copyWith(
        fontWeight: FontWeight.bold,
        color: isActive
            ? const Color(0xFF0F172A) // Selected text color
            : colors.textPrimary,
      ),
      selectedColor: const Color(0xFFF59E0B), // Gold
      backgroundColor: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius.small,
        side: BorderSide(
          color: isActive ? Colors.transparent : colors.divider,
          width: 1,
        ),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildShowcaseGridItem(BuildContext context, ShowcaseItemModel item) {
    final radius = context.radius;
    final spacing = context.spacing;
    final colors = context.colors;

    return InkWell(
      onTap: () => _showImageDialog(context, item),
      borderRadius: radius.small,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius.small,
          border: Border.all(color: colors.divider, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius.small,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: colors.card,
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: colors.card,
                  child: const Icon(Icons.broken_image, size: 24),
                ),
              ),
              // "Before & After" Badge indicator if true
              if (item.isBeforeAfter)
                Positioned(
                  top: spacing.xs,
                  right: spacing.xs,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'قبل/بعد',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageDialog(BuildContext context, ShowcaseItemModel item) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final radius = context.radius;

    // Locate the craftsman who created this work in mock data
    final craftsman = mockCraftsmen.firstWhere(
      (c) => c.id == item.craftsmanId,
      orElse: () => mockCraftsmen.first,
    );

    showDialog<void>(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: colors.card,
            shape: RoundedRectangleBorder(borderRadius: radius.medium),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Display Image
                AspectRatio(
                  aspectRatio: 1.1,
                  child: Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.warning.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.category,
                          style: textStyles.labelMedium.copyWith(
                            color: colors.warning,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing.sm),

                      // Craftsman Credit Info
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundImage: NetworkImage(craftsman.profileImageUrl),
                          ),
                          SizedBox(width: spacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  craftsman.name,
                                  style: textStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'منفذ العمل',
                                  style: textStyles.labelMedium.copyWith(color: colors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: spacing.md),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                'إغلاق',
                                style: TextStyle(color: colors.textSecondary),
                              ),
                            ),
                          ),
                          SizedBox(width: spacing.sm),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                // Navigate to the craftsman profile
                                context.push('/craftsman/${craftsman.id}');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF59E0B),
                                foregroundColor: const Color(0xFF0F172A),
                                shape: RoundedRectangleBorder(borderRadius: radius.small),
                                elevation: 0,
                              ),
                              child: const Text(
                                'عرض ملف الحرفي',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
