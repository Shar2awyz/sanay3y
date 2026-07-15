import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/bottom_nav_bar/animated_bubble_bottom_bar.dart';
import '../../../craftsmen/presentation/cubit/craftsmen_cubit.dart';
import '../widgets/home_view.dart';
import '../widgets/categories_view.dart';
import '../widgets/activities_view.dart';

/// The central shell page of the application that manages tabs.
///
/// Combines [HomeView], [CategoriesView], and styled placeholders for
/// Requests, Messages, and Profile, controlled by the custom [AnimatedBubbleBottomBar].
class DashboardPage extends StatefulWidget {
  final int initialTab;
  const DashboardPage({super.key, this.initialTab = 0});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant DashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      setState(() {
        _currentIndex = widget.initialTab;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // The list of tab views
    final List<Widget> children = [
      // 0. Home
      BlocProvider<CraftsmenCubit>(
        create: (_) => sl<CraftsmenCubit>()..loadTopRatedCraftsmen(),
        child: HomeView(
          onTabChange: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        ),
      ),
      // 1. Requests
      const ActivitiesView(),
      // 2. Categories
      CategoriesView(
        onBackPress: () {
          setState(() {
            _currentIndex = 0; // Go back to Home tab
          });
        },
      ),
      // 3. Messages
      const MessagesPlaceholderView(),
      // 4. Profile
      const ProfilePlaceholderView(),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: children,
      ),
      bottomNavigationBar: AnimatedBubbleBottomBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}


/// A premium placeholder view for the Messages Tab (الرسائل).
class MessagesPlaceholderView extends StatelessWidget {
  const MessagesPlaceholderView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'الرسائل المباشرة',
            style: textStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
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
                    Icons.forum_outlined,
                    color: colors.warning,
                    size: 64,
                  ),
                ),
                SizedBox(height: spacing.lg),
                Text(
                  'صندوق الرسائل فارغ',
                  style: textStyles.headlineMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: spacing.sm),
                Text(
                  'تواصل مع الفنيين والحرفيين مباشرة بعد حجز الخدمة وسوف تظهر المحادثات هنا.',
                  style: textStyles.bodyLarge.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A premium placeholder view for the Profile Tab (حسابي).
class ProfilePlaceholderView extends StatelessWidget {
  const ProfilePlaceholderView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'الملف الشخصي',
            style: textStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            children: [
              SizedBox(height: spacing.md),
              // User Avatar
              const CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(
                  'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
                ),
              ),
              SizedBox(height: spacing.md),
              Text(
                'عبد الرحمن الشركاوي',
                style: textStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                'sharkawy@mail.com',
                style: textStyles.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: spacing.lg),

              // Menu Items
              _buildMenuTile(
                context,
                icon: Icons.person_outline,
                title: 'تعديل البيانات الشخصية',
              ),
              _buildMenuTile(
                context,
                icon: Icons.location_on_outlined,
                title: 'العناوين المحفوظة',
              ),
              _buildMenuTile(
                context,
                icon: Icons.payment_outlined,
                title: 'طرق الدفع المحفوظة',
              ),
              _buildMenuTile(
                context,
                icon: Icons.shield_outlined,
                title: 'الأمان والخصوصية',
              ),
              _buildMenuTile(
                context,
                icon: Icons.logout_rounded,
                title: 'تسجيل الخروج',
                textColor: colors.error,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Color? textColor,
  }) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final radius = context.radius;

    return Container(
      margin: EdgeInsets.only(bottom: spacing.sm),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: radius.medium,
        border: Border.all(color: colors.divider),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: textColor ?? colors.warning,
        ),
        title: Text(
          title,
          style: textStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: textColor ?? colors.textPrimary,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_left_rounded,
          size: 20,
        ),
        onTap: () {},
      ),
    );
  }
}
