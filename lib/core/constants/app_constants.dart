/// General Application Constants for Fly & Flourish Student Portal.
///
/// Contains app metadata, network timeout configurations, secure storage keys,
/// shared preferences keys, pagination defaults, and common string limits.
class AppConstants {
  AppConstants._();

  // App Metadata
  static const String appName = 'Fly & Flourish';
  static const String appTagline = 'Your Gateway to Global Education';
  static const String appVersion = '1.0.0';
  static const int appBuildNumber = 1;
  static const String companyName = 'Fly & Flourish Overseas Education';
  static const String supportEmail = 'support@ffoverseas.in';
  static const String websiteUrl = 'https://ffoverseas.in';

  // Network Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  // WebSocket Heartbeat & Reconnection
  static const Duration wsHeartbeatInterval = Duration(seconds: 30);
  static const Duration wsHeartbeatTimeout = Duration(seconds: 10);
  static const Duration wsInitialReconnectDelay = Duration(seconds: 2);
  static const Duration wsMaxReconnectDelay = Duration(seconds: 32);
  static const int wsMaxReconnectAttempts = 10;

  // Secure Storage Keys (Encrypted Key-Value)
  static const String keyAccessToken = 'ff_secure_access_token';
  static const String keyRefreshToken = 'ff_secure_refresh_token';
  static const String keyTokenExpiry = 'ff_secure_token_expiry';
  static const String keyStudentData = 'ff_secure_student_json';
  static const String keyDeviceFingerprint = 'ff_secure_device_fingerprint';
  static const String keyPinCode = 'ff_secure_app_pin';
  static const String keyBiometricEnabled = 'ff_secure_biometric_flag';

  // SharedPreferences Keys (Non-Sensitive App Settings)
  static const String prefKeyThemeMode = 'ff_pref_theme_mode';
  static const String prefKeyLocale = 'ff_pref_locale';
  static const String prefKeyOnboardingComplete = 'ff_pref_onboarding_done';
  static const String prefKeyLastSyncTime = 'ff_pref_last_sync_timestamp';
  static const String prefKeyNotificationsEnabled =
      'ff_pref_notifications_enabled';

  // Pagination & Limits
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  static const int maxDocumentUploadSizeBytes = 25 * 1024 * 1024; // 25 MB
  static const int maxProfileImageSizeBytes = 5 * 1024 * 1024; // 5 MB

  // Supported File Extensions for Documents
  static const List<String> allowedDocumentExtensions = [
    'pdf',
    'doc',
    'docx',
    'jpg',
    'jpeg',
    'png',
  ];

  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];
}
