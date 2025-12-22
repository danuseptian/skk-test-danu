import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants/app_constants.dart';

/// Service for secure storage operations using flutter_secure_storage
/// Used for storing sensitive data like tokens
class SecureStorageService {
  final FlutterSecureStorage _secureStorage;

  SecureStorageService({FlutterSecureStorage? secureStorage})
    : _secureStorage =
          secureStorage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  // Generic operations
  Future<void> write(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<void> delete(String key) async {
    await _secureStorage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _secureStorage.deleteAll();
  }

  Future<bool> containsKey(String key) async {
    return await _secureStorage.containsKey(key: key);
  }

  Future<Map<String, String>> readAll() async {
    return await _secureStorage.readAll();
  }

  // Token operations
  Future<void> saveToken(String token) async {
    await write(AppConstants.tokenKey, token);
  }

  Future<String?> getToken() async {
    return await read(AppConstants.tokenKey);
  }

  Future<void> removeToken() async {
    await delete(AppConstants.tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await write(AppConstants.refreshTokenKey, token);
  }

  Future<String?> getRefreshToken() async {
    return await read(AppConstants.refreshTokenKey);
  }

  Future<void> removeRefreshToken() async {
    await delete(AppConstants.refreshTokenKey);
  }

  // Clear all auth data
  Future<void> clearAuthData() async {
    await removeToken();
    await removeRefreshToken();
  }

  /// Synchronously get cached token (for interceptor use)
  /// This requires the token to be pre-loaded
  String? _cachedToken;

  String? getCachedToken() => _cachedToken;

  Future<void> loadToken() async {
    _cachedToken = await getToken();
  }

  void updateCachedToken(String? token) {
    _cachedToken = token;
  }
}
