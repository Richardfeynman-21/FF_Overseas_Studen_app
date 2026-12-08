import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../../../core/storage/mock_data_store_provider.dart';

/// Provider for [ReferralRepository].
final referralRepositoryProvider = Provider<ReferralRepository>((ref) {
  final dataStore = ref.watch(mockDataStoreProvider);
  return ReferralRepository(dataStore: dataStore);
});

/// Repository handling all Referral and Rewards ledger operations.
class ReferralRepository {
  final IMockDataStore _dataStore;

  const ReferralRepository({required IMockDataStore dataStore})
      : _dataStore = dataStore;

  /// Fetches student referral metrics, rewards ledger, and referees.
  Future<ReferralData> getReferralData() async {
    return await _dataStore.getReferralData();
  }
}
