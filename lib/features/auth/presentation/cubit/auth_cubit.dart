import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Cubit orchestration for authentication logic.
///
/// Triggers sign-in, registration, and log-outs, while maintaining active
/// subscriptions to track the persistent auth state of the client.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription? _authSubscription;

  AuthCubit(this._authRepository) : super(const AuthInitial()) {
    _checkCurrentUser();
    _subscribeToAuthChanges();
  }

  void _checkCurrentUser() {
    final user = _authRepository.currentUser;
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(const Unauthenticated());
    }
  }

  void _subscribeToAuthChanges() {
    _authSubscription = _authRepository.authStateChanges.listen((state) {
      final user = state.session?.user;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated());
      }
    });
  }

  /// Attempts to authenticate with email and password.
  Future<void> signIn({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      await _authRepository.signIn(email: email, password: password);
    } catch (e) {
      emit(AuthError(_parseError(e)));
    }
  }

  /// Attempts to sign up a new user with custom profile metadata fields.
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    emit(const AuthLoading());
    try {
      await _authRepository.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      );
    } catch (e) {
      emit(AuthError(_parseError(e)));
    }
  }

  /// Initiates external Google Sign-In.
  Future<void> signInWithGoogle() async {
    emit(const AuthLoading());
    try {
      await _authRepository.signInWithGoogle();
    } catch (e) {
      emit(AuthError(_parseError(e)));
    }
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    emit(const AuthLoading());
    try {
      await _authRepository.signOut();
    } catch (e) {
      emit(AuthError(_parseError(e)));
    }
  }

  String _parseError(dynamic error) {
    // Formulate a user-friendly error message, extracting details from Supabase exceptions if present.
    final rawMsg = error.toString();
    if (rawMsg.contains('invalid-credential') || rawMsg.contains('Invalid login credentials')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (rawMsg.contains('Email already in use') || rawMsg.contains('User already exists')) {
      return 'This email is already registered. Try logging in.';
    }
    return rawMsg.replaceFirst('Exception: ', '').replaceFirst('AuthException: ', '');
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
