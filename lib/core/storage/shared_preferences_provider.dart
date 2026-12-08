import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider holding the pre-warmed [SharedPreferences] instance.
/// Overridden at app startup in [ProviderScope].
/// Defaults to null in test harnesses where SharedPreferences is not explicitly mocked.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) {
  return null;
});
