/// Core Application Exceptions representing low-level errors from network,
/// storage, auth, and WebSocket subsystems.
library;

abstract class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  const AppException({
    required this.message,
    this.statusCode,
    this.details,
  });

  @override
  String toString() =>
      '$runtimeType(message: $message, statusCode: $statusCode, details: $details)';
}

/// Thrown when the remote API responds with an explicit error structure (4xx, 5xx, validation errors)
class ApiException extends AppException {
  final String? errorCode;

  const ApiException({
    required super.message,
    super.statusCode,
    super.details,
    this.errorCode,
  });

  factory ApiException.fromJson(Map<String, dynamic> json, {int? statusCode}) {
    final message = json['message'] as String? ??
        json['error'] as String? ??
        json['detail'] as String? ??
        'An unexpected API error occurred.';
    final errorCode = json['code'] as String? ?? json['error_code'] as String?;
    return ApiException(
      message: message,
      statusCode: statusCode,
      details: json['errors'] ?? json['details'] ?? json,
      errorCode: errorCode,
    );
  }
}

/// Thrown when an authentication or authorization failure occurs (401, 403, expired tokens)
class UnauthorizedException extends AppException {
  final bool isTokenExpired;

  const UnauthorizedException({
    super.message = 'Unauthorized: Access token expired or invalid.',
    super.statusCode = 401,
    super.details,
    this.isTokenExpired = true,
  });
}

/// Thrown when network connectivity fails (DNS resolution, connection timeout, offline)
class NetworkException extends AppException {
  const NetworkException({
    super.message =
        'Unable to connect. Please check your internet connection and try again.',
    super.statusCode,
    super.details,
  });
}

/// Thrown when remote server throws a 500, 502, 503 or unexpected internal server error
class ServerException extends AppException {
  const ServerException({
    super.message =
        'Internal server error. Our engineering team has been notified.',
    super.statusCode = 500,
    super.details,
  });
}

/// Thrown when secure storage or shared preferences reading/writing fails
class CacheException extends AppException {
  const CacheException({
    super.message = 'Failed to read or write local cached data.',
    super.statusCode,
    super.details,
  });
}

/// Thrown when WebSocket connection fails, disconnects unexpectedly, or receives malformed data
class WebSocketException extends AppException {
  final int? closeCode;
  final String? closeReason;

  const WebSocketException({
    required super.message,
    super.statusCode,
    super.details,
    this.closeCode,
    this.closeReason,
  });
}

/// Thrown when request payload fails client-side validation before sending
class ValidationException extends AppException {
  final Map<String, List<String>> fieldErrors;

  const ValidationException({
    super.message = 'Validation failed for one or more fields.',
    this.fieldErrors = const {},
    super.statusCode = 422,
    super.details,
  });
}

/// Thrown when a requested resource is not found (404)
class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.statusCode = 404,
    super.details,
  });
}

/// Thrown when request is rate limited (429)
class RateLimitException extends AppException {
  final Duration? retryAfter;

  const RateLimitException({
    super.message =
        'Too many requests. Please slow down and try again shortly.',
    super.statusCode = 429,
    super.details,
    this.retryAfter,
  });
}
