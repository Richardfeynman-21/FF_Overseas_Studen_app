import 'student_model.dart';

/// Response model for login and register API calls.
///
/// Contains JWT access/refresh token pair and the authenticated student's profile.
class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final Student student;

  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.student,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
      student: Student.fromJson(
        json['student'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'student': student.toJson(),
    };
  }

  @override
  String toString() =>
      'LoginResponse(student: ${student.email}, hasTokens: ${accessToken.isNotEmpty})';
}
