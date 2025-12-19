import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Service for local storage operations using SharedPreferences
class LocalStorageService {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  // String operations
  Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  // Int operations
  Future<bool> setInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  // Double operations
  Future<bool> setDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  // Bool operations
  Future<bool> setBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  // StringList operations
  Future<bool> setStringList(String key, List<String> value) async {
    return await _prefs.setStringList(key, value);
  }

  List<String>? getStringList(String key) {
    return _prefs.getStringList(key);
  }

  // Remove and clear
  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  Future<bool> clear() async {
    return await _prefs.clear();
  }

  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  // Token operations
  Future<bool> saveToken(String token) async {
    return await setString(AppConstants.tokenKey, token);
  }

  String? getToken() {
    return getString(AppConstants.tokenKey);
  }

  Future<bool> removeToken() async {
    return await remove(AppConstants.tokenKey);
  }

  Future<bool> saveRefreshToken(String token) async {
    return await setString(AppConstants.refreshTokenKey, token);
  }

  String? getRefreshToken() {
    return getString(AppConstants.refreshTokenKey);
  }

  Future<bool> removeRefreshToken() async {
    return await remove(AppConstants.refreshTokenKey);
  }

  // Clear auth data
  Future<void> clearAuthData() async {
    await removeToken();
    await removeRefreshToken();
    await remove(AppConstants.userKey);
  }

  // Remember Me operations
  Future<bool> setRememberMe(bool value) async {
    return await setBool(AppConstants.rememberMeKey, value);
  }

  bool getRememberMe() {
    return getBool(AppConstants.rememberMeKey) ?? false;
  }

  Future<bool> saveLoginCredentials({
    required String email,
    required String password,
  }) async {
    final emailSaved = await setString(AppConstants.savedEmailKey, email);
    final passwordSaved = await setString(
      AppConstants.savedPasswordKey,
      password,
    );
    return emailSaved && passwordSaved;
  }

  String? getSavedEmail() {
    return getString(AppConstants.savedEmailKey);
  }

  String? getSavedPassword() {
    return getString(AppConstants.savedPasswordKey);
  }

  Future<void> clearLoginCredentials() async {
    await remove(AppConstants.rememberMeKey);
    await remove(AppConstants.savedEmailKey);
    await remove(AppConstants.savedPasswordKey);
  }

  /// Get saved credentials as a map if Remember Me is enabled
  Map<String, String>? getSavedCredentials() {
    if (getRememberMe()) {
      final email = getSavedEmail();
      final password = getSavedPassword();
      if (email != null && password != null) {
        return {'email': email, 'password': password};
      }
    }
    return null;
  }
}
