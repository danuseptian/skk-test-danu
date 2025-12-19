import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';
import 'auth_datasource.dart';

/// Implementation of AuthLocalDataSource using SharedPreferences
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;

  AuthLocalDataSourceImpl(this._prefs);

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _prefs.setString(AppConstants.tokenKey, accessToken);
    if (refreshToken != null) {
      await _prefs.setString(AppConstants.refreshTokenKey, refreshToken);
    }
  }

  @override
  String? getAccessToken() {
    return _prefs.getString(AppConstants.tokenKey);
  }

  @override
  String? getRefreshToken() {
    return _prefs.getString(AppConstants.refreshTokenKey);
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
    await _prefs.remove(AppConstants.tokenKey);
    await _prefs.remove(AppConstants.refreshTokenKey);
    await _prefs.remove(AppConstants.userKey);
  }

  @override
  bool isLoggedIn() {
    return getAccessToken() != null;
  }
}
