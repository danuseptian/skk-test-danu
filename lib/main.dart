import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'shared/providers/app_providers.dart';
import 'shared/services/local_storage_service.dart';
import 'shared/services/secure_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Initialize LocalStorageService for non-sensitive data
  final localStorageService = LocalStorageService(sharedPreferences);

  // Initialize SecureStorageService for sensitive data (tokens)
  final secureStorageService = SecureStorageService();
  await secureStorageService.loadToken(); // Pre-load token for sync access
  initSecureStorageInstance(secureStorageService);

  runApp(
    ProviderScope(
      overrides: [
        // Override the provider with the already-initialized instance
        sharedPreferencesProvider.overrideWith((_) async => sharedPreferences),
        localStorageServiceProvider.overrideWith(
          (_) async => localStorageService,
        ),
        secureStorageServiceProvider.overrideWith((_) => secureStorageService),
      ],
      child: const App(),
    ),
  );
}
