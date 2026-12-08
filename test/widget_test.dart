import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ff_overseas_student/app.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store_provider.dart';
import 'package:ff_overseas_student/features/auth/presentation/providers/auth_provider.dart';
import 'package:ff_overseas_student/features/auth/presentation/providers/auth_state.dart';
import 'helpers/test_app_harness.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    final mockStore = MockDataStore(
      prefs: null,
      config: const MockLatencyConfig.zero(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mockDataStoreProvider.overrideWithValue(mockStore),
          authProvider.overrideWith(
            (ref) => MockAuthNotifier(
              AuthAuthenticated(student: TestAppHarness.sampleStudent),
            ),
          ),
        ],
        child: const FFOverseasApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FFOverseasApp), findsOneWidget);
  });
}
