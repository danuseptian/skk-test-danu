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
}
