import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'mock_data_store.dart';
import 'shared_preferences_provider.dart';

/// Configuration provider for simulated network latency across repositories.
final mockLatencyConfigProvider = Provider<MockLatencyConfig>((ref) {
  return const MockLatencyConfig();
});

/// Central singleton provider for [IMockDataStore].
final mockDataStoreProvider = Provider<IMockDataStore>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final latencyConfig = ref.watch(mockLatencyConfigProvider);
  return MockDataStore(
    prefs: prefs,
    config: latencyConfig,
  );
});
