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
    final getCurrentUser = ref.read(getCurrentUserUseCaseProvider);
    final result = await getCurrentUser();

    result.fold((failure) => state = const AuthUnauthenticated(), (user) {
      if (user != null) {
        state = AuthAuthenticated(user);
      } else {
        state = const AuthUnauthenticated();
      }
    });
  }

  /// Login with email and password
  Future<void> login({required String email, required String password}) async {
    state = const AuthLoading();

    final loginUseCase = ref.read(loginUseCaseProvider);
    final result = await loginUseCase(email: email, password: password);

    result.fold(
      (failure) => state = AuthError(failure.message),
      (user) => state = AuthAuthenticated(user),
    );
  }

  /// Register new user
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AuthLoading();

    final registerUseCase = ref.read(registerUseCaseProvider);
    final result = await registerUseCase(
      email: email,
      password: password,
      name: name,
    );

    result.fold(
      (failure) => state = AuthError(failure.message),
      (user) => state = AuthAuthenticated(user),
    );
  }

  /// Logout current user
  Future<void> logout() async {
    state = const AuthLoading();

    final logoutUseCase = ref.read(logoutUseCaseProvider);
    await logoutUseCase();

    state = const AuthUnauthenticated();
  }

  /// Clear error and return to unauthenticated state
  void clearError() {
    if (state is AuthError) {
      state = const AuthUnauthenticated();
    }
  }
}
