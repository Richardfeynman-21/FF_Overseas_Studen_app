import 'package:flutter/foundation.dart';

/// Centralized API and Network configuration constants for the Fly & Flourish Student Portal.
///
/// Contains endpoint definitions, headers, and environment-aware base URLs
/// for both the Rust (Axum) core service and Python (FastAPI) catalog/AI service.
class ApiConstants {
  ApiConstants._();

  // Environment Switch
  static const bool isProduction = kReleaseMode;

  // ---------------------------------------------------------------------------
  // Base URLs
  // ---------------------------------------------------------------------------

  /// Rust / Axum Core Service Base URL
  /// Handles: Auth, Student Profile, Applications, Documents, Counselor Chat, Notifications
  static const String rustDevBaseUrl = 'http://10.0.2.2:8080';
  static const String rustLocalBaseUrl = 'http://localhost:8080';
  static const String rustProdBaseUrl = 'https://api.ffoverseas.in';

  static String get rustBaseUrl =>
      isProduction ? rustProdBaseUrl : rustDevBaseUrl;

  /// Python / FastAPI Catalog & AI Service Base URL
  /// Handles: Universities, Courses, Program Finder, AI Assistant
  static const String pythonDevBaseUrl = 'http://10.0.2.2:8000';
  static const String pythonLocalBaseUrl = 'http://localhost:8000';
  static const String pythonProdBaseUrl = 'https://catalog.ffoverseas.in';

  static String get pythonBaseUrl =>
      isProduction ? pythonProdBaseUrl : pythonDevBaseUrl;

  /// WebSocket URL for real-time chat & notifications
  static const String wsDevBaseUrl = 'ws://10.0.2.2:8080/ws/chat';
  static const String wsLocalBaseUrl = 'ws://localhost:8080/ws/chat';
  static const String wsProdBaseUrl = 'wss://api.ffoverseas.in/ws/chat';

  static String get wsBaseUrl => isProduction ? wsProdBaseUrl : wsDevBaseUrl;

  // ---------------------------------------------------------------------------
  // Security & Headers
  // ---------------------------------------------------------------------------

  /// Required API Gateway Header for Orbit security validation
  static const String apiKeyHeader = 'x-orbit-api-key';

  /// Default public client API Key
  static const String defaultApiKey = 'ff_orbit_mobile_student_client_2026_sec';

  /// Bearer token prefix for Authorization header
  static const String bearerPrefix = 'Bearer ';

  /// Device Fingerprint header
  static const String deviceFingerprintHeader = 'x-device-fingerprint';

  /// Client Platform header
  static const String clientPlatformHeader = 'x-client-platform';

  // ---------------------------------------------------------------------------
  // Rust / Axum Endpoints
  // ---------------------------------------------------------------------------

  // Auth Endpoints
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String refreshToken = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String changePassword = '/api/auth/change-password';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendVerification = '/api/auth/resend-verification';

  // Student Profile Endpoints
  static const String studentProfile = '/api/students/me';
  static const String updateProfile = '/api/students/me';
  static const String studentOnboarding = '/api/students/onboarding';
  static const String academicHistory = '/api/students/academic-history';
  static const String testScores = '/api/students/test-scores';
  static const String studyPreferences = '/api/students/preferences';

  // Applications Endpoints
  static const String applications = '/api/applications';
  static String applicationDetail(String id) => '/api/applications/$id';
  static String applicationTimeline(String id) =>
      '/api/applications/$id/timeline';
  static String applicationNotes(String id) => '/api/applications/$id/notes';
  static String submitApplication(String id) => '/api/applications/$id/submit';

  // Documents Endpoints
  static const String documents = '/api/documents';
  static const String uploadDocument = '/api/documents/upload';
  static String documentDetail(String id) => '/api/documents/$id';
  static String documentDownload(String id) => '/api/documents/$id/download';
  static String documentDelete(String id) => '/api/documents/$id';
  static const String documentChecklist = '/api/documents/checklist';

  // Chat & Counselor Endpoints
  static const String chatConversations = '/api/chat/conversations';
  static const String chatMessages = '/api/chat/messages';
  static String conversationMessages(String conversationId) =>
      '/api/chat/conversations/$conversationId/messages';
  static String markMessagesRead(String conversationId) =>
      '/api/chat/conversations/$conversationId/read';
  static const String assignedCounselor = '/api/counselors/assigned';

  // Notifications Endpoints
  static const String notifications = '/api/notifications';
  static const String unreadNotificationCount =
      '/api/notifications/unread-count';
  static String markNotificationRead(String id) =>
      '/api/notifications/$id/read';
  static const String markAllNotificationsRead = '/api/notifications/read-all';

  // ---------------------------------------------------------------------------
  // Python / FastAPI Endpoints
  // ---------------------------------------------------------------------------

  // Universities & Programs (Catalog)
  static const String universities = '/api/v1/universities';
  static String universityDetail(String id) => '/api/v1/universities/$id';
  static const String featuredUniversities = '/api/v1/universities/featured';

  static const String courses = '/api/v1/courses';
  static const String searchCourses = '/api/v1/courses/search';
  static String courseDetail(String id) => '/api/v1/courses/$id';
  static const String courseFilters = '/api/v1/courses/filters';

  static const String countries = '/api/v1/countries';
  static String countryDetail(String code) => '/api/v1/countries/$code';

  // AI Counselor / Public Chat Assistant
  static const String aiChat = '/api/v1/ai/chat';
  static const String aiRecommendCourses = '/api/v1/ai/recommendations';
  static const String aiEligibilityCheck = '/api/v1/ai/eligibility';
  static const String aiSopReview = '/api/v1/ai/sop-review';
}
