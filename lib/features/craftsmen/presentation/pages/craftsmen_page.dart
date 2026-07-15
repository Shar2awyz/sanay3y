import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../shared/models/craftsman_model.dart';
import '../../../../shared/widgets/craftsman/craftsman_card.dart';
import '../cubit/craftsmen_cubit.dart';
import '../cubit/craftsmen_state.dart';

/// The Craftsmen List Page (قائمة الحرفيين) for a selected category.
///
/// Displays available specialists, ratings, experience, starting prices,
/// filter buttons, and sample portfolio photos.
class CraftsmenPage extends StatefulWidget {
  final String categoryName;

  const CraftsmenPage({
    super.key,
    required this.categoryName,
  });

  @override
  State<CraftsmenPage> createState() => _CraftsmenPageState();
}

class _CraftsmenPageState extends State<CraftsmenPage> {
  String _activeFilter = 'الأقرب';
  late final CraftsmenCubit _cubit;

  @override
  void initState() {
    super.initState();
    // Instantiates the cubit and loads category craftsmen
    _cubit = sl<CraftsmenCubit>()..loadCraftsmenByCategory(widget.categoryName);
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

    // Filters list
    final List<String> filters = ['الأقرب', 'الأعلى تقييماً', 'الأقل سعراً'];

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
            widget.categoryName,
            style: textStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline_rounded),
              color: colors.textPrimary,
              onPressed: () {},
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: Column(
            children: [
              // Filters Row
              Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.sm),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Filter Icon Button
                      _buildFilterChip(
                        label: 'فلترة',
                        icon: Icons.tune_rounded,
                        isActive: false,
                        onTap: () {},
                      ),
                      SizedBox(width: spacing.sm),
                      // Dynamic filter chips
                      ...filters.map((filter) {
                        final isActive = filter == _activeFilter;
                        return Padding(
                          padding: EdgeInsets.only(left: spacing.sm),
                          child: _buildFilterChip(
                            label: filter,
                            isActive: isActive,
                            onTap: () {
                              setState(() {
                                _activeFilter = filter;
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              SizedBox(height: spacing.sm),

              // Craftsmen list
              Expanded(
                child: BlocBuilder<CraftsmenCubit, CraftsmenState>(
                  bloc: _cubit,
                  builder: (context, state) {
                    if (state is CraftsmenLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFF59E0B),
                        ),
                      );
                    } else if (state is CraftsmenError) {
                      return Center(
                        child: Text(
                          'حدث خطأ أثناء تحميل الحرفيين',
                          style: textStyles.bodyMedium.copyWith(color: colors.error),
                        ),
                      );
                    } else if (state is CraftsmenLoaded) {
                      final list = state.craftsmen;
                      if (list.isEmpty) {
                        return Center(
                          child: Text(
                            'لا يوجد حرفيون متاحون حالياً في هذا القسم.',
                            style: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
                          ),
                        );
                      }

                      // Apply local sorting based on active filter choice
                      final sortedList = List<CraftsmanModel>.from(list);
                      if (_activeFilter == 'الأعلى تقييماً') {
                        sortedList.sort((a, b) => b.rating.compareTo(a.rating));
                      } else if (_activeFilter == 'الأقل سعراً') {
                        sortedList.sort((a, b) => a.basePrice.compareTo(b.basePrice));
                      }

                      return ListView.builder(
                        padding: EdgeInsets.only(bottom: spacing.lg),
                        itemCount: sortedList.length,
                        itemBuilder: (context, index) {
                          final item = sortedList[index];
                          return CraftsmanCard(
                            name: item.name,
                            rating: item.rating,
                            experienceYears: item.experienceYears,
                            basePrice: item.basePrice,
                            profileImageUrl: item.profileImageUrl,
                            sampleWorkImageUrl: item.sampleWorkImageUrl,
                            portfolioCountBadge: item.portfolioCountBadge,
                            onTap: () {
                              context.push('/craftsman/${item.id}');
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

  Widget _buildFilterChip({
    required String label,
    IconData? icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final radius = context.radius;

    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : colors.textPrimary,
            ),
            const SizedBox(width: 4),
          ],
          Text(label),
        ],
      ),
      selected: isActive,
      onSelected: (_) => onTap(),
      labelStyle: textStyles.labelMedium.copyWith(
        fontWeight: FontWeight.bold,
        color: isActive
            ? const Color(0xFF0F172A) // Selected text color (Slate 900)
            : colors.textPrimary,
      ),
      selectedColor: const Color(0xFFF59E0B), // Brand Gold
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

}
