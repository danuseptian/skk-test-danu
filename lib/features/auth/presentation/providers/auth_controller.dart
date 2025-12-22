import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/user.dart';
import 'auth_providers.dart';

part 'auth_controller.g.dart';

/// Auth state using sealed class for exhaustive pattern matching
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final User user;
  const AuthAuthenticated(this.user);
}

class AuthRegistered extends AuthState {
  final String? message;
  const AuthRegistered([this.message]);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

/// Auth controller using AsyncNotifier pattern
@riverpod
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    // Check initial auth state
    _checkAuthStatus();
    return const AuthInitial();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final getCurrentUser = await ref.read(
        getCurrentUserUseCaseProvider.future,
      );
      final result = await getCurrentUser();

      result.fold((failure) => state = const AuthUnauthenticated(), (user) {
        if (user != null) {
          state = AuthAuthenticated(user);
        } else {
          state = const AuthUnauthenticated();
        }
      });
    } catch (e) {
      state = const AuthUnauthenticated();
    }
  }

  /// Login with email and password
  Future<void> login({required String email, required String password}) async {
    state = const AuthLoading();

    try {
      final loginUseCase = await ref.read(loginUseCaseProvider.future);
      final result = await loginUseCase(email: email, password: password);

      result.fold(
        (failure) => state = AuthError(failure.message),
        (user) => state = AuthAuthenticated(user),
      );
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// Register new user
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AuthLoading();

    try {
      final registerUseCase = await ref.read(registerUseCaseProvider.future);
      final result = await registerUseCase(
        email: email,
        password: password,
        name: name,
      );

      result.fold(
        (failure) => state = AuthError(failure.message),
        (user) => state = AuthRegistered('Registration successful'),
      );
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// Logout current user
  Future<void> logout() async {
    state = const AuthLoading();

    try {
      final logoutUseCase = await ref.read(logoutUseCaseProvider.future);
      await logoutUseCase();
      state = const AuthUnauthenticated();
    } catch (e) {
      state = const AuthUnauthenticated();
    }
  }

  /// Clear error and return to unauthenticated state
  void clearError() {
    if (state is AuthError) {
      state = const AuthUnauthenticated();
    }
  }
}
