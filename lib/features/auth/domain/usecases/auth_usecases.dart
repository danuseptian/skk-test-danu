import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case for user login
class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase(this._repository);

  /// Execute login with email and password
  Future<Either<Failure, User>> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}

/// Use case for user registration
class RegisterUseCase {
  final AuthRepository _repository;

  const RegisterUseCase(this._repository);

  /// Execute registration with user details
  Future<Either<Failure, User>> call({
    required String email,
    required String password,
    required String name,
  }) {
    return _repository.register(email: email, password: password, name: name);
  }
}

/// Use case for user logout
class LogoutUseCase {
  final AuthRepository _repository;

  const LogoutUseCase(this._repository);

  /// Execute logout
  Future<Either<Failure, void>> call() {
    return _repository.logout();
  }
}

/// Use case for getting current user
class GetCurrentUserUseCase {
  final AuthRepository _repository;

  const GetCurrentUserUseCase(this._repository);

  /// Get the currently authenticated user
  Future<Either<Failure, User?>> call() {
    return _repository.getCurrentUser();
  }
}

/// Use case for forgot password
class ForgotPasswordUseCase {
  final AuthRepository _repository;

  const ForgotPasswordUseCase(this._repository);

  /// Request password reset email
  Future<Either<Failure, void>> call(String email) {
    return _repository.forgotPassword(email);
  }
}
