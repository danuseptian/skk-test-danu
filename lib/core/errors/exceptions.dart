/// Base class for all exceptions in the application
abstract class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  const AppException(this.message, [this.statusCode, this.originalError]);

  @override
  String toString() =>
      'AppException(message: $message, statusCode: $statusCode)';
}

/// Exception for server/API errors
class ServerException extends AppException {
  const ServerException([
    super.message = 'Server error occurred',
    super.statusCode,
    super.originalError,
  ]);
}

/// Exception for network/connectivity issues
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection',
    super.statusCode,
    super.originalError,
  ]);
}

/// Exception for cache/local storage operations
class CacheException extends AppException {
  const CacheException([
    super.message = 'Cache error occurred',
    super.statusCode,
    super.originalError,
  ]);
}

/// Exception for authentication errors
class AuthException extends AppException {
  const AuthException([
    super.message = 'Authentication failed',
    super.statusCode,
    super.originalError,
  ]);
}

/// Exception for validation errors
class ValidationException extends AppException {
  final Map<String, List<String>>? errors;

  const ValidationException([
    super.message = 'Validation failed',
    this.errors,
    super.statusCode,
    super.originalError,
  ]);
}

/// Exception when resource is not found
class NotFoundException extends AppException {
  const NotFoundException([String message = 'Resource not found'])
    : super(message, 404);
}

/// Exception for unauthorized access
class UnauthorizedException extends AppException {
  const UnauthorizedException([String message = 'Unauthorized access'])
    : super(message, 401);
}

/// Exception for forbidden access
class ForbiddenException extends AppException {
  const ForbiddenException([String message = 'Access forbidden'])
    : super(message, 403);
}

/// Exception for timeout errors
class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'Request timed out',
    super.statusCode,
    super.originalError,
  ]);
}
