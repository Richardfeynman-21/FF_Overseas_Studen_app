import '../../data/models/student_model.dart';

/// Sealed class representing all possible authentication states.
///
/// Enables exhaustive `switch` pattern matching in the presentation layer.
sealed class AuthState {
  const AuthState();
}

/// Initial state before any auth check has been performed.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state while an auth operation (login, register, check) is in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Authenticated state with the logged-in student's profile data.
class AuthAuthenticated extends AuthState {
  final Student student;

  const AuthAuthenticated({required this.student});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthAuthenticated &&
          runtimeType == other.runtimeType &&
          student == other.student;

  @override
  int get hashCode => student.hashCode;
}

/// Unauthenticated state — no valid session exists.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Error state with a user-facing message describing what went wrong.
class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthError &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => message.hashCode;
}
