import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/services/secure_storage_service.dart';
import '../models/user_model.dart';
import 'auth_datasource.dart';

/// Implementation of AuthLocalDataSource using SecureStorage for tokens
/// and SharedPreferences for non-sensitive data
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;
  final SecureStorageService _secureStorage;

  AuthLocalDataSourceImpl(this._prefs, this._secureStorage);

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _secureStorage.saveToken(accessToken);
    _secureStorage.updateCachedToken(accessToken);
    if (refreshToken != null) {
      await _secureStorage.saveRefreshToken(refreshToken);
    }
  }

  @override
  String? getAccessToken() {
    return _secureStorage.getCachedToken();
  }

  @override
  String? getRefreshToken() {
    // Note: This is async in SecureStorage, but interface expects sync
    // For sync access, we would need to cache refresh token too
    return null;
  }

  @override
  Future<void> saveUser(UserModel user) async {
    final userJson = jsonEncode(user.toJson());
    await _prefs.setString(AppConstants.userKey, userJson);
  }

  @override
  UserModel? getCachedUser() {
    final userJson = _prefs.getString(AppConstants.userKey);
    if (userJson == null) return null;

    try {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return UserModel.fromJson(userMap);
    } catch (e) {
      throw CacheException('Failed to parse cached user data');
    }
  }

  @override
  Future<void> clearAuthData() async {
    await _secureStorage.clearAuthData();
    _secureStorage.updateCachedToken(null);
    await _prefs.remove(AppConstants.userKey);
  }

  @override
  bool isLoggedIn() {
    return getAccessToken() != null;
  }
}
