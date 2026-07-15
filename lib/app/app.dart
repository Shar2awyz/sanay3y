import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection.dart';
import '../core/theme/theme_cubit.dart';
import '../core/theme/theme_state.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/home/presentation/cubit/categories_cubit.dart';
import '../features/home/presentation/cubit/bookings_cubit.dart';
import 'router.dart';

/// The root application widget.
///
/// It feeds the [ThemeCubit] and [AuthCubit] to the widget tree, enabling dynamic theme
/// updates, authentication states, and local storage state persistence.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) => sl<ThemeCubit>(),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => sl<AuthCubit>(),
        ),
        BlocProvider<CategoriesCubit>(
          create: (_) => sl<CategoriesCubit>()..loadCategories(),
        ),
        BlocProvider<BookingsCubit>(
          create: (_) => sl<BookingsCubit>(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: 'Sanay3e Design System',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: state.themeMode,
            routerConfig: router,
          );
        },
      ),
    );
  }
}

