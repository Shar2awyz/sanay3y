import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../shared/widgets/auth_shared_widgets/brand_logo.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/responsive_layout.dart';

/// The welcome splash / introduction screen of the application.
///
/// Features RTL layout by default (Arabic language) and renders a responsive view:
/// - Mobile: Centered branding, logo, and quick links.
/// - Tablet/Web: Split screen showing key features on the left and form options on the right.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: ResponsiveLayout(
          mobile: WelcomeMobileView(),
          tablet: WelcomeTabletView(),
        ),
      ),
    );
  }
}

/// The mobile presentation layout for the welcome page.
class WelcomeMobileView extends StatelessWidget {
  const WelcomeMobileView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: spacing.xl, vertical: spacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BrandLogo(size: 140),
              SizedBox(height: spacing.lg),
              Text(
                'SANY3Y',
                style: textStyles.displayMedium.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colors.textPrimary,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: spacing.xs),
              Text(
                'كل الحرفيين في مكان واحد',
                style: textStyles.bodyLarge.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: spacing.xxl),
              CustomButton(
                text: 'تسجيل الدخول',
                backgroundColor: const Color(0xFFF59E0B), // Brand yellow/orange
                textColor: const Color(0xFF0F172A),       // Slate 900
                onPressed: () => context.push('/login'),
              ),
              SizedBox(height: spacing.md),
              CustomButton(
                text: 'إنشاء حساب جديد',
                isOutlined: true,
                backgroundColor: const Color(0xFFF59E0B), // Outlined brand color
                textColor: const Color(0xFFF59E0B),
                onPressed: () => context.push('/register'),
              ),
              SizedBox(height: spacing.xl),
              CustomButton(
                text: 'تخطي والدخول كزائر',
                isText: true,
                textColor: colors.textSecondary,
                onPressed: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tablet / wide screen presentation layout for the welcome page.
class WelcomeTabletView extends StatelessWidget {
  const WelcomeTabletView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;

    return Row(
      children: [
        // Left Column: Key features panel (40% width)
        Expanded(
          flex: 4,
          child: Container(
            color: const Color(0xFF0F172A), // Slate 900 dark background
            child: const WelcomeFeaturesPanel(),
          ),
        ),
        // Right Column: Form option buttons (60% width)
        Expanded(
          flex: 6,
          child: Container(
            color: colors.background,
            padding: EdgeInsets.symmetric(horizontal: spacing.xxl),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const BrandLogo(size: 160),
                    SizedBox(height: spacing.xl),
                    CustomButton(
                      text: 'تسجيل الدخول',
                      backgroundColor: const Color(0xFFF59E0B), // Brand yellow/orange
                      textColor: const Color(0xFF0F172A),       // Slate 900
                      onPressed: () => context.push('/login'),
                    ),
                    SizedBox(height: spacing.md),
                    CustomButton(
                      text: 'إنشاء حساب جديد',
                      isOutlined: true,
                      backgroundColor: const Color(0xFFF59E0B),
                      textColor: const Color(0xFFF59E0B),
                      onPressed: () => context.push('/register'),
                    ),
                    SizedBox(height: spacing.xl),
                    CustomButton(
                      text: 'تخطي والدخول كزائر',
                      isText: true,
                      textColor: colors.textSecondary,
                      onPressed: () => context.go('/'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Panel listing the main application features, styled with the dark theme.
class WelcomeFeaturesPanel extends StatelessWidget {
  const WelcomeFeaturesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final features = [
      'حجز سريع وسهل خلال دقائق',
      'عمالة موثوقة ومراجعات حقيقية ومصنفة',
      'أسعار واضحة ومقارنة شاملة بين الحرفيين',
      'تتبع مباشر لموقع الفني ومحادثة فورية',
      'ضمان معتمد على جودة الخدمة والصيانة',
      'تقدير تكلفة الصيانة بالذكاء الاصطناعي',
      'سجل رقمي متكامل لصيانة المنزل',
    ];

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const BrandLogo(size: 100),
            SizedBox(height: spacing.lg),
            Text(
              'المميزات الرئيسية',
              style: textStyles.headlineMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xl),
            ...features.map((feature) {
              return Padding(
                padding: EdgeInsets.only(bottom: spacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFFF59E0B), // Brand Gold
                      size: 24,
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Text(
                        feature,
                        style: textStyles.bodyLarge.copyWith(
                          color: const Color(0xFF94A3B8), // Muted grey
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
