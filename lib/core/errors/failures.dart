import 'exceptions.dart';

/// Base Failure class used across Domain and Presentation layers in Clean Architecture.
///
/// Converts low-level [AppException] instances into user-friendly or domain-level error entities.
abstract class Failure {
  final String message;
  final int? statusCode;
  final dynamic details;

  const Failure({
    required this.message,
    this.statusCode,
    this.details,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          statusCode == other.statusCode;

  @override
  int get hashCode => message.hashCode ^ statusCode.hashCode;

  @override
  String toString() =>
      '$runtimeType(message: $message, statusCode: $statusCode)';
}

/// Generic API Failure representing structured backend errors
class ApiFailure extends Failure {
  final String? errorCode;

  const ApiFailure({
    required super.message,
    super.statusCode,
    super.details,
    this.errorCode,
  });

  factory ApiFailure.fromException(ApiException exception) {
    return ApiFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
      errorCode: exception.errorCode,
    );
  }
}

/// Authentication and Authorization Failure
class AuthFailure extends Failure {
  final bool isTokenExpired;

  const AuthFailure({
    required super.message,
    super.statusCode = 401,
    super.details,
    this.isTokenExpired = false,
  });

  factory AuthFailure.fromException(UnauthorizedException exception) {
    return AuthFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
      isTokenExpired: exception.isTokenExpired,
    );
  }
}

/// Network Connectivity Failure
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message =
        'Network connection unavailable. Please check your WiFi or mobile data.',
    super.statusCode,
    super.details,
  });

  factory NetworkFailure.fromException(NetworkException exception) {
    return NetworkFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
    );
  }
}

/// Server / Internal Infrastructure Failure
class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'The server encountered an error. Please try again later.',
    super.statusCode = 500,
    super.details,
  });

  factory ServerFailure.fromException(ServerException exception) {
    return ServerFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
    );
  }
}

/// Local Storage / Cache Failure
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Unable to read or write local cached information.',
    super.statusCode,
    super.details,
  });

  factory CacheFailure.fromException(CacheException exception) {
    return CacheFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
    );
  }
}

/// Real-time WebSocket Messaging Failure
class WebSocketFailure extends Failure {
  final int? closeCode;
  final String? closeReason;

  const WebSocketFailure({
    required super.message,
    super.statusCode,
    super.details,
    this.closeCode,
    this.closeReason,
  });

  factory WebSocketFailure.fromException(WebSocketException exception) {
    return WebSocketFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
      closeCode: exception.closeCode,
      closeReason: exception.closeReason,
    );
  }
}

/// Form / Input Validation Failure
class ValidationFailure extends Failure {
  final Map<String, List<String>> fieldErrors;

  const ValidationFailure({
    required super.message,
    this.fieldErrors = const {},
    super.statusCode = 422,
    super.details,
  });

  factory ValidationFailure.fromException(ValidationException exception) {
    return ValidationFailure(
      message: exception.message,
      fieldErrors: exception.fieldErrors,
      statusCode: exception.statusCode,
      details: exception.details,
    );
  }
}

/// Resource Not Found Failure
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'The requested data was not found.',
    super.statusCode = 404,
    super.details,
  });

  factory NotFoundFailure.fromException(NotFoundException exception) {
    return NotFoundFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
    );
  }
}

/// Rate Limit Exceeded Failure
class RateLimitFailure extends Failure {
  final Duration? retryAfter;

  const RateLimitFailure({
    super.message = 'Too many requests. Please wait a moment before retrying.',
    super.statusCode = 429,
    super.details,
    this.retryAfter,
  });

  factory RateLimitFailure.fromException(RateLimitException exception) {
    return RateLimitFailure(
      message: exception.message,
      statusCode: exception.statusCode,
      details: exception.details,
      retryAfter: exception.retryAfter,
    );
  }
}
