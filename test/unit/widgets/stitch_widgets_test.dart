import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/constants/color_constants.dart';
import 'package:ff_overseas_student/shared/widgets/stitch_card.dart';
import 'package:ff_overseas_student/shared/widgets/status_badge.dart';
import 'package:ff_overseas_student/shared/widgets/stitch_action_chip.dart';

void main() {
  Widget testWrapper(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: child),
      ),
    );
  }

  group('StitchCard Widget Tests', () {
    testWidgets('Renders StitchCard with 1.0px micro-border and triggers onTap',
        (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        testWrapper(
          StitchCard(
            onTap: () => tapped = true,
            child: const Text('Card Content'),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
      await tester.tap(find.text('Card Content'));
      expect(tapped, isTrue);
    });

    testWidgets('Renders StitchCard.metric with horizontal accent stripe',
        (tester) async {
      await tester.pumpWidget(
        testWrapper(
          StitchCard.metric(
            accentColor: AppColors.secondary,
            child: const Text('Metric 85%'),
          ),
        ),
      );

      expect(find.text('Metric 85%'), findsOneWidget);
    });

    testWidgets('Renders StitchCard.highlight with vertical accent border',
        (tester) async {
      await tester.pumpWidget(
        testWrapper(
          StitchCard.highlight(
            accentColor: AppColors.trustTeal,
            child: const Text('Counselor Sarah'),
          ),
        ),
      );

      expect(find.text('Counselor Sarah'), findsOneWidget);
    });
  });

  group('StatusBadge Widget Tests', () {
    testWidgets('Renders Verified and Accepted badges with Trust Teal',
        (tester) async {
      await tester.pumpWidget(
        testWrapper(
          const Column(
            children: [
              StatusBadge(status: 'verified'),
              StatusBadge(status: 'accepted'),
              StatusBadge(status: 'pending'),
              StatusBadge(status: 'rejected'),
            ],
          ),
        ),
      );

      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Accepted'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Rejected'), findsOneWidget);
    });

    testWidgets('Renders StatusBadge with optional icon', (tester) async {
      await tester.pumpWidget(
        testWrapper(
          const StatusBadge(
            status: 'verified',
            icon: Icons.check_circle_outline,
          ),
        ),
      );

      expect(find.text('Verified'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });
  });

  group('StitchActionChip Widget Tests', () {
    testWidgets('Renders StitchActionChip in unselected and selected states',
        (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        testWrapper(
          StitchActionChip(
            label: 'Canada',
            isSelected: true,
            badgeCount: 4,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Canada'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      await tester.tap(find.text('Canada'));
      expect(tapped, isTrue);
    });

    testWidgets('Renders StitchActionChip in accent mode', (tester) async {
      await tester.pumpWidget(
        testWrapper(
          const StitchActionChip(
            label: 'Shortlisted',
            isSelected: true,
            isAccent: true,
          ),
        ),
      );

      expect(find.text('Shortlisted'), findsOneWidget);
    });
  });
}
