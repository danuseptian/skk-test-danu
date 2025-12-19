import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Application logger for debugging and error tracking
abstract class AppLogger {
  /// Log debug message
  static void debug(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(message, name: tag ?? 'DEBUG', time: DateTime.now());
    }
  }

  /// Log info message
  static void info(String message, {String? tag}) {
    developer.log(message, name: tag ?? 'INFO', time: DateTime.now());
  }

  /// Log warning message
  static void warning(String message, {String? tag}) {
    developer.log(
      message,
      name: tag ?? 'WARNING',
      time: DateTime.now(),
      level: 900,
    );
  }

  /// Log error message
  static void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: tag ?? 'ERROR',
      time: DateTime.now(),
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log API request
  static void apiRequest({
    required String method,
    required String url,
    Map<String, dynamic>? headers,
    dynamic body,
  }) {
    if (kDebugMode) {
      developer.log(
        '''
╔══════════════════════════════════════════════════════════════
║ API REQUEST
╠══════════════════════════════════════════════════════════════
║ Method: $method
║ URL: $url
║ Headers: $headers
║ Body: $body
╚══════════════════════════════════════════════════════════════
''',
        name: 'API',
        time: DateTime.now(),
      );
    }
  }

  /// Log API response
  static void apiResponse({
    required int statusCode,
    required String url,
    dynamic data,
    Duration? duration,
  }) {
    if (kDebugMode) {
      developer.log(
        '''
╔══════════════════════════════════════════════════════════════
║ API RESPONSE
╠══════════════════════════════════════════════════════════════
║ Status: $statusCode
║ URL: $url
║ Duration: ${duration?.inMilliseconds ?? 'N/A'}ms
║ Data: $data
╚══════════════════════════════════════════════════════════════
''',
        name: 'API',
        time: DateTime.now(),
      );
    }
  }

  /// Log API error
  static void apiError({
    required String url,
    required Object error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      '''
╔══════════════════════════════════════════════════════════════
║ API ERROR
╠══════════════════════════════════════════════════════════════
║ URL: $url
║ Error: $error
╚══════════════════════════════════════════════════════════════
''',
      name: 'API',
      time: DateTime.now(),
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log navigation event
  static void navigation(String route, {Map<String, dynamic>? params}) {
    if (kDebugMode) {
      developer.log(
        'Navigating to: $route ${params != null ? '| Params: $params' : ''}',
        name: 'NAV',
        time: DateTime.now(),
      );
    }
  }

  /// Log state change
  static void state(String message, {String? stateName}) {
    if (kDebugMode) {
      developer.log(message, name: stateName ?? 'STATE', time: DateTime.now());
    }
  }
}
