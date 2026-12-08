import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/student_model.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Global provider for authentication state management.
///
/// Provides [AuthNotifier] as a [StateNotifier] producing [AuthState] values.
/// Used by the router guard and UI widgets to react to auth changes.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository: repository);
});

/// Convenience provider exposing only the current [Student] when authenticated.
///
/// Returns `null` when the user is not authenticated.
final currentStudentProvider = Provider<Student?>((ref) {
  final authState = ref.watch(authProvider);
  if (authState is AuthAuthenticated) {
    return authState.student;
  }
  return null;
});

/// Convenience provider that returns `true` when the user is authenticated.
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider) is AuthAuthenticated;
});

/// [StateNotifier] managing the full authentication lifecycle.
///
/// Supports:
/// - Email/password login and registration
/// - Silent auto-login from persisted tokens on app start
/// - Logout with server-side invalidation + local session wipe
/// - Profile refresh for the authenticated student
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier({required AuthRepository repository})
      : _repository = repository,
        super(const AuthInitial());

  /// Checks for persisted tokens and validates by fetching the current student profile.
  ///
  /// Should be called once on app startup. Transitions to [AuthAuthenticated]
  /// if tokens are valid, or [AuthUnauthenticated] if no session exists.
  Future<void> checkAuthStatus() async {
    state = const AuthLoading();

    final result = await _repository.getCurrentStudent();
    result.when(
      success: (student) {
        state = AuthAuthenticated(student: student);
      },
      error: (_) {
        state = const AuthUnauthenticated();
      },
    );
  }

  /// Authenticates with email and password.
  ///
  /// On success, transitions to [AuthAuthenticated].
  /// On failure, transitions to [AuthError] with a user-friendly message.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();

    final result = await _repository.login(
      email: email,
      password: password,
    );
    result.when(
      success: (response) {
        state = AuthAuthenticated(student: response.student);
      },
      error: (failure) {
        state = AuthError(message: failure.message);
      },
    );
  }

  /// Registers a new student account.
  ///
  /// On success, transitions to [AuthAuthenticated].
  /// On failure, transitions to [AuthError] with a user-friendly message.
  Future<void> register({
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
    state = const AuthLoading();

    final result = await _repository.register(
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
    result.when(
      success: (response) {
        state = AuthAuthenticated(student: response.student);
      },
      error: (failure) {
        state = AuthError(message: failure.message);
      },
    );
  }

  /// Logs out the current user.
  ///
  /// Always transitions to [AuthUnauthenticated], even if the server-side
  /// logout request fails (local session is always cleared).
  Future<void> logout() async {
    state = const AuthLoading();
    await _repository.logout();
    state = const AuthUnauthenticated();
  }

  /// Signs into the local demo student session without requiring a live backend.
  void continueAsDemo() {
    state = const AuthAuthenticated(
      student: Student(
        id: 'stu_demo_001',
        email: 'aarav.sharma@student.ffoverseas.in',
        firstName: 'Aarav',
        lastName: 'Sharma',
        preferredDestination: 'United Kingdom',
        preferredDegreeLevel: 'Master of Science',
        preferredIntake: 'Fall 2026',
        emailVerified: true,
        status: 'active',
      ),
    );
  }

  /// Refreshes the authenticated student's profile from the server.
  ///
  /// Only works when currently in [AuthAuthenticated] state.
  /// On failure, retains the existing authenticated state.
  Future<void> refreshProfile() async {
    if (state is! AuthAuthenticated) return;

    final result = await _repository.getCurrentStudent();
    result.when(
      success: (student) {
        state = AuthAuthenticated(student: student);
      },
      error: (_) {
        // Keep existing authenticated state on profile refresh failure
      },
    );
  }

  /// Sends a password reset email.
  ///
  /// Does not change auth state on success. Sets [AuthError] on failure.
  Future<bool> forgotPassword({required String email}) async {
    final result = await _repository.forgotPassword(email: email);
    return result.when(
      success: (_) => true,
      error: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  /// Changes the authenticated user's password.
  ///
  /// Returns `true` on success, `false` on failure.
  /// Does not change auth state on success.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.when(
      success: (_) => true,
      error: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }
}
