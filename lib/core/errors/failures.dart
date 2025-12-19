/// Base class for all failures in the application
abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure(this.message, [this.statusCode]);

  @override
  String toString() => 'Failure(message: $message, statusCode: $statusCode)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          statusCode == other.statusCode;

  @override
  int get hashCode => message.hashCode ^ statusCode.hashCode;
}

/// Failure related to server/API errors
class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error occurred. Please try again later.',
    super.statusCode,
  ]);
}

/// Failure related to network/connectivity issues
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

/// Failure related to cache/local storage operations
class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Cache error occurred. Please try again.',
  ]);
}

/// Failure related to authentication
class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'Authentication failed. Please login again.',
    super.statusCode,
  ]);
}

/// Failure related to validation
class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;

  const ValidationFailure([
    super.message = 'Validation failed. Please check your input.',
    this.errors,
  ]);
}

/// Failure when resource is not found
class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'Resource not found.'])
    : super(message, 404);
}

/// Failure related to unauthorized access
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    String message = 'Unauthorized access. Please login.',
  ]) : super(message, 401);
}

/// Failure related to forbidden access
class ForbiddenFailure extends Failure {
  const ForbiddenFailure([String message = 'Access forbidden.'])
    : super(message, 403);
}

/// Failure for unknown/unexpected errors
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
