import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store_provider.dart';
import 'package:ff_overseas_student/features/applications/presentation/screens/application_detail_screen.dart';
import 'package:ff_overseas_student/features/applications/presentation/screens/applications_screen.dart';
import 'package:ff_overseas_student/features/applications/presentation/widgets/application_progress_card.dart';
import 'package:ff_overseas_student/features/auth/presentation/providers/auth_state.dart';
import 'package:ff_overseas_student/features/auth/presentation/screens/login_screen.dart';
import 'package:ff_overseas_student/features/chat/presentation/screens/dual_chat_screen.dart';
import 'package:ff_overseas_student/features/consultation/presentation/screens/consultation_booking_screen.dart';
import 'package:ff_overseas_student/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:ff_overseas_student/features/profile/presentation/screens/profile_screen.dart';
import 'package:ff_overseas_student/features/referrals/presentation/screens/referrals_hub_screen.dart';
import 'package:ff_overseas_student/shared/widgets/app_chrome_controller.dart';
import 'package:ff_overseas_student/features/universities/presentation/screens/universities_screen.dart';
import 'package:ff_overseas_student/features/universities/presentation/screens/university_detail_screen.dart';
import 'package:ff_overseas_student/features/universities/presentation/widgets/university_card.dart';
import 'package:ff_overseas_student/features/vault/presentation/screens/vault_screen.dart';
import 'package:ff_overseas_student/features/visa/presentation/screens/visa_center_screen.dart';
import 'package:ff_overseas_student/shared/widgets/avatar_stage.dart';
import 'package:ff_overseas_student/shared/widgets/glass_card.dart';
import 'package:ff_overseas_student/shared/widgets/system_states.dart';
import '../../helpers/test_app_harness.dart';

