import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';

/// Dio Interceptor that injects mandatory Orbit API Gateway security headers
/// and device identification headers into all outgoing HTTP requests.
class ApiKeyInterceptor extends Interceptor {
  final SecureStorageService _storageService;
  final String _apiKey;

  ApiKeyInterceptor({
    required SecureStorageService storageService,
    String apiKey = ApiConstants.defaultApiKey,
  })  : _storageService = storageService,
        _apiKey = apiKey;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Inject Orbit API Key
    options.headers[ApiConstants.apiKeyHeader] = _apiKey;

    // Inject Platform & Content metadata
    options.headers[ApiConstants.clientPlatformHeader] =
        'flutter_${Platform.operatingSystem}';

    // Inject unique Device Fingerprint for fraud prevention & session tracking
    try {
      final fingerprint = await _storageService.getOrCreateDeviceFingerprint();
      options.headers[ApiConstants.deviceFingerprintHeader] = fingerprint;
    } catch (_) {
      // Non-blocking fallback if fingerprint retrieval encounters an error
    }

    return handler.next(options);
  }
}
