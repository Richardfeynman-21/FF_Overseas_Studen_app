import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';
import '../models/student_model.dart';
import '../models/token_model.dart';

/// Provider for [AuthRemoteDataSource] using the existing [DioClient].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthRemoteDataSource(dioClient: dioClient);
});

/// Remote data source for all authentication and student profile API operations.
///
/// Uses the Rust/Axum backend via [DioClient] for login, registration,
/// password management, token refresh, and student profile retrieval.
class AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSource({required DioClient dioClient}) : _dioClient = dioClient;

  /// Authenticates a student with email and password.
  ///
  /// Returns a [LoginResponse] containing JWT tokens and student profile.
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.login,
      data: {
        'email': email,
        'password': password,
      },
    );
    return LoginResponse.fromJson(response.data as Map<String, dynamic>);
  }

  /// Registers a new student account.
  ///
  /// Returns a [LoginResponse] containing JWT tokens and student profile.
  Future<LoginResponse> register({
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
    final body = <String, dynamic>{
      'email': email,
      'password': password,
      'first_name': firstName,
      'last_name': lastName,
    };

    if (phone != null) body['phone'] = phone;
    if (country != null) body['country'] = country;
    if (preferredDestination != null) {
      body['preferred_destination'] = preferredDestination;
    }
    if (preferredDegreeLevel != null) {
      body['preferred_degree_level'] = preferredDegreeLevel;
    }
    if (preferredIntake != null) body['preferred_intake'] = preferredIntake;

    final response = await _dioClient.post(
      ApiConstants.register,
      data: body,
    );
    return LoginResponse.fromJson(response.data as Map<String, dynamic>);
  }

  /// Sends a password reset email to the specified address.
  Future<void> forgotPassword({required String email}) async {
    await _dioClient.post(
      ApiConstants.forgotPassword,
      data: {'email': email},
    );
  }

  /// Rotates an expired access token using the refresh token.
  ///
  /// Returns a new [TokenPair] with fresh access and refresh tokens.
  Future<TokenPair> refreshToken({required String refreshToken}) async {
    final response = await _dioClient.post(
      ApiConstants.refreshToken,
      data: {'refresh_token': refreshToken},
    );
    return TokenPair.fromJson(response.data as Map<String, dynamic>);
  }

  /// Invalidates the current session on the server.
  Future<void> logout() async {
    await _dioClient.post(ApiConstants.logout);
  }

  /// Retrieves the authenticated student's profile from `/api/students/me`.
  Future<Student> getCurrentStudent() async {
    final response = await _dioClient.get(ApiConstants.studentProfile);
    return Student.fromJson(response.data as Map<String, dynamic>);
  }

  /// Changes the authenticated student's password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dioClient.post(
      ApiConstants.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }
}
