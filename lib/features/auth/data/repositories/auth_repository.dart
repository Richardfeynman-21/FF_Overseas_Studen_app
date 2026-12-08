import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response_model.dart';
import '../models/student_model.dart';
import '../models/token_model.dart';

/// Provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authRemoteDataSourceProvider);
  final storageService = ref.watch(secureStorageServiceProvider);
  return AuthRepository(
    dataSource: dataSource,
    storageService: storageService,
  );
});

/// Result wrapper providing a clean success/failure contract for the presentation layer.
///
/// Eliminates the need for external Either/dartz dependencies while providing
/// exhaustive pattern matching.
class Result<T> {
  final T? data;
  final Failure? failure;

  const Result._({this.data, this.failure});

  factory Result.success(T data) => Result._(data: data);
  factory Result.error(Failure failure) => Result._(failure: failure);

  bool get isSuccess => failure == null;
  bool get isError => failure != null;

  /// Pattern-match on the result to handle both success and error cases.
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) error,
  }) {
    if (isSuccess) {
      return success(data as T);
    }
    return error(failure!);
  }
}

/// Repository encapsulating authentication business logic.
///
/// Provides error-safe wrappers around [AuthRemoteDataSource] operations,
/// translating low-level [AppException]s into domain [Failure]s.
/// Automatically manages token persistence on login/register/logout.
class AuthRepository {
  final AuthRemoteDataSource _dataSource;
  final SecureStorageService _storageService;

  AuthRepository({
    required AuthRemoteDataSource dataSource,
    required SecureStorageService storageService,
  })  : _dataSource = dataSource,
        _storageService = storageService;

  /// Authenticates a student and persists tokens on success.
  Future<Result<LoginResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dataSource.login(
        email: email,
        password: password,
      );
      await _persistAuthData(response);
      return Result.success(response);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'An unexpected error occurred: $e'),
      );
    }
  }

  /// Registers a new student and persists tokens on success.
  Future<Result<LoginResponse>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    String? country,
    String? preferredDestination,
    String? preferredDegreeLevel,
    String? preferredIntake,
  }) async {
    try {
      final response = await _dataSource.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        country: country,
        preferredDestination: preferredDestination,
        preferredDegreeLevel: preferredDegreeLevel,
        preferredIntake: preferredIntake,
      );
      await _persistAuthData(response);
      return Result.success(response);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'An unexpected error occurred: $e'),
      );
    }
  }

  /// Sends password reset email.
  Future<Result<void>> forgotPassword({required String email}) async {
    try {
      await _dataSource.forgotPassword(email: email);
      return Result.success(null);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'An unexpected error occurred: $e'),
      );
    }
  }

  /// Refreshes the access token and persists the new token pair.
  Future<Result<TokenPair>> refreshToken() async {
    try {
      final currentRefreshToken = await _storageService.getRefreshToken();
      if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
        return Result.error(
          const AuthFailure(message: 'No refresh token available.'),
        );
      }
      final tokenPair = await _dataSource.refreshToken(
        refreshToken: currentRefreshToken,
      );
      await _storageService.saveTokens(
        accessToken: tokenPair.accessToken,
        refreshToken: tokenPair.refreshToken,
      );
      return Result.success(tokenPair);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'An unexpected error occurred: $e'),
      );
    }
  }

  /// Logs out the student, clearing all persisted session data immediately.
  Future<Result<void>> logout() async {
    // Best-effort server-side session invalidation without blocking UI/navigation
    // when running offline or against an unreachable dev backend.
    _dataSource.logout().timeout(const Duration(seconds: 2)).then(
          (_) {},
          onError: (_) {},
        );
    try {
      await _storageService.wipeSession();
      return Result.success(null);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'Failed to clear local session: $e'),
      );
    }
  }

  /// Fetches the authenticated student's profile.
  Future<Result<Student>> getCurrentStudent() async {
    try {
      final student = await _dataSource.getCurrentStudent();
      // Cache student data locally for offline display
      await _storageService.saveStudentData(student.toJson());
      return Result.success(student);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'An unexpected error occurred: $e'),
      );
    }
  }

  /// Changes the student's password.
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return Result.success(null);
    } on AppException catch (e) {
      return Result.error(_mapExceptionToFailure(e));
    } catch (e) {
      return Result.error(
        ApiFailure(message: 'An unexpected error occurred: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Private Helpers
  // ---------------------------------------------------------------------------

  /// Persists tokens and student data from a successful login/register response.
  Future<void> _persistAuthData(LoginResponse response) async {
    await _storageService.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await _storageService.saveStudentData(response.student.toJson());
  }

  /// Maps typed [AppException] subclasses to their corresponding [Failure].
  Failure _mapExceptionToFailure(AppException exception) {
    if (exception is UnauthorizedException) {
      return AuthFailure.fromException(exception);
    } else if (exception is NetworkException) {
      return NetworkFailure.fromException(exception);
    } else if (exception is ServerException) {
      return ServerFailure.fromException(exception);
    } else if (exception is ValidationException) {
      return ValidationFailure.fromException(exception);
    } else if (exception is NotFoundException) {
      return NotFoundFailure.fromException(exception);
    } else if (exception is CacheException) {
      return CacheFailure.fromException(exception);
    } else if (exception is RateLimitException) {
      return RateLimitFailure.fromException(exception);
    } else if (exception is ApiException) {
      return ApiFailure.fromException(exception);
    }
    return ApiFailure(
      message: exception.message,
      statusCode: exception.statusCode,
    );
  }
}
