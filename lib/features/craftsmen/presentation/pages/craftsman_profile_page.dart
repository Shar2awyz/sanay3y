import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../shared/models/craftsman_model.dart';
import '../../../../shared/repositories/craftsman_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../home/presentation/cubit/bookings_cubit.dart';

/// Craftsman Profile Page (ملف الحرفي).
///
/// Displays detailed information about a selected craftsman: avatar, verified badge,
/// rating, specialized services, experience, working areas, and direct call/chat/booking actions.
class CraftsmanProfilePage extends StatefulWidget {
  final String craftsmanId;

  const CraftsmanProfilePage({
    super.key,
    required this.craftsmanId,
  });

  @override
  State<CraftsmanProfilePage> createState() => _CraftsmanProfilePageState();
}

class _CraftsmanProfilePageState extends State<CraftsmanProfilePage> {
  late final Future<CraftsmanModel?> _craftsmanFuture;

  @override
  void initState() {
    super.initState();
    _craftsmanFuture = sl<CraftsmanRepository>().getCraftsmanById(widget.craftsmanId);
  }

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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: colors.textPrimary,
            onPressed: () => context.pop(),
          ),
          title: Text(
            'ملف الحرفي',
            style: textStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.share_outlined),
              color: colors.textPrimary,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم نسخ رابط الملف الشخصي!')),
                );
              },
            ),
          ],
        ),
        body: FutureBuilder<CraftsmanModel?>(
          future: _craftsmanFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFF59E0B),
                ),
              );
            }

            if (snapshot.hasError || snapshot.data == null) {
              return Center(
                child: Text(
                  'حدث خطأ أثناء تحميل الملف الشخصي',
                  style: textStyles.bodyMedium.copyWith(color: colors.error),
                ),
              );
            }

            final craftsman = snapshot.data!;

            return SingleChildScrollView(
              padding: EdgeInsets.all(spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Profile Header Box (Card layout)
                  Container(
                    padding: EdgeInsets.all(spacing.md),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Avatar (rounded square)
                        Container(
                          width: 105,
                          height: 105,
                          decoration: BoxDecoration(
                            borderRadius: radius.medium,
                            border: Border.all(color: colors.divider, width: 1),
                            image: DecorationImage(
                              image: NetworkImage(craftsman.profileImageUrl),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing.md),

                        // Right: Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Name & Verification Badge
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      craftsman.name,
                                      style: textStyles.titleLarge.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: colors.textPrimary,
                                        fontSize: 20,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified,
                                    color: Color(0xFF3B82F6), // Verified Blue
                                    size: 20,
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.xs),

                              // Rating + Count
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xFFF59E0B),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    craftsman.rating.toStringAsFixed(1),
                                    style: textStyles.labelLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '(${craftsman.ratingCount} تقييم)',
                                    style: textStyles.labelMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.xs),

                              // Category info
                              Row(
                                children: [
                                  Icon(
                                    Icons.build_circle_outlined,
                                    color: colors.warning,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    craftsman.category,
                                    style: textStyles.bodyMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.xs),

                              // Experience
                              Row(
                                children: [
                                  Icon(
                                    Icons.military_tech_outlined,
                                    color: colors.warning,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${craftsman.experienceYears} سنة خبرة',
                                    style: textStyles.bodyMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.xs),

                              // Location
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: colors.warning,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'القاهرة - الجيزة',
                                    style: textStyles.bodyMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.xs),

                              // Availability Status
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: craftsman.isOnline ? colors.success : colors.disabled,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    craftsman.isOnline ? 'متاح الآن' : 'غير متصل حالياً',
                                    style: textStyles.labelMedium.copyWith(
                                      color: craftsman.isOnline ? colors.success : colors.textSecondary,
                                      fontWeight: FontWeight.bold,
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
                  SizedBox(height: spacing.lg),

                  // 2. Action Buttons Row (Call, Chat, Book Now)
                  Row(
                    children: [
                      // Call button
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('جاري الاتصال بـ ${craftsman.name}...')),
                            );
                          },
                          icon: Icon(Icons.phone_outlined, color: colors.textPrimary),
                          label: Text(
                            'مكالمة',
                            style: textStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: spacing.md),
                            shape: RoundedRectangleBorder(borderRadius: radius.medium),
                            side: BorderSide(color: colors.divider),
                            backgroundColor: colors.card,
                          ),
                        ),
                      ),
                      SizedBox(width: spacing.sm),

                      // Chat button
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('ميزة المحادثة المباشرة قيد التطوير.')),
                            );
                          },
                          icon: Icon(Icons.chat_bubble_outline_rounded, color: colors.textPrimary),
                          label: Text(
                            'دردشة',
                            style: textStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: spacing.md),
                            shape: RoundedRectangleBorder(borderRadius: radius.medium),
                            side: BorderSide(color: colors.divider),
                            backgroundColor: colors.card,
                          ),
                        ),
                      ),
                      SizedBox(width: spacing.sm),

                      // Book Now button (Yellow/Gold)
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: () => _showBookingSheet(context, craftsman),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B), // Brand Yellow
                            foregroundColor: const Color(0xFF0F172A), // Dark text
                            padding: EdgeInsets.symmetric(vertical: spacing.md),
                            shape: RoundedRectangleBorder(borderRadius: radius.medium),
                            elevation: 0,
                          ),
                          child: Text(
                            'حجز الآن',
                            style: textStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: spacing.xl),

                  // 3. About Section (نبذة عنه)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'نبذة عنه',
                        style: textStyles.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      // Clickable link icon to Showcase
                      IconButton(
                        icon: const Icon(Icons.swap_horiz_rounded),
                        color: colors.warning,
                        tooltip: 'عرض معرض الأعمال',
                        onPressed: () {
                          context.push('/showcase');
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: spacing.sm),
                  Text(
                    craftsman.bio.isNotEmpty
                        ? craftsman.bio
                        : 'لم يقم الحرفي بإضافة نبذة شخصية بعد.',
                    style: textStyles.bodyLarge.copyWith(
                      color: colors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: spacing.xl),

                  // 4. Areas of Work (المناطق التي أعمل بها)
                  Text(
                    'المناطق التي أعمل بها',
                    style: textStyles.titleLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  Wrap(
                    spacing: spacing.sm,
                    runSpacing: spacing.sm,
                    children: [
                      ...craftsman.workingAreas.map((area) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: spacing.md,
                            vertical: spacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: radius.medium,
                            border: Border.all(color: colors.divider),
                          ),
                          child: Text(
                            area,
                            style: textStyles.bodyMedium.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }),
                      // "More" Chip
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('يعمل الحرفي في كافة مناطق القاهرة الكبرى.')),
                          );
                        },
                        borderRadius: radius.medium,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: spacing.md,
                            vertical: spacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.warning.withOpacity(0.1),
                            borderRadius: radius.medium,
                            border: Border.all(color: colors.warning.withOpacity(0.3)),
                          ),
                          child: Text(
                            'المزيد',
                            style: textStyles.bodyMedium.copyWith(
                              color: colors.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showBookingSheet(BuildContext context, CraftsmanModel craftsman) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final radius = context.radius;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: EdgeInsets.all(spacing.lg),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: spacing.md),
                // Profile details header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage(craftsman.profileImageUrl),
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            craftsman.name,
                            style: textStyles.titleLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            'حرفي معتمد ومصنف',
                            style: textStyles.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.lg),
                // Info Row
                Container(
                  padding: EdgeInsets.all(spacing.md),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: radius.medium,
                    border: Border.all(color: colors.divider),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 20),
                          const SizedBox(height: 6),
                          Text(
                            '${craftsman.rating} / 5',
                            style: textStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'التقييم العام',
                            style: textStyles.labelMedium.copyWith(
                              fontSize: 10,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Icon(Icons.handyman_outlined, color: colors.warning, size: 20),
                          const SizedBox(height: 6),
                          Text(
                            '${craftsman.experienceYears} سنة',
                            style: textStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'الخبرة',
                            style: textStyles.labelMedium.copyWith(
                              fontSize: 10,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Icon(Icons.payments_outlined, color: colors.warning, size: 20),
                          const SizedBox(height: 6),
                          Text(
                            '${craftsman.basePrice.toStringAsFixed(0)} ج.م',
                            style: textStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'سعر الزيارة',
                            style: textStyles.labelMedium.copyWith(
                              fontSize: 10,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing.xl),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final authRepository = sl<AuthRepository>();
                          final customerId = authRepository.currentUser?.id;

                          if (customerId == null) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('يرجى تسجيل الدخول أولاً لإتمام الحجز.'),
                                backgroundColor: colors.error,
                              ),
                            );
                            return;
                          }

                          // Show loading indicator dialog
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return Center(
                                child: CircularProgressIndicator(
                                  color: colors.warning,
                                ),
                              );
                            },
                          );

                          try {
                            await context.read<BookingsCubit>().bookCraftsman(
                              customerId: customerId,
                              craftsmanId: craftsman.id,
                              price: craftsman.basePrice,
                            );

                            // Pop the loading dialog and the booking sheet
                            if (context.mounted) Navigator.pop(context); // loading
                            if (context.mounted) Navigator.pop(context); // bottom sheet

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم تسجيل حجز الخدمة بنجاح مع الفني ${craftsman.name}!'),
                                  backgroundColor: colors.success,
                                ),
                              );
                              // Redirect to Activities tab (tab index 1)
                              context.go('/?tab=1');
                            }
                          } catch (e) {
                            // Pop the loading dialog
                            if (context.mounted) Navigator.pop(context);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('فشل الحجز: $e'),
                                  backgroundColor: colors.error,
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          foregroundColor: const Color(0xFF0F172A),
                          padding: EdgeInsets.symmetric(vertical: spacing.md),
                          shape: RoundedRectangleBorder(borderRadius: radius.medium),
                          elevation: 0,
                        ),
                        child: Text(
                          'طلب حجز الخدمة',
                          style: textStyles.labelLarge.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    SizedBox(width: spacing.md),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.background,
                        borderRadius: radius.medium,
                        border: Border.all(color: colors.divider),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        color: colors.warning,
                        padding: EdgeInsets.all(spacing.md),
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ميزة المحادثة المباشرة قيد التطوير.')),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.md),
              ],
            ),
          ),
        );
      },
    );
  }
}
