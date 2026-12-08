import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/constants/color_constants.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store_provider.dart';
import 'package:ff_overseas_student/features/vault/presentation/screens/vault_screen.dart';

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
          child: const VaultScreen(),
        ),
      ),
    );
  }

  group('VaultScreen Widget & Zero-Overflow Tests', () {
    testWidgets('Renders cleanly on standard mobile screen (375x812)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(375, 812)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'Zero RenderFlex overflow');
      expect(find.text('Document Vault'), findsOneWidget);
      expect(find.text('MANDATORY DOCUMENTS CHECKLIST'), findsOneWidget);
      expect(find.textContaining('Verified'), findsWidgets);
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

    testWidgets('Opens Preview Modal without RenderFlex overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(375, 812)));
      await tester.pumpAndSettle();

      // Find preview button
      final previewButtons = find.text('Preview');
      expect(previewButtons, findsWidgets);

      await tester.ensureVisible(previewButtons.first);
      await tester.pumpAndSettle();
      await tester.tap(previewButtons.first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'Preview sheet opens with zero overflow');
      expect(find.text('Document Security Preview'), findsOneWidget);
      expect(find.text('SECURITY & AUDIT METADATA'), findsOneWidget);

      // Close preview sheet
      final closeButton = find.text('Close Preview');
      expect(closeButton, findsOneWidget);
      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('Opens Upload Simulation Modal without RenderFlex overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableWidget(const Size(375, 812)));
      await tester.pumpAndSettle();

      // Tap + Upload icon button in AppBar
      final uploadIcon = find.byIcon(Icons.upload_file_rounded);
      expect(uploadIcon, findsWidgets);
      await tester.tap(uploadIcon.first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'Upload modal opens with zero overflow');
      expect(find.text('Upload Document'), findsOneWidget);
      expect(find.text('Browse PDF / File'), findsOneWidget);
      expect(find.text('Camera / Scan'), findsOneWidget);
    });
  });
}
