import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import 'auth_datasource.dart';

/// Implementation of AuthRemoteDataSource using ApiClient
/// Integrated with restapi.adequateshop.com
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
        '/authaccount/login',
        data: {'email': email, 'password': password},
      );

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      // Check for error message from API
      if (data['code'] != null && data['code'] != 0) {
        throw ServerException(data['message']?.toString() ?? 'Login failed');
      }

      return AuthResponse.fromApiResponse(data);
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
        '/authaccount/registration',
        data: {'name': name, 'email': email, 'password': password},
      );

      if (response.data == null) {
        throw const ServerException('Empty response from server');
      }

      final data = response.data!;

      // Check for error message from API
      if (data['code'] != null && data['code'] != 0) {
        throw ServerException(
          data['message']?.toString() ?? 'Registration failed',
        );
      }

      return AuthResponse.fromApiResponse(data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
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
