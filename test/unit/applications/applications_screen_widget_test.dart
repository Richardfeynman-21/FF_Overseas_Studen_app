import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/constants/color_constants.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store_provider.dart';
import 'package:ff_overseas_student/features/applications/presentation/screens/applications_screen.dart';
import 'package:ff_overseas_student/features/applications/presentation/widgets/application_progress_card.dart';

void main() {
  Widget buildTestableWidget(Size screenSize) {
    final mockStore = MockDataStore(
      prefs: null,
      config: const MockLatencyConfig.zero(),
    );

    return ProviderScope(
      overrides: [
        mockDataStoreProvider.overrideWithValue(mockStore),
      ],
      child: MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        ),
        home: MediaQuery(
          data: MediaQueryData(size: screenSize),
          child: const ApplicationsScreen(),
        ),
      ),
    );
  }

  group('ApplicationsScreen Widget & Zero-Overflow Tests', () {
    testWidgets('Renders cleanly on standard mobile screen (375x812)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(375, 812)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'Zero RenderFlex overflow');
      expect(find.text('Applications'), findsOneWidget);
      expect(find.text('Application Tracker'), findsOneWidget);
      expect(find.byType(ApplicationProgressCard), findsWidgets);
      expect(find.text('Progress'), findsWidgets);
    });

    testWidgets('Renders cleanly on small mobile screen (320x568)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(320, 568)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'Zero RenderFlex overflow on small screen');
    });

    testWidgets('Renders cleanly on tablet screen (768x1024)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(768, 1024)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'Zero RenderFlex overflow on tablet');
    });

    testWidgets('Filters applications when status filter chip is tapped',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(412, 915)));
      await tester.pumpAndSettle();

      final underReviewChip = find.text('Under Review').first;
      await tester.tap(underReviewChip);
      await tester.pumpAndSettle();

      await tester.tap(find.text('All').first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
