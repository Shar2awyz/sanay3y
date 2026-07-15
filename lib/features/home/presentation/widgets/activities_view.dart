import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../core/di/injection.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../cubit/bookings_cubit.dart';
import '../cubit/bookings_state.dart';

/// A premium, interactive view for the Activities Tab (فعالياتي).
///
/// Wraps the content with [BookingsCubit] to fetch real-time data from Supabase.
class ActivitiesView extends StatelessWidget {
  const ActivitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ActivitiesContent();
  }
}

class ActivitiesContent extends StatefulWidget {
  const ActivitiesContent({super.key});

  @override
  State<ActivitiesContent> createState() => _ActivitiesContentState();
}

class _ActivitiesContentState extends State<ActivitiesContent> {
  // Currently selected status filter (null = All, otherwise matches status)
  String? _selectedFilter;

  // Filter categories definition
  final List<Map<String, dynamic>> _filters = [
    {'label': 'الكل', 'status': null},
    {'label': 'قيد التنفيذ', 'status': 'in_progress'},
    {'label': 'مكتمل', 'status': 'completed'},
    {'label': 'ملغي', 'status': 'cancelled'},
  ];

  @override
  void initState() {
    super.initState();
    final authRepository = sl<AuthRepository>();
    final userId = authRepository.currentUser?.id ?? '';
    context.read<BookingsCubit>().loadBookings(userId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'فعالياتي',
          style: textStyles.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<BookingsCubit, BookingsState>(
        builder: (context, state) {
          if (state is BookingsLoading) {
            return Center(
              child: CircularProgressIndicator(color: colors.warning),
            );
          }

          if (state is BookingsError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded, color: colors.error, size: 48),
                    SizedBox(height: spacing.md),
                    Text(
                      'حدث خطأ أثناء تحميل الفعاليات',
                      style: textStyles.titleMedium.copyWith(fontWeight: FontWeight.bold, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.message,
                      style: textStyles.bodyMedium.copyWith(color: colors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: spacing.md),
                    CustomButton(
                      text: 'إعادة المحاولة',
                      isFullWidth: false,
                      onPressed: () {
                        final authRepository = sl<AuthRepository>();
                        final userId = authRepository.currentUser?.id ?? '';
                        context.read<BookingsCubit>().loadBookings(userId);
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is BookingsLoaded) {
            final bookings = state.bookings;

            // Filter bookings locally based on selected chip
            final filteredBookings = bookings.where((booking) {
              if (_selectedFilter == null) return true;
              if (_selectedFilter == 'in_progress') {
                return booking.status.isInProgress;
              }
              if (_selectedFilter == 'completed') {
                return booking.status.isCompleted;
              }
              if (_selectedFilter == 'cancelled') {
                return booking.status.isCancelled;
              }
              return true;
            }).toList();

            return Column(
              children: [
                // 1. Horizontal Filter Chips
                Container(
                  height: 50,
                  margin: EdgeInsets.symmetric(vertical: spacing.sm),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: spacing.md),
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSelected = _selectedFilter == filter['status'];

                      return Padding(
                        padding: EdgeInsets.only(left: spacing.sm),
                        child: ChoiceChip(
                          label: Text(filter['label']),
                          selected: isSelected,
                          selectedColor: colors.warning.withOpacity(0.15),
                          backgroundColor: colors.card,
                          labelStyle: textStyles.labelLarge.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? colors.warning : colors.textSecondary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? colors.warning : colors.divider,
                              width: 1,
                            ),
                          ),
                          showCheckmark: false,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedFilter = filter['status'];
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),

                // 2. Bookings List or Empty State
                Expanded(
                  child: RefreshIndicator(
                    color: colors.warning,
                    onRefresh: () async {
                      final authRepository = sl<AuthRepository>();
                      final userId = authRepository.currentUser?.id ?? '';
                      await context.read<BookingsCubit>().loadBookings(userId);
                    },
                    child: filteredBookings.isEmpty
                        ? SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: _buildEmptyState(context),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
                            itemCount: filteredBookings.length,
                            itemBuilder: (context, index) {
                              final booking = filteredBookings[index];
                              return _buildBookingCard(context, booking);
                            },
                          ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  /// Builds a premium empty state when no bookings match the filter.
  Widget _buildEmptyState(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    String title = 'لا توجد فعاليات حالياً';
    String description = 'قم بحجز خدمتك الأولى الآن وسوف تظهر تفاصيل الحجز هنا لمتابعتها مباشرة.';
    IconData icon = Icons.assignment_turned_in_outlined;

    if (_selectedFilter == 'in_progress') {
      title = 'لا توجد طلبات قيد التنفيذ';
      description = 'ليس لديك أي طلبات نشطة حالياً. اطلب خدمة جديدة وستظهر هنا.';
      icon = Icons.hourglass_empty_rounded;
    } else if (_selectedFilter == 'completed') {
      title = 'لا توجد طلبات مكتملة';
      description = 'لم تقم بإتمام أي طلبات بعد.';
      icon = Icons.task_alt_rounded;
    } else if (_selectedFilter == 'cancelled') {
      title = 'لا توجد طلبات ملغاة';
      description = 'سجل فعالياتك خالٍ من الطلبات الملغاة.';
      icon = Icons.cancel_presentation_outlined;
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(spacing.lg),
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: colors.divider),
              ),
              child: Icon(
                icon,
                color: colors.warning,
                size: 64,
              ),
            ),
            SizedBox(height: spacing.lg),
            Text(
              title,
              style: textStyles.headlineMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.sm),
            Text(
              description,
              style: textStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a unified premium Booking card.
  Widget _buildBookingCard(BuildContext context, BookingModel booking) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Card Header: Service name, Date, and Status Badge
          Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Row(
              children: [
                // Service Circle Icon
                Container(
                  padding: EdgeInsets.all(spacing.sm),
                  decoration: BoxDecoration(
                    color: colors.warning.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getServiceIcon(booking.serviceName),
                    color: colors.warning,
                    size: 20,
                  ),
                ),
                SizedBox(width: spacing.sm),
                // Service Title & Date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طلب خدمة ${booking.serviceName}',
                        style: textStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(booking.createdAt),
                        style: textStyles.labelMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                _buildStatusBadge(context, booking.status),
              ],
            ),
          ),

          // Divider separating Header and Craftsman Details
          Divider(height: 1, color: colors.divider),

          // 2. Card Body: Assigned Craftsman details (same style as CraftsmanCard)
          Padding(
            padding: EdgeInsets.all(spacing.md),
            child: booking.craftsman == null
                ? _buildUnassignedState(context)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Sample Work image
                      Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              borderRadius: radius.small,
                              image: DecorationImage(
                                image: NetworkImage(booking.craftsman!.sampleWorkImageUrl),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: spacing.xs,
                            left: spacing.xs,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.65),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 10,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    booking.craftsman!.portfolioCountBadge,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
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

                      // Center: Craftsman details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Rating & Availability
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFF59E0B),
                                  size: 16,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  booking.craftsman!.rating.toStringAsFixed(1),
                                  style: textStyles.labelLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: colors.textSecondary.withOpacity(0.4),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  booking.craftsman!.isOnline ? 'نشط الآن' : 'غير متصل',
                                  style: textStyles.labelMedium.copyWith(
                                    color: booking.craftsman!.isOnline ? colors.success : colors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.xs),
                            // Craftsman Name
                            Text(
                              booking.craftsman!.name,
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
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${booking.craftsman!.experienceYears} سنة خبرة',
                                  style: textStyles.labelMedium.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.xs),
                            // Price Info
                            Row(
                              children: [
                                Text(
                                  'قيمة الخدمة المتفق عليها: ',
                                  style: textStyles.labelMedium.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                Text(
                                  '${booking.price.toStringAsFixed(0)} جنيه',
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

                      // Right: Avatar Image
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.divider,
                            width: 1.5,
                          ),
                          image: DecorationImage(
                            image: NetworkImage(booking.craftsman!.profileImageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          // 3. Card Footer: Action Buttons
          Divider(height: 1, color: colors.divider),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
            child: _buildFooterActions(booking),
          ),
        ],
      ),
    );
  }

  /// Builds a friendly placeholder when no craftsman is assigned.
  Widget _buildUnassignedState(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return Row(
      children: [
        const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFF59E0B),
          ),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Text(
            'جاري البحث عن فني مناسب ومتاح لتلبية طلبك، يرجى الانتظار...',
            style: textStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds contextual buttons based on the booking status.
  Widget _buildFooterActions(BookingModel booking) {
    final colors = context.colors;
    final spacing = context.spacing;

    if (booking.status.isInProgress) {
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'تواصل مع الفني',
              icon: Icons.chat_bubble_outline_rounded,
              isFullWidth: true,
              onPressed: () {
                // Navigate to Chat page or show dialog
              },
            ),
          ),
          SizedBox(width: spacing.md),
          Expanded(
            child: CustomButton(
              text: 'تفاصيل الطلب',
              isFullWidth: true,
              isOutlined: true,
              backgroundColor: colors.warning,
              textColor: colors.warning,
              onPressed: () {
                // Navigate to details
              },
            ),
          ),
        ],
      );
    } else if (booking.status.isCompleted) {
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'تقييم الخدمة',
              icon: Icons.star_border_rounded,
              isFullWidth: true,
              onPressed: () {
                // Rate review
              },
            ),
          ),
          SizedBox(width: spacing.md),
          Expanded(
            child: CustomButton(
              text: 'طلب مجدداً',
              isFullWidth: true,
              isOutlined: true,
              backgroundColor: colors.warning,
              textColor: colors.warning,
              onPressed: () {
                // Reorder action
              },
            ),
          ),
        ],
      );
    } else {
      // Canceled
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'إعادة طلب الخدمة',
              icon: Icons.refresh_rounded,
              isFullWidth: true,
              onPressed: () {
                // Reorder
              },
            ),
          ),
          SizedBox(width: spacing.md),
          Expanded(
            child: CustomButton(
              text: 'عرض التفاصيل',
              isFullWidth: true,
              isOutlined: true,
              backgroundColor: colors.warning,
              textColor: colors.warning,
              onPressed: () {
                // Details
              },
            ),
          ),
        ],
      );
    }
  }

