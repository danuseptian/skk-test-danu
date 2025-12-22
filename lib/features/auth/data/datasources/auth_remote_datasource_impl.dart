import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import 'auth_datasource.dart';

/// Implementation of AuthRemoteDataSource using ApiClient
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/signin',
        data: {'email': email, 'password': password},
      );

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      // If API returns a root-level token (simple signin)
      if (data.containsKey('token') && data['token'] is String) {
        final token = data['token'] as String;
        // Return AuthResponse with empty user and token
        return AuthResponse(
          user: const UserModel(id: '', email: '', name: ''),
          accessToken: token,
          message: data['message'] as String?,
          success: true,
        );
      }

      // If API follows nested { success, data: { user, token } }
      if (data['success'] == true) {
        return AuthResponse.fromSignupResponse(data);
      }

      // Fallback to generic parser
      return AuthResponse.fromApiResponse(data);
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/signup',
        data: {'email': email, 'password': password, 'fullName': name},
      );

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      // If API returns only a message (user registered), return empty AuthResponse
      if (data.containsKey('message') &&
          (data.length == 1 || data['token'] == null)) {
        return AuthResponse(
          user: const UserModel(id: '', email: '', name: ''),
          accessToken: '',
          message: data['message'] as String?,
          success: data['success'] as bool? ?? true,
        );
      }

      // If nested format present
      if (data['success'] == true) {
        return AuthResponse.fromSignupResponse(data);
      }

      // Fallback
      return AuthResponse.fromApiResponse(data);
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Handle Dio exceptions for signup API errors
  Never _handleDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;

    if (responseData is Map<String, dynamic>) {
      final message = responseData['message'] as String?;
      final errors = responseData['errors'] as List<dynamic>?;

      // Handle 400 - Validation Error
      if (statusCode == 400 && errors != null) {
        final validationErrors = <String, List<String>>{};
        for (final error in errors) {
          final field = error['field'] as String? ?? 'general';
          final errorMessage =
              error['message'] as String? ?? 'Validation error';
          validationErrors.putIfAbsent(field, () => []).add(errorMessage);
        }
        throw ValidationException(
          message ?? 'Validation error',
          validationErrors,
          statusCode,
        );
      }

      // Handle 401 - Invalid credentials
      if (statusCode == 401) {
        throw UnauthorizedException(message ?? 'Email atau password salah');
      }

      // Handle 403 - Account inactive
      if (statusCode == 403) {
        throw ForbiddenException(message ?? 'Akun tidak aktif');
      }

      // Handle 409 - Conflict (e.g., email already exists)
      if (statusCode == 409) {
        throw ServerException(message ?? 'Email sudah terdaftar', statusCode);
      }

      // Handle other errors with message
      if (message != null) {
        throw ServerException(message, statusCode);
      }
    }

    // Handle based on status code
    switch (statusCode) {
      case 400:
        throw const ValidationException('Request tidak valid');
      case 401:
        throw const UnauthorizedException('Email atau password salah');
      case 403:
        throw const ForbiddenException('Akun tidak aktif');
      case 404:
        throw const NotFoundException('Resource not found');
      case 409:
        throw const ServerException('Email sudah terdaftar', 409);
      case 500:
        throw const ServerException('Server error', 500);
      default:
        throw ServerException(
          e.message ?? 'Network error occurred',
          statusCode,
        );
    }
  }

  @override
  Future<void> logout() async {
    // This API doesn't have logout endpoint, just clear local data
  }

  @override
  Future<UserModel> getCurrentUser() async {
    // This API doesn't have a get current user endpoint
    // In real implementation, we would cache the user data from login
    throw const ServerException('Get current user not supported by this API');
  }

  @override
  Future<AuthResponse> refreshToken(String refreshToken) async {
    // This API doesn't support refresh token
    throw const ServerException('Refresh token not supported by this API');
  }

  @override
  Future<void> forgotPassword(String email) async {
    // This API doesn't have forgot password endpoint
    throw const ServerException('Forgot password not supported by this API');
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    // This API doesn't have reset password endpoint
    throw const ServerException('Reset password not supported by this API');
  }
}
