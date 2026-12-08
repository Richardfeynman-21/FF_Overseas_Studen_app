import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ff_overseas_student/app.dart';
import 'package:ff_overseas_student/core/constants/color_constants.dart';
import 'package:ff_overseas_student/core/theme/app_theme.dart';
import 'package:ff_overseas_student/features/auth/data/models/student_model.dart';
import 'package:ff_overseas_student/features/auth/data/repositories/auth_repository.dart';
import 'package:ff_overseas_student/features/auth/presentation/providers/auth_provider.dart';
import 'package:ff_overseas_student/features/auth/presentation/providers/auth_state.dart';
import 'package:ff_overseas_student/shared/widgets/app_chrome_controller.dart';
import 'package:ff_overseas_student/shared/widgets/floating_glass_nav_bar.dart';

/// Preset device viewports for multi-screen responsive testing.
class TestDeviceSizes {
  TestDeviceSizes._();

  /// iPhone SE (1st/2nd/3rd gen) — compact 320x568 viewport boundary.
  static const Size iphoneSE = Size(320, 568);

  /// iPhone 14 / standard modern smartphone — standard 390x844 viewport.
  static const Size iphone14 = Size(390, 844);

  /// Large tablet in portrait mode — 820x1180 viewport.
  static const Size tabletPortrait = Size(820, 1180);

  /// Standard smartphone in landscape mode — 844x390 viewport.
  static const Size landscapeMobile = Size(844, 390);
}

/// Mock AuthRepository for test isolation without network dependencies.
class _MockAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Controllable [AuthNotifier] for pumping authenticated and unauthenticated test states.
class MockAuthNotifier extends AuthNotifier {
  MockAuthNotifier([AuthState initial = const AuthInitial()])
      : super(repository: _MockAuthRepository()) {
    state = initial;
  }

  void setAuthState(AuthState newState) {
    state = newState;
  }
}

/// Test App Harness providing reusable widget pump utilities, Riverpod provider
/// overrides, Stitch theme assertions, and viewport management.
class TestAppHarness {
  TestAppHarness._();

  /// Authoritative sample student model matching the backend & web reference schema.
  static const Student sampleStudent = Student(
    id: 'stu_ff_test_001',
    email: 'alex.morgan@testffoverseas.com',
    firstName: 'Alex',
    lastName: 'Morgan',
    phone: '+1 (555) 234-5678',
    country: 'Canada',
    preferredDestination: 'Canada',
    preferredDegreeLevel: 'Master of Science',
    preferredIntake: 'Fall 2026',
    emailVerified: true,
    status: 'active',
    assignedAgentId: 'counselor_sarah_01',
    profileData: {
      'gpa': '3.85',
      'ielts_overall': '7.5',
      'target_discipline': 'Computer Science',
    },
  );

  /// Pumps an isolated widget wrapped in [ProviderScope] and [MaterialApp]
  /// configured with the Stitch design system theme.
  static Future<void> pumpWidgetWithHarness(
    WidgetTester tester,
    Widget child, {
    List<Override> overrides = const [],
    ThemeMode themeMode = ThemeMode.light,
    Size? deviceSize,
  }) async {
    AppChromeController.instance.reset();

    if (deviceSize != null) {
      tester.view.physicalSize = deviceSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          title: 'FF Overseas Test',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Pumps the complete [FFOverseasApp] root with the live GoRouter, theme,
  /// and configurable Riverpod provider overrides.
  static Future<void> pumpFullApp(
    WidgetTester tester, {
    List<Override> overrides = const [],
    AuthState initialAuthState = const AuthInitial(),
    Size? deviceSize,
  }) async {
    AppChromeController.instance.reset();

    if (deviceSize != null) {
      tester.view.physicalSize = deviceSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    final effectiveOverrides = <Override>[
      authProvider.overrideWith((ref) => MockAuthNotifier(initialAuthState)),
      ...overrides,
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: effectiveOverrides,
        child: const FFOverseasApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Finds a bottom [FloatingGlassNavBar] tab by its visible label.
  static Finder findNavDestination(String label) {
    return find.descendant(
      of: find.byType(FloatingGlassNavBar),
      matching: find.text(label),
    );
  }

  /// Taps a bottom navigation bar tab destination and waits for navigation transitions.
  static Future<void> tapNavDestination(
    WidgetTester tester,
    String label,
  ) async {
    final destination = findNavDestination(label);
    expect(
      destination,
      findsOneWidget,
      reason:
          'Navigation destination "$label" must be present in the bottom navigation bar.',
    );
    await tester.tap(destination);
    await tester.pumpAndSettle();
  }

  /// Asserts that the active [ThemeData] adheres to the Stitch light palette tokens.
  static void assertStitchLightTokens(BuildContext context) {
    final theme = Theme.of(context);
    expect(theme.colorScheme.primary, AppColors.primary,
        reason:
            'Light theme primary must match Deep Authority / Brand Royal Blue #1E40AF');
    expect(theme.colorScheme.secondary, AppColors.secondary,
        reason: 'Light theme secondary must match Vibrant Amber #F59E0B');
    expect(theme.scaffoldBackgroundColor, AppColors.backgroundLight,
        reason:
            'Light theme scaffold background must match clean off-white #F8FAFC');
  }

  /// Asserts that the active [ThemeData] adheres to the Stitch dark palette tokens.
  static void assertStitchDarkTokens(BuildContext context) {
    final theme = Theme.of(context);
    expect(theme.colorScheme.secondary, AppColors.secondaryLight,
        reason: 'Dark theme secondary must match Vibrant Amber Light #FBBF24');
    expect(theme.scaffoldBackgroundColor, AppColors.backgroundDark,
        reason:
            'Dark theme scaffold background must match Deep Authority Slate #0F172A');
  }
}
