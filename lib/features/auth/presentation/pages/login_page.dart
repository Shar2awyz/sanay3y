import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme_extensions.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../shared/widgets/auth_shared_widgets/brand_logo.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/auth_shared_widgets/social_sign_in_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

/// The responsive Login page of the application.
///
/// Features input validation, third-party authentication support,
/// and reactive state updates through [AuthCubit].
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final radius = context.radius;
    final textStyles = context.textStyles;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تسجيل الدخول بنجاح!')),
              );
              context.go('/');
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: colors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: spacing.xl),
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.mobileBreakpoint,
                  ),
                  decoration: MediaQuery.sizeOf(context).width >= AppDimensions.mobileBreakpoint
                      ? BoxDecoration(
                          color: colors.card,
                          borderRadius: radius.large,
                          boxShadow: [context.shadows.low],
                          border: Border.all(color: colors.divider),
                        )
                      : null,
                  padding: MediaQuery.sizeOf(context).width >= AppDimensions.mobileBreakpoint
                      ? EdgeInsets.all(spacing.xl)
                      : EdgeInsets.zero,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Center(child: BrandLogo(size: 100)),
                        SizedBox(height: spacing.md),
                        Text(
                          'تسجيل الدخول',
                          style: textStyles.headlineMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.sm),
                        Text(
                          'مرحباً بك مجدداً في تطبيق SANY3Y',
                          style: textStyles.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.xl),

                        // Email Field
                        CustomTextField(
                          labelText: 'البريد الإلكتروني',
                          hintText: 'example@mail.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !isLoading,
                          prefixIcon: const Icon(Icons.email_outlined),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال البريد الإلكتروني';
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                              return 'يرجى إدخال بريد إلكتروني صحيح';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: spacing.md),

                        // Password Field
                        CustomTextField(
                          labelText: 'كلمة المرور',
                          hintText: '••••••••',
                          controller: _passwordController,
                          isPassword: true,
                          enabled: !isLoading,
                          prefixIcon: const Icon(Icons.lock_outline),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال كلمة المرور';
                            }
                            if (value.length < 6) {
                              return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: spacing.lg),

                        // Submit Button
                        CustomButton(
                          text: 'تسجيل الدخول',
                          backgroundColor: const Color(0xFFF59E0B), // Brand yellow/orange
                          textColor: const Color(0xFF0F172A),       // Slate 900
                          isLoading: isLoading,
                          onPressed: _submitForm,
                        ),
                        SizedBox(height: spacing.lg),

                        // Divider OR
                        Row(
                          children: [
                            Expanded(child: Divider(color: colors.divider)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: spacing.md),
                              child: Text(
                                'أو',
                                style: textStyles.bodyMedium.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: colors.divider)),
                          ],
                        ),
                        SizedBox(height: spacing.lg),

                        // Google Sign In Button
                        SocialSignInButton(
                          text: 'تسجيل دخول بحساب Google',
                          isLoading: isLoading,
                          onPressed: () {
                            context.read<AuthCubit>().signInWithGoogle();
                          },
                        ),
                        SizedBox(height: spacing.xl),

                        // Register Switcher
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'ليس لديك حساب؟ ',
                              style: textStyles.bodyMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () {
                                context.pushReplacement('/register');
                              },
                              child: Text(
                                'إنشاء حساب',
                                style: textStyles.bodyMedium.copyWith(
                                  color: const Color(0xFFF59E0B), // Brand Gold
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
