import 'package:supabase_flutter/supabase_flutter.dart';

/// Represents the authentication state structure.
abstract class AuthState {
  const AuthState();
}

/// Initial state of the authentication module.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// State emitted while performing authentication tasks (e.g. logging in).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// State emitted when the user is successfully authenticated.
class Authenticated extends AuthState {
  final User user;
  const Authenticated(this.user);
}

/// State emitted when the user is not authenticated/logged out.
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// State emitted when an error occurs during an auth operation.
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}
