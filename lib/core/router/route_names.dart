/// Route Path and Name Constants for FF Overseas Student Portal
class AppRoutes {
  AppRoutes._();

  // Root & Auth Paths
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Shell Tabs Paths
  static const String dashboard = '/dashboard';
  static const String universities = '/universities';
  static const String applications = '/applications';
  static const String chat = '/chat';
  static const String profile = '/profile';

  // Nested / Detail Paths
  static const String universityDetail = '/universities/:id';
  static const String applicationDetail = '/applications/:id';
  static const String newApplication = '/applications/new';
  static const String vault = '/vault';
  static const String chatRoom = '/chat/:roomId';
  static const String aiChat = '/ai-chat';
  static const String changePassword = '/change-password';
  static const String visa = '/visa';
  static const String consultation = '/consultation';
  static const String refer = '/refer';

  // Route Names (for named navigation)
  static const String splashName = 'splash';
  static const String loginName = 'login';
  static const String registerName = 'register';
  static const String forgotPasswordName = 'forgot-password';

  static const String dashboardName = 'dashboard';
  static const String universitiesName = 'universities';
  static const String universityDetailName = 'university-detail';
  static const String applicationsName = 'applications';
  static const String applicationDetailName = 'application-detail';
  static const String newApplicationName = 'new-application';
  static const String vaultName = 'vault';
  static const String chatName = 'chat';
  static const String chatRoomName = 'chat-room';
  static const String aiChatName = 'ai-chat';
  static const String profileName = 'profile';
  static const String changePasswordName = 'change-password';
  static const String visaName = 'visa';
  static const String consultationName = 'consultation';
  static const String referName = 'refer';

  // Helper builders for parameterized paths
  static String universityDetailPath(String id) => '/universities/$id';
  static String applicationDetailPath(String id) => '/applications/$id';
  static String chatRoomPath(String roomId) => '/chat/$roomId';
}
