import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import '../storage/secure_storage_service.dart';
import 'api_key_interceptor.dart';
import 'auth_interceptor.dart';

/// Provider for the centralized [DioClient] instance
final dioClientProvider = Provider<DioClient>((ref) {
  final storageService = ref.watch(secureStorageServiceProvider);
  return DioClient(storageService: storageService);
});

/// Direct provider for Rust/Axum Dio instance
final rustDioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).rustDio;
});

/// Direct provider for Python/FastAPI Dio instance
final pythonDioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).pythonDio;
});

/// High-performance Dual Dio Network Client supporting:
/// 1. Rust Axum Core Backend (Auth, Profile, Apps, Documents, Chat)
/// 2. Python FastAPI Backend (Universities, Courses, AI Counselor)
///
/// Features typed request wrappers, automated error translation, JWT injection,
/// security gateway header injection, and debug logging.
class DioClient {
  final SecureStorageService _storageService;
  final void Function()? onSessionExpired;

  late final Dio rustDio;
  late final Dio pythonDio;

  DioClient({
    required SecureStorageService storageService,
    this.onSessionExpired,
  }) : _storageService = storageService {
    rustDio = _createDioInstance(
      baseUrl: ApiConstants.rustBaseUrl,
      includeAuth: true,
    );

    pythonDio = _createDioInstance(
      baseUrl: ApiConstants.pythonBaseUrl,
      includeAuth: true,
    );
  }

  Dio _createDioInstance({
    required String baseUrl,
    required bool includeAuth,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        sendTimeout: AppConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );

    // 1. Add API Key & Device Fingerprint Interceptor
    dio.interceptors.add(
      ApiKeyInterceptor(storageService: _storageService),
    );

    // 2. Add Auth & Refresh Interceptor
    if (includeAuth) {
      dio.interceptors.add(
        AuthInterceptor(
          storageService: _storageService,
          onSessionExpired: onSessionExpired,
        ),
      );
    }

    // 3. Add Logger in debug mode
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
        ),
      );
    }

    return dio;
  }

  // ---------------------------------------------------------------------------
  // Generic HTTP Methods with Built-in Error Translation
  // ---------------------------------------------------------------------------

  /// Execute GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      return await client.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Execute POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      return await client.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Execute PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      return await client.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Execute PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      return await client.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Execute DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      return await client.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Multipart File Upload
  Future<Response<T>> uploadFile<T>(
    String path, {
    required File file,
    required String fileFieldName,
    Map<String, dynamic>? extraFields,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      final fileName = file.path.split(Platform.pathSeparator).last;
      final formDataMap = <String, dynamic>{
        fileFieldName: await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
      };

      if (extraFields != null) {
        formDataMap.addAll(extraFields);
      }

      final formData = FormData.fromMap(formDataMap);

      return await client.post<T>(
        path,
        data: formData,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// File Download
  Future<Response> downloadFile(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
    Map<String, dynamic>? queryParameters,
    bool usePythonBackend = false,
  }) async {
    final client = usePythonBackend ? pythonDio : rustDio;
    try {
      return await client.download(
        path,
        savePath,
        queryParameters: queryParameters,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // DioException to Typed AppException Mapping
  // ---------------------------------------------------------------------------

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException(
          message:
              'Connection timed out. Please check your internet connection.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final responseData = error.response?.data;

        if (statusCode == 401 || statusCode == 403) {
          return UnauthorizedException(
            statusCode: statusCode,
            details: responseData,
          );
        }

        if (statusCode == 404) {
          return NotFoundException(
            statusCode: statusCode,
            details: responseData,
          );
        }

        if (statusCode == 422) {
          if (responseData is Map<String, dynamic>) {
            return ApiException.fromJson(responseData, statusCode: statusCode);
          }
          return const ValidationException();
        }

        if (statusCode == 429) {
          return RateLimitException(
            statusCode: statusCode,
            details: responseData,
          );
        }

        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            statusCode: statusCode,
            details: responseData,
          );
        }

        if (responseData is Map<String, dynamic>) {
          return ApiException.fromJson(responseData, statusCode: statusCode);
        }

        return ApiException(
          message: error.message ?? 'Unknown server response error',
          statusCode: statusCode,
          details: responseData,
        );

      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request was cancelled.');

      case DioExceptionType.badCertificate:
        return const NetworkException(
            message: 'SSL Certificate verification failed.');

      case DioExceptionType.unknown:
      default:
        if (error.error is SocketException) {
          return const NetworkException(
            message:
                'No internet connection detected. Please verify your network.',
          );
        }
        return ApiException(
          message: error.message ?? 'An unexpected network error occurred.',
          details: error.error,
        );
    }
  }
}
