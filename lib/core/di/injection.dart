import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/theme_local_datasource.dart';
import '../theme/theme_repository.dart';
import '../theme/theme_repository_impl.dart';
import '../theme/theme_cubit.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../shared/repositories/category_repository.dart';
import '../../shared/repositories/category_repository_impl.dart';
import '../../shared/repositories/craftsman_repository.dart';
import '../../shared/repositories/craftsman_repository_impl.dart';
import '../../shared/repositories/showcase_repository.dart';
import '../../shared/repositories/showcase_repository_impl.dart';
import '../../shared/repositories/booking_repository.dart';
import '../../shared/repositories/booking_repository_impl.dart';
import '../../features/home/presentation/cubit/categories_cubit.dart';
import '../../features/craftsmen/presentation/cubit/craftsmen_cubit.dart';
import '../../features/showcase/presentation/cubit/showcase_cubit.dart';
import '../../features/home/presentation/cubit/bookings_cubit.dart';

/// The global service locator instance.
final GetIt sl = GetIt.instance;

/// Initializes all application dependencies via GetIt.
Future<void> initDependencies() async {
  // ----------------------------------------------------
  // External Dependencies
  // ----------------------------------------------------
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // ----------------------------------------------------
  // Theme Feature Module
  // ----------------------------------------------------
  sl.registerLazySingleton<ThemeLocalDatasource>(
    () => ThemeLocalDatasourceImpl(sl<SharedPreferences>()),
  );

  sl.registerLazySingleton<ThemeRepository>(
    () => ThemeRepositoryImpl(sl<ThemeLocalDatasource>()),
  );

  sl.registerFactory<ThemeCubit>(
    () => ThemeCubit(sl<ThemeRepository>()),
  );

  // ----------------------------------------------------
  // Auth Feature Module
  // ----------------------------------------------------
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<SupabaseClient>()),
  );

  sl.registerFactory<AuthCubit>(
    () => AuthCubit(sl<AuthRepository>()),
  );

  // ----------------------------------------------------
  // Categories & Craftsmen Shared Modules
  // ----------------------------------------------------
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<CraftsmanRepository>(
    () => CraftsmanRepositoryImpl(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<ShowcaseRepository>(
    () => ShowcaseRepositoryImpl(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(sl<SupabaseClient>()),
  );

  sl.registerFactory<CategoriesCubit>(
    () => CategoriesCubit(sl<CategoryRepository>()),
  );

  sl.registerFactory<CraftsmenCubit>(
    () => CraftsmenCubit(sl<CraftsmanRepository>()),
  );

  sl.registerFactory<ShowcaseCubit>(
    () => ShowcaseCubit(sl<ShowcaseRepository>()),
  );

  sl.registerFactory<BookingsCubit>(
    () => BookingsCubit(sl<BookingRepository>()),
  );
}

