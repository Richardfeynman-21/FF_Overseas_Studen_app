import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/app.dart';
import 'package:ff_overseas_student/core/constants/color_constants.dart';
import 'package:ff_overseas_student/core/theme/app_theme.dart';
import 'package:ff_overseas_student/features/applications/presentation/screens/applications_screen.dart';
import 'package:ff_overseas_student/features/auth/presentation/providers/auth_state.dart';
import 'package:ff_overseas_student/features/auth/presentation/screens/login_screen.dart';
import 'package:ff_overseas_student/features/chat/presentation/screens/dual_chat_screen.dart';
import 'package:ff_overseas_student/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:ff_overseas_student/features/profile/presentation/screens/profile_screen.dart';
import 'package:ff_overseas_student/features/universities/presentation/screens/universities_screen.dart';
import '../../helpers/test_app_harness.dart';

void main() {
  group('Tier 1: Core Smoke & Initial Route', () {
    testWidgets('Pumps FFOverseasApp root and lands on Dashboard by default',
        (tester) async {
      await TestAppHarness.pumpFullApp(tester);

      // Verify root app widget mounted
      expect(find.byType(FFOverseasApp), findsOneWidget);

      // Verify initial route lands on Dashboard
      expect(find.byType(DashboardScreen), findsOneWidget);

      // Verify AppBar branding and flight icon
      expect(find.text('FF Overseas'), findsOneWidget);
      expect(find.byIcon(Icons.flight_takeoff_rounded), findsOneWidget);

      // Verify Dashboard greeting and absence of redundant Verified Profile badge
      expect(find.textContaining('Hi, '), findsOneWidget);
      expect(find.text('Verified Profile'), findsNothing);
    });
  });

  group('Tier 1: Stitch Design System Tokens', () {
    testWidgets(
        'Light Theme adheres to Deep Authority Blue, Vibrant Amber, and Canvas tokens',
        (tester) async {
      final lightTheme = AppTheme.lightTheme;

      // Color scheme tokens
      expect(lightTheme.colorScheme.primary, AppColors.primary,
          reason: 'Primary must be Deep Authority Blue / Royal Blue #1E40AF');
      expect(lightTheme.colorScheme.secondary, AppColors.secondary,
          reason: 'Secondary must be Vibrant Amber #F59E0B');
      expect(lightTheme.scaffoldBackgroundColor, AppColors.backgroundLight,
          reason: 'Light scaffold background must be clean off-white #F8FAFC');

      // Card tokens (24px Liquid Glass radius)
      expect(lightTheme.cardTheme.color, AppColors.cardLight,
          reason: 'Card background must be pure white #FFFFFF');
      final cardShape = lightTheme.cardTheme.shape as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(24),
          reason: 'Cards must have 24.0 border radius');
      expect(cardShape.side.color, AppColors.borderLight,
          reason: 'Card tactile micro-border must match #E2E8F0');
      expect(cardShape.side.width, 1.0,
          reason: 'Card micro-border width must be 1.0px');

      // Button tokens
      final buttonStyle = lightTheme.elevatedButtonTheme.style;
      expect(buttonStyle?.backgroundColor?.resolve({}), AppColors.primary,
          reason: 'Elevated buttons must use primary brand color');
    });

    testWidgets(
        'Dark Theme adheres to Slate Dark Canvas and Amber Accent tokens',
        (tester) async {
      final darkTheme = AppTheme.darkTheme;

      // Color scheme tokens
      expect(darkTheme.scaffoldBackgroundColor, AppColors.backgroundDark,
          reason: 'Dark scaffold background must be Slate #0F172A');
      expect(darkTheme.colorScheme.secondary, AppColors.secondaryLight,
          reason: 'Secondary in dark theme must match Amber Light #FBBF24');
      expect(darkTheme.cardTheme.color, AppColors.cardDark,
          reason: 'Card dark color must be Slate Surface #1E293B');

      final cardShape = darkTheme.cardTheme.shape as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(24));
      expect(cardShape.side.color, AppColors.borderDark);
    });
  });

  group('Tier 1: 5-Tab Navigation Shell & Stateful Transitions', () {
    testWidgets('Displays all 5 navigation destinations with correct labels',
        (tester) async {
      await TestAppHarness.pumpFullApp(tester);

      expect(TestAppHarness.findNavDestination('Home'), findsOneWidget);
      expect(TestAppHarness.findNavDestination('Explore'), findsOneWidget);
      expect(TestAppHarness.findNavDestination('Apps'), findsOneWidget);
      expect(TestAppHarness.findNavDestination('Chat'), findsOneWidget);
      expect(TestAppHarness.findNavDestination('Profile'), findsOneWidget);
    });

    testWidgets(
        'Navigates sequentially through all 5 tabs and preserves shell state',
        (tester) async {
      await TestAppHarness.pumpFullApp(tester);

      // Initial state: Dashboard (Home)
      expect(find.byType(DashboardScreen), findsOneWidget);

      // Navigate to Universities (Explore)
      await TestAppHarness.tapNavDestination(tester, 'Explore');
      expect(find.byType(UniversitiesScreen), findsOneWidget);
      expect(find.text('Explore Universities'), findsOneWidget);

      // Navigate to Applications (Apps)
      await TestAppHarness.tapNavDestination(tester, 'Apps');
      expect(find.byType(ApplicationsScreen), findsOneWidget);
      expect(find.text('Application Tracker'), findsOneWidget);

      // Navigate to Chat Orb
      await TestAppHarness.tapNavDestination(tester, 'Chat');
      expect(find.byType(DualChatScreen), findsOneWidget);
      expect(find.text('Messages & Support'), findsOneWidget);

      // Navigate to Profile
      await TestAppHarness.tapNavDestination(tester, 'Profile');
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('My Profile'), findsOneWidget);

      // Return to Dashboard (Home)
      await TestAppHarness.tapNavDestination(tester, 'Home');
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('FF Overseas'), findsOneWidget);
    });
  });

  group('Tier 1: Multi-Viewport Responsive Rendering', () {
    testWidgets(
        'Renders cleanly on compact mobile (iPhone SE 320x568) without overflow',
        (tester) async {
      await TestAppHarness.pumpFullApp(
        tester,
        deviceSize: TestDeviceSizes.iphoneSE,
      );

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(tester.takeException(), isNull,
          reason:
              'No layout overflow or rendering exception should occur on iPhone SE');
    });

    testWidgets(
        'Renders cleanly on standard phone (iPhone 14 390x844) without overflow',
        (tester) async {
      await TestAppHarness.pumpFullApp(
        tester,
        deviceSize: TestDeviceSizes.iphone14,
      );

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(tester.takeException(), isNull,
          reason:
              'No layout overflow or rendering exception should occur on iPhone 14');
    });

    testWidgets(
        'Renders cleanly on tablet portrait (820x1180) without overflow',
        (tester) async {
      await TestAppHarness.pumpFullApp(
        tester,
        deviceSize: TestDeviceSizes.tabletPortrait,
      );

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(tester.takeException(), isNull,
          reason:
              'No layout overflow or rendering exception should occur on tablet portrait');
    });
  });

  group('Tier 1: Authentication Guard Redirection', () {
    testWidgets('Redirects unauthenticated session to LoginScreen',
        (tester) async {
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState: const AuthUnauthenticated(),
      );

      // Should redirect from protected dashboard to login screen
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
    });

    testWidgets(
        'Maintains authenticated session on Dashboard when valid student is present',
        (tester) async {
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState:
            AuthAuthenticated(student: TestAppHarness.sampleStudent),
      );

      // Should remain on dashboard
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('FF Overseas'), findsOneWidget);
    });
  });
}
