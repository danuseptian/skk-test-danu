import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../services/local_storage_service.dart';
import '../services/secure_storage_service.dart';

part 'app_providers.g.dart';

/// SharedPreferences provider (must be initialized first)
@Riverpod(keepAlive: true)
Future<SharedPreferences> sharedPreferences(Ref ref) async {
  return await SharedPreferences.getInstance();
}

/// LocalStorageService provider for non-sensitive data
@Riverpod(keepAlive: true)
Future<LocalStorageService> localStorageService(Ref ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return LocalStorageService(prefs);
}

/// SecureStorageService provider for sensitive data (tokens)
@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(Ref ref) {
  return SecureStorageService();
}

/// Synchronous SecureStorageService instance for use in ApiClient
/// This requires token to be pre-loaded at app startup
SecureStorageService? _secureStorageInstance;

void initSecureStorageInstance(SecureStorageService service) {
  _secureStorageInstance = service;
}

/// API Client provider with token support
@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  return ApiClient(getToken: () => _secureStorageInstance?.getCachedToken());
}
