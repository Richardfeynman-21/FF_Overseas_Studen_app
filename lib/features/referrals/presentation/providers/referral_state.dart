import '../../../../core/models/models.dart';

/// Immutable UI state for Referral Hub.
class ReferralState {
  final ReferralData? referralData;
  final bool isLoading;
  final bool isCopied;
  final String? errorMessage;

  const ReferralState({
    this.referralData,
    this.isLoading = false,
    this.isCopied = false,
    this.errorMessage,
  });

  String get referralCode => referralData?.referralCode ?? 'ARYAN2026';
  String get referralUrl =>
      referralData?.referralUrl ?? 'https://ffoverseas.in/ref/ARYAN2026';
  int get totalFriendsReferred => referralData?.totalFriendsReferred ?? 0;
  int get applicationsSubmitted => referralData?.applicationsSubmitted ?? 0;
  double get totalRewardsEarned => referralData?.totalRewardsEarned ?? 0.0;
  double get pendingRewards => referralData?.pendingRewards ?? 0.0;
  List<ReferralReward> get rewards => referralData?.rewards ?? const [];
  List<Referee> get referees => referralData?.referees ?? const [];

  ReferralState copyWith({
    ReferralData? referralData,
    bool? isLoading,
    bool? isCopied,
    String? errorMessage,
  }) {
    return ReferralState(
      referralData: referralData ?? this.referralData,
      isLoading: isLoading ?? this.isLoading,
      isCopied: isCopied ?? this.isCopied,
      errorMessage: errorMessage,
    );
  }
}
