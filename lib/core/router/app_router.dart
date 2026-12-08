import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/applications/presentation/screens/application_detail_screen.dart';
import '../../features/applications/presentation/screens/applications_screen.dart';
import '../../features/applications/presentation/screens/new_application_screen.dart';
import '../../features/chat/presentation/screens/dual_chat_screen.dart';
import '../../features/consultation/presentation/screens/consultation_booking_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/referrals/presentation/screens/referrals_hub_screen.dart';
import '../../features/vault/presentation/screens/vault_screen.dart';
import '../../features/visa/presentation/screens/visa_center_screen.dart';
import '../../features/universities/presentation/screens/universities_screen.dart';
import '../../features/universities/presentation/screens/university_detail_screen.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/error_widget.dart';
import 'route_names.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final dashboardNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'dashboardNav');
final universitiesNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'universitiesNav');
final applicationsNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'applicationsNav');
final chatNavigatorKey = 
    GlobalKey<NavigatorState>(debugLabel: 'chatNav');
final profileNavigatorKey =  
    GlobalKey<NavigatorState>(debugLabel: 'profileNav');

/// Auth-unprotected routes that do NOT require a valid session.
const _publicPaths = <String>{
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

/// Notifies [GoRouter] to re-evaluate redirects when [authProvider] changes
/// without recreating the router instance or resetting navigation state.
class _RouterAuthRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Riverpod provider exposing the GoRouter instance with auth-aware redirect.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterAuthRefreshNotifier();
  ref.listen<AuthState>(authProvider, (_, __) {
    refreshNotifier.refresh();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    refreshListenable: refreshNotifier,
    debugLogDiagnostics: false,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: ErrorView(
        title: '404 - Page Not Found',
        message: 'The page "${state.uri.toString()}" could not be found.',
        retryButtonText: 'Go to Dashboard',
        onRetry: () => context.go(AppRoutes.dashboard),
      ),
    ),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isAuthenticated = authState is AuthAuthenticated;
      final currentPath = state.uri.path;
      final isPublicRoute = _publicPaths.contains(currentPath);

      // Still loading or initial — don't redirect yet.
      if (authState is AuthLoading || authState is AuthInitial) {
        return null;
      }

      // Not authenticated and trying to access a protected route → login.
      if (!isAuthenticated && !isPublicRoute) {
        return AppRoutes.login;
      }

      // Authenticated but on a public auth page → redirect to dashboard.
      if (isAuthenticated && isPublicRoute) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      // -----------------------------------------------------------------------
      // AUTH ROUTES (Outside Shell)
      // -----------------------------------------------------------------------
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // -----------------------------------------------------------------------
      // ROOT / SPLASH REDIRECT
      // -----------------------------------------------------------------------
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        redirect: (context, state) => AppRoutes.dashboard,
      ),

      // -----------------------------------------------------------------------
      // 5-TAB BOTTOM NAVIGATION SHELL
      // -----------------------------------------------------------------------
      StatefulShellRoute(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        navigatorContainerBuilder: (context, navigationShell, children) {
          return AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          // Branch 0: Dashboard
          StatefulShellBranch(
            navigatorKey: dashboardNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),

          // Branch 1: Universities
          StatefulShellBranch(
            navigatorKey: universitiesNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.universities,
                name: AppRoutes.universitiesName,
                builder: (context, state) => const UniversitiesScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: AppRoutes.universityDetailName,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return UniversityDetailScreen(universityId: id);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 2: Applications
          StatefulShellBranch(
            navigatorKey: applicationsNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.applications,
                name: AppRoutes.applicationsName,
                builder: (context, state) => const ApplicationsScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    name: AppRoutes.newApplicationName,
                    builder: (context, state) => const NewApplicationScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    name: AppRoutes.applicationDetailName,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return ApplicationDetailScreen(applicationId: id);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 3: Chat
          StatefulShellBranch(
            navigatorKey: chatNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.chat,
                name: AppRoutes.chatName,
                builder: (context, state) => const DualChatScreen(),
                routes: [
                  GoRoute(
                    path: 'ai-chat',
                    name: AppRoutes.aiChatName,
                    builder: (context, state) =>
                        const DualChatScreen(initialThread: 'ai'),
                  ),
                  GoRoute(
                    path: ':roomId',
                    name: AppRoutes.chatRoomName,
                    builder: (context, state) =>
                        const DualChatScreen(initialThread: 'counselor'),
                  ),
                ],
              ),
            ],
          ),

          // Branch 4: Profile
          StatefulShellBranch(
            navigatorKey: profileNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'vault',
                    name: AppRoutes.vaultName,
                    builder: (context, state) => const VaultScreen(),
                  ),
                  GoRoute(
                    path: 'visa',
                    name: AppRoutes.visaName,
                    builder: (context, state) => const VisaCenterScreen(),
                  ),
                  GoRoute(
                    path: 'consultation',
                    name: AppRoutes.consultationName,
                    builder: (context, state) =>
                        const ConsultationBookingScreen(),
                  ),
                  GoRoute(
                    path: 'refer',
                    name: AppRoutes.referName,
                    builder: (context, state) => const ReferralsHubScreen(),
                  ),
                  GoRoute(
                    path: 'change-password',
                    name: AppRoutes.changePasswordName,
                    builder: (context, state) => const ChangePasswordScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Direct standalone routes (can also be pushed outside shell if needed)
      GoRoute(
        path: AppRoutes.vault,
        builder: (context, state) => const VaultScreen(),
      ),
      GoRoute(
        path: AppRoutes.visa,
        builder: (context, state) => const VisaCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.consultation,
        builder: (context, state) => const ConsultationBookingScreen(),
      ),
      GoRoute(
        path: AppRoutes.refer,
        builder: (context, state) => const ReferralsHubScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiChat,
        builder: (context, state) => const DualChatScreen(initialThread: 'ai'),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
    ],
  );
});
