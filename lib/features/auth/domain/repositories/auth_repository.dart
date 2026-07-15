import 'package:supabase_flutter/supabase_flutter.dart';

/// The contract defining authentication behaviors in the domain layer.
abstract class AuthRepository {
  /// Registers a user using their email, password, full name, and mobile number.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });

  /// Authenticates a user using email/password.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  });

  /// Triggers a Google OAuth sign-in flow.
  Future<void> signInWithGoogle();

  /// Logs the user out of their session.
  Future<void> signOut();

  /// Retrieves the currently authenticated Supabase user profile.
  User? get currentUser;

  /// Stream of authentication state changes.
  Stream<AuthState> get authStateChanges;
}
