/// Application-wide constants
abstract class AppConstants {
  // App Info
  static const String appName = 'SKK Test Danu';
  static const String appVersion = '1.0.0';

  // API
  // Use 10.0.2.2 for Android Emulator, localhost for iOS Simulator/Web/Desktop
  static String get baseUrl {
    // Use remote backend provided by user
    return 'https://skk-be-danu.up.railway.app';
  }

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String localeKey = 'locale';

  // Remember Me Keys
  static const String rememberMeKey = 'remember_me';
  static const String savedEmailKey = 'saved_email';
  static const String savedPasswordKey = 'saved_password';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}
