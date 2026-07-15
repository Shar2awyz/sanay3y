import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../shared/widgets/category/category_list_item.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';

/// The Categories List View (تصنيفات الخدمات).
///
/// Displays a comprehensive vertical list of all service categories with search functionality.
class CategoriesView extends StatelessWidget {
  final VoidCallback? onBackPress;

  const CategoriesView({
    super.key,
    this.onBackPress,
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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: onBackPress != null
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: colors.textPrimary,
                  onPressed: onBackPress,
                )
              : null,
          title: Text(
            'التصنيفات',
            style: textStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: Column(
            children: [
              // Search Input field
              Container(
                margin: EdgeInsets.only(bottom: spacing.md),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: radius.medium,
                  border: Border.all(color: colors.divider),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث عن تصنيف...',
                    hintStyle: textStyles.bodyMedium.copyWith(color: colors.hint),
                    prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary),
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

              // Categories Vertical List
              Expanded(
                child: BlocBuilder<CategoriesCubit, CategoriesState>(
                  builder: (context, state) {
                    if (state is CategoriesLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFF59E0B),
                        ),
                      );
                    } else if (state is CategoriesError) {
                      return Center(
                        child: Text(
                          'حدث خطأ أثناء تحميل التصنيفات',
                          style: textStyles.bodyMedium.copyWith(color: colors.error),
                        ),
                      );
                    } else if (state is CategoriesLoaded) {
                      final categories = state.categories;
                      if (categories.isEmpty) {
                        return Center(
                          child: Text(
                            'لا توجد تصنيفات حالياً',
                            style: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: EdgeInsets.only(bottom: spacing.xl),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          return CategoryListItem(
                            label: cat.name,
                            icon: cat.iconData,
                            iconColor: cat.iconColor,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
