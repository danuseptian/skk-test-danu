import '../models/user_model.dart';

/// Abstract class for auth remote data source
abstract class AuthRemoteDataSource {
  /// Login with email and password
  Future<AuthResponse> login({required String email, required String password});

  /// Register new user
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
  });

  /// Logout current user
  Future<void> logout();

  /// Get current user profile
  Future<UserModel> getCurrentUser();

  /// Refresh token
  Future<AuthResponse> refreshToken(String refreshToken);

  /// Request password reset
  Future<void> forgotPassword(String email);

  /// Reset password
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });
}

/// Abstract class for auth local data source
abstract class AuthLocalDataSource {
  /// Save auth tokens
  Future<void> saveTokens({required String accessToken, String? refreshToken});

  /// Get access token
  String? getAccessToken();

  /// Get refresh token
  String? getRefreshToken();

  /// Save user data
  Future<void> saveUser(UserModel user);

  /// Get cached user
  UserModel? getCachedUser();

  /// Clear all auth data
  Future<void> clearAuthData();

  /// Check if user is logged in
  bool isLoggedIn();
}