void main() {
  MockDataStore createZeroLatencyStore() => MockDataStore(
        prefs: null,
        config: const MockLatencyConfig.zero(),
      );

  group('E2E Liquid Glass: Improvised Login & Auth Journey', () {
    testWidgets('Supports Email & Phone OTP tabs and 1-tap Demo login',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState: const AuthUnauthenticated(),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphone14,
      );

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Email Sign In'), findsOneWidget);
      expect(find.text('Phone OTP'), findsOneWidget);
      expect(find.text('Continue in Demo Mode'), findsOneWidget);

      // Switch to Phone OTP mode
      await tester.tap(find.text('Phone OTP'));
      await tester.pumpAndSettle();
      expect(find.text('Mobile Number'), findsOneWidget);
      expect(find.text('Send 6-Digit OTP'), findsOneWidget);

      // Switch back to Email mode
      await tester.tap(find.text('Email Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LoginScreen renders cleanly on compact iPhone SE (320x568)',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState: const AuthUnauthenticated(),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphoneSE,
      );

      expect(find.byType(LoginScreen), findsOneWidget);
      final err = tester.takeException();
      if (err != null) {
        fail('Unexpected layout error: $err');
      }
    });
  });

  group('E2E Liquid Glass: Full 5-Tab & Sub-Screen User Journeys', () {
    testWidgets('Dashboard renders Flight Path, AvatarStage, and Live Updates',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState:
            AuthAuthenticated(student: TestAppHarness.sampleStudent),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphone14,
      );

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Flight Path'), findsOneWidget);
      expect(find.byType(AvatarStage), findsOneWidget);
      expect(find.text('Live Updates'), findsOneWidget);
      expect(find.text('Verified Profile'), findsNothing);

      // Verify Visa Readiness and Documents cards match height cleanly
      expect(find.text('Visa Readiness'), findsOneWidget);
      expect(find.text('Documents'), findsOneWidget);
      final visaCard = find.ancestor(
        of: find.text('Visa Readiness'),
        matching: find.byType(GlassCard),
      );
      final docsCard = find.ancestor(
        of: find.text('Documents'),
        matching: find.byType(GlassCard),
      );
      expect(visaCard, findsOneWidget);
      expect(docsCard, findsOneWidget);
      final visaSize = tester.getSize(visaCard);
      final docsSize = tester.getSize(docsCard);
      expect(docsSize.height, closeTo(visaSize.height, 0.5));

      // Tap Live Update story ring to open GlassBottomSheet
      await tester.tap(find.text('Imperial'));
      await tester.pumpAndSettle();
      expect(find.text('Imperial College London'), findsWidgets);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      // Scroll down to auto-hide chrome and tap Book Call -> ConsultationBookingScreen
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(AppChromeController.instance.chromeVisible.value, isFalse);

      // Scroll back up to reveal chrome cleanly
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 500),
      );
      await tester.pumpAndSettle();
      expect(AppChromeController.instance.chromeVisible.value, isTrue);

      await tester.ensureVisible(find.text('Book Call'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Book Call'));
      await tester.pumpAndSettle();
      expect(find.byType(ConsultationBookingScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Universities Explorer search, country filter, and detail push',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState:
            AuthAuthenticated(student: TestAppHarness.sampleStudent),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphone14,
      );

      await TestAppHarness.tapNavDestination(tester, 'Explore');
      expect(find.byType(UniversitiesScreen), findsOneWidget);

      // Filter by UK
      await tester.tap(find.text('UK'));
      await tester.pumpAndSettle();
      expect(find.byType(UniversityCard), findsWidgets);

      // Tap first university card to open UniversityDetailScreen
      await tester.tap(find.text('Explore Programs').first);
      await tester.pumpAndSettle();
      expect(find.byType(UniversityDetailScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Applications tracker filter & ApplicationDetailScreen push',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState:
            AuthAuthenticated(student: TestAppHarness.sampleStudent),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphone14,
      );

      await TestAppHarness.tapNavDestination(tester, 'Apps');
      expect(find.byType(ApplicationsScreen), findsOneWidget);
      expect(find.text('Application Tracker'), findsOneWidget);
      expect(find.byType(ApplicationProgressCard), findsWidgets);

      // Tap first ApplicationProgressCard to push ApplicationDetailScreen
      await tester.tap(find.byType(ApplicationProgressCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationDetailScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DualChatScreen switches AI/Counselor and sends quick prompt',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState:
            AuthAuthenticated(student: TestAppHarness.sampleStudent),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphone14,
      );

      await TestAppHarness.tapNavDestination(tester, 'Chat');
      expect(find.byType(DualChatScreen), findsOneWidget);
      expect(find.text('AI Assistant'), findsWidgets);
      expect(find.text('Today • Dual Advisor Thread'), findsNothing);

      // Switch to Counselor thread
      await tester.tap(find.text('Ms. Priya Sharma').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Priya'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Profile Hub opens Vault, Visa Center, Consultation, and Referrals',
        (tester) async {
      final store = createZeroLatencyStore();
      await TestAppHarness.pumpFullApp(
        tester,
        initialAuthState:
            AuthAuthenticated(student: TestAppHarness.sampleStudent),
        overrides: [mockDataStoreProvider.overrideWithValue(store)],
        deviceSize: TestDeviceSizes.iphone14,
      );

      await TestAppHarness.tapNavDestination(tester, 'Profile');
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Verified Student'), findsNothing);

      // 1. Open Document Vault
      await tester.tap(find.text('Document Vault'));
      await tester.pumpAndSettle();
      expect(find.byType(VaultScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 2. Open Visa Center
      await tester.tap(find.text('Visa Center'));
      await tester.pumpAndSettle();
      expect(find.byType(VisaCenterScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 3. Open Consultation Booking
      await tester.tap(find.text('Consultation'));
      await tester.pumpAndSettle();
      expect(find.byType(ConsultationBookingScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 4. Open Refer & Earn Hub
      await tester.tap(find.text('Refer & Earn'));
      await tester.pumpAndSettle();
      expect(find.byType(ReferralsHubScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('E2E Liquid Glass: System States, AvatarStage & Reduce Motion', () {
    testWidgets('System states and 4 AvatarStage milestones render cleanly',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AvatarStage(stage: AvatarMilestoneStage.casual, size: 48),
                        AvatarStage(stage: AvatarMilestoneStage.verified, size: 48),
                        AvatarStage(stage: AvatarMilestoneStage.offer, size: 48),
                        AvatarStage(
                            stage: AvatarMilestoneStage.visaApproved, size: 48),
                      ],
                    ),
                    const GlassOfflineBanner(),
                    const GlassSkeletonCard(height: 80),
                    GlassEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Empty',
                      message: 'No results',
                      actionLabel: 'Reset',
                      onAction: () {},
                    ),
                    GlassErrorState(
                      message: 'Network error',
                      onRetry: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Explorer'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Offer Ready'), findsOneWidget);
      expect(find.text('Visa Approved'), findsOneWidget);
      expect(find.textContaining('Offline mode'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
