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

/// The responsive Registration/Sign-Up page of the application.
///
/// Collects user details (Name, Phone, Email, Password) with inline validation,
/// and registers the client using [AuthCubit].
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            fullName: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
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
                const SnackBar(content: Text('تم إنشاء الحساب بنجاح!')),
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
                        const Center(child: BrandLogo(size: 90)),
                        SizedBox(height: spacing.sm),
                        Text(
                          'إنشاء حساب جديد',
                          style: textStyles.headlineMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.xs),
                        Text(
                          'مرحباً بك! انضم إلينا اليوم',
                          style: textStyles.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.lg),

                        // Full Name Field
                        CustomTextField(
                          labelText: 'الاسم الكامل',
                          hintText: 'عبد الرحمن الشركاوي',
                          controller: _nameController,
                          enabled: !isLoading,
                          prefixIcon: const Icon(Icons.person_outline),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال الاسم الكامل';
                            }
                            if (value.trim().split(' ').length < 2) {
                              return 'يرجى إدخال الاسم الثنائي على الأقل';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: spacing.md),

                        // Mobile Number Field
                        CustomTextField(
                          labelText: 'رقم الموبايل',
                          hintText: '01xxxxxxxxx',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          enabled: !isLoading,
                          prefixIcon: const Icon(Icons.phone_android_outlined),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال رقم الموبايل';
                            }
                            // Basic Egyptian mobile number format check or generic digits check
                            if (!RegExp(r'^[0-9+]{10,15}$').hasMatch(value.trim())) {
                              return 'يرجى إدخال رقم موبايل صحيح';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: spacing.md),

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
                          text: 'إنشاء الحساب',
                          backgroundColor: const Color(0xFFF59E0B), // Brand yellow/orange
                          textColor: const Color(0xFF0F172A),       // Slate 900
                          isLoading: isLoading,
                          onPressed: _submitForm,
                        ),
                        SizedBox(height: spacing.md),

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
                        SizedBox(height: spacing.md),

                        // Google Sign In Button
                        SocialSignInButton(
                          text: 'تسجيل دخول بحساب Google',
                          isLoading: isLoading,
                          onPressed: () {
                            context.read<AuthCubit>().signInWithGoogle();
                          },
                        ),
                        SizedBox(height: spacing.lg),

                        // Login Switcher
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'لديك حساب بالفعل؟ ',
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
                                context.pushReplacement('/login');
                              },
                              child: Text(
                                'تسجيل الدخول',
                                style: textStyles.bodyMedium.copyWith(
                                  color: const Color(0xFFF59E0B), // Brand Gold
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing.md),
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
