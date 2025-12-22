import 'package:dio/dio.dart';

/// Auth Interceptor for adding Bearer token to requests
class AuthInterceptor extends Interceptor {
  final String? Function()? _getToken;

  AuthInterceptor({String? Function()? getToken}) : _getToken = getToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add Bearer token if available
    final token = _getToken?.call();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }
}

/// API Interceptor for handling request/response modifications
class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add common headers or modify request before sending
    // Example: Add timestamp to all requests
    options.queryParameters['timestamp'] =
        DateTime.now().millisecondsSinceEpoch;

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Handle successful response
    // Example: Transform response data if needed
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle errors globally
    super.onError(err, handler);
  }
}

/// Interceptor for handling token refresh
class TokenRefreshInterceptor extends QueuedInterceptor {
  final Dio _dio;
  final Future<String?> Function() _getToken;
  final Future<String?> Function() _refreshToken;
  final void Function() _onTokenExpired;

  TokenRefreshInterceptor({
    required Dio dio,
    required Future<String?> Function() getToken,
    required Future<String?> Function() refreshToken,
    required void Function() onTokenExpired,
  }) : _dio = dio,
       _getToken = getToken,
       _refreshToken = refreshToken,
       _onTokenExpired = onTokenExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        // Try to refresh the token
        final newToken = await _refreshToken();

        if (newToken != null) {
          // Retry the request with the new token
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';

          final response = await _dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } else {
          // Token refresh failed, logout user
          _onTokenExpired();
        }
      } catch (_) {
        // Token refresh failed, logout user
        _onTokenExpired();
      }
    }

    super.onError(err, handler);
  }
}
