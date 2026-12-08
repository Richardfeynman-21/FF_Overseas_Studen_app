import 'dart:async';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';

/// Dio Interceptor responsible for:
/// 1. Injecting JWT Bearer Authorization header into authenticated requests.
/// 2. Intercepting 401 Unauthorized responses.
/// 3. Executing synchronized token rotation against Rust backend `/api/auth/refresh`.
/// 4. Seamlessly retrying original failed requests with fresh tokens.
/// 5. Triggering session logout callback if refresh token is invalid or expired.
class AuthInterceptor extends QueuedInterceptor {
  final SecureStorageService _storageService;
  final Dio _refreshDio;
  final void Function()? onSessionExpired;

  bool _isRefreshing = false;
  Completer<String?>? _refreshCompleter;

  AuthInterceptor({
    required SecureStorageService storageService,
    Dio? refreshDio,
    this.onSessionExpired,
  })  : _storageService = storageService,
        _refreshDio = refreshDio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.rustBaseUrl,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  ApiConstants.apiKeyHeader: ApiConstants.defaultApiKey,
                },
              ),
            );

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Check if endpoint is public/unprotected
    final isPublicEndpoint = _isPublicEndpoint(options.path);

    if (!isPublicEndpoint) {
      final token = await _storageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = '${ApiConstants.bearerPrefix}$token';
      }
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized errors
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;

      // Avoid infinite loop if refresh endpoint or login endpoint itself 401s
      if (_isAuthEndpoint(requestOptions.path)) {
        return handler.next(err);
      }

      // Check if already retried with fresh token
      final isRetried = requestOptions.extra['isRetried'] == true;
      if (isRetried) {
        return handler.next(err);
      }

      try {
        final newAccessToken = await _executeTokenRefresh();

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          // Clone request options with new token and retry
          requestOptions.headers['Authorization'] =
              '${ApiConstants.bearerPrefix}$newAccessToken';
          requestOptions.extra['isRetried'] = true;

          final retryDio = Dio(
            BaseOptions(
              baseUrl: requestOptions.baseUrl,
              headers: requestOptions.headers,
              connectTimeout: requestOptions.connectTimeout,
              receiveTimeout: requestOptions.receiveTimeout,
              sendTimeout: requestOptions.sendTimeout,
              responseType: requestOptions.responseType,
              contentType: requestOptions.contentType,
              validateStatus: requestOptions.validateStatus,
            ),
          );

          final response = await retryDio.request(
            requestOptions.path,
            data: requestOptions.data,
            queryParameters: requestOptions.queryParameters,
            options: Options(
              method: requestOptions.method,
              headers: requestOptions.headers,
              extra: requestOptions.extra,
            ),
          );

          return handler.resolve(response);
        } else {
          // Token refresh failed, purge session
          await _handleSessionExpiry();
          return handler.next(err);
        }
      } catch (refreshErr) {
        await _handleSessionExpiry();
        return handler.next(err);
      }
    }

    return handler.next(err);
  }

  /// Thread-safe synchronized token refresh mechanism
  Future<String?> _executeTokenRefresh() async {
    if (_isRefreshing) {
      // Return future of ongoing refresh
      return _refreshCompleter?.future;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _refreshCompleter?.complete(null);
        return null;
      }

      final response = await _refreshDio.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : <String, dynamic>{};

        final newAccessToken = data['access_token'] as String? ??
            data['accessToken'] as String? ??
            data['token'] as String?;
        final newRefreshToken = data['refresh_token'] as String? ??
            data['refreshToken'] as String? ??
            refreshToken;

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await _storageService.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );

          _refreshCompleter?.complete(newAccessToken);
          return newAccessToken;
        }
      }

      _refreshCompleter?.complete(null);
      return null;
    } catch (e) {
      _refreshCompleter?.complete(null);
      return null;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _handleSessionExpiry() async {
    await _storageService.clearTokens();
    onSessionExpired?.call();
  }

  bool _isPublicEndpoint(String path) {
    return path == ApiConstants.login ||
        path == ApiConstants.register ||
        path == ApiConstants.forgotPassword ||
        path == ApiConstants.resetPassword ||
        path == ApiConstants.refreshToken ||
        path == ApiConstants.universities ||
        path == ApiConstants.featuredUniversities ||
        path == ApiConstants.courses ||
        path == ApiConstants.searchCourses ||
        path == ApiConstants.countries;
  }

  bool _isAuthEndpoint(String path) {
    return path == ApiConstants.login ||
        path == ApiConstants.refreshToken ||
        path == ApiConstants.register;
  }
}