  /// Builds a premium badge reflecting the status.
  Widget _buildStatusBadge(BuildContext context, BookingStatus status) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    Color badgeBgColor;
    Color badgeTextColor;
    IconData badgeIcon;

    if (status.isCompleted) {
      badgeBgColor = colors.success.withOpacity(0.08);
      badgeTextColor = colors.success;
      badgeIcon = Icons.check_circle_outline_rounded;
    } else if (status.isCancelled) {
      badgeBgColor = colors.error.withOpacity(0.08);
      badgeTextColor = colors.error;
      badgeIcon = Icons.cancel_outlined;
    } else {
      badgeBgColor = colors.warning.withOpacity(0.12);
      badgeTextColor = colors.warning;
      badgeIcon = Icons.hourglass_bottom_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: badgeBgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeIcon,
            color: badgeTextColor,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            status.labelInArabic,
            style: textStyles.labelMedium.copyWith(
              color: badgeTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  /// Helper to get service icon based on category name.
  IconData _getServiceIcon(String serviceName) {
    switch (serviceName) {
      case 'سباكة':
        return Icons.plumbing_rounded;
      case 'كهرباء':
        return Icons.bolt_rounded;
      case 'نجارة':
        return Icons.handyman_rounded;
      case 'دهانات':
      case 'نقاشة':
        return Icons.format_paint_rounded;
      case 'تكييف وتبريد':
        return Icons.ac_unit_rounded;
      default:
        return Icons.build_rounded;
    }
  }

  /// Formats the DateTime into a readable Arabic text.
  String _formatDate(DateTime date) {
    final months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
