import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/referral_repository.dart';
import 'referral_state.dart';

/// Provider for [ReferralNotifier].
final referralProvider =
    StateNotifierProvider<ReferralNotifier, ReferralState>((ref) {
  final repository = ref.watch(referralRepositoryProvider);
  return ReferralNotifier(repository: repository)..loadReferralData();
});

/// StateNotifier managing referral program metrics, clipboard copy, and sharing.
class ReferralNotifier extends StateNotifier<ReferralState> {
  final ReferralRepository _repository;

  ReferralNotifier({required ReferralRepository repository})
      : _repository = repository,
        super(const ReferralState());

  /// Loads referral metrics and rewards ledger from repository.
  Future<void> loadReferralData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await _repository.getReferralData();
      state = state.copyWith(
        isLoading: false,
        referralData: data,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load referral data: $e',
      );
    }
  }

  /// Triggers temporary copy feedback state.
  void setCopied(bool copied) {
    state = state.copyWith(isCopied: copied);
  }
}
