import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/animated_gradient_backdrop.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/referral_provider.dart';
import '../widgets/referee_tracker_list.dart';
import '../widgets/referral_code_card.dart';
import '../widgets/reward_bento_cards.dart';
import '../widgets/rewards_ledger_card.dart';

class ReferralsHubScreen extends ConsumerStatefulWidget {
  const ReferralsHubScreen({super.key});

  @override
  ConsumerState<ReferralsHubScreen> createState() => _ReferralsHubScreenState();
}

class _ReferralsHubScreenState extends ConsumerState<ReferralsHubScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final refState = ref.watch(referralProvider);
    final enrolledCount = refState.referees
        .where((r) => r.status.toLowerCase() == 'enrolled')
        .length;

    return AnimatedGradientBackdrop(
      child: AutoHideGlassScaffold(
        appBar: GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: true,
          title: 'Referrals',
          subtitle: '\$200 per enrollment',
          trailingActions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              tooltip: 'Refresh Metrics',
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              onPressed: () {
                ref.read(referralProvider.notifier).loadReferralData();
              },
            ),
          ],
        ),
        body: refState.isLoading && refState.referralData == null
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  GlassSkeletonCard(height: 150),
                  SizedBox(height: 14),
                  GlassSkeletonCard(height: 140),
                ],
              )
            : refState.errorMessage != null && refState.referralData == null
                ? GlassErrorState(
                    title: 'Unable to Load Referral Hub',
                    message: refState.errorMessage!,
                    onRetry: () =>
                        ref.read(referralProvider.notifier).loadReferralData(),
                  )
                : SwooshRefreshIndicator(
                    onRefresh: () async {
                      await ref
                          .read(referralProvider.notifier)
                          .loadReferralData();
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                      children: [
                        // Editorial Hero Header (Stitch referrals/source.html)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.trustTealBright
                                          : AppColors.trustTeal,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'REWARDS PROGRAM',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelSmall.copyWith(
                                        letterSpacing: 1.1,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textSecondaryDark
                                            : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Referrals Hub',
                                style: AppTextStyles.displaySmall.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Invite friends and earn \$200 for every successful enrollment.',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 1. 2-Col Equal-Height Bento Summary & Perks
                        RewardBentoCards(
                          rewards: refState.rewards,
                          totalRewardsEarned: refState.totalRewardsEarned,
                          pendingRewards: refState.pendingRewards,
                          enrolledCount: enrolledCount,
                        ),
                        const SizedBox(height: 16),

                        // 2. Referral Code Hero Card (Copy & Share)
                        ReferralCodeCard(
                          referralCode: refState.referralCode,
                          referralUrl: refState.referralUrl,
                          isCopied: refState.isCopied,
                          onCopy: (val) {
                            ref.read(referralProvider.notifier).setCopied(val);
                          },
                        ),
                        const SizedBox(height: 18),

                        // 3. Rewards Ledger Card (2x2 Equal-Height Grid)
                        RewardsLedgerCard(
                          totalFriendsReferred: refState.totalFriendsReferred,
                          applicationsSubmitted: refState.applicationsSubmitted,
                          totalRewardsEarned: refState.totalRewardsEarned,
                          pendingRewards: refState.pendingRewards,
                        ),
                        const SizedBox(height: 18),

                        // 4. Referee Tracker List with StatusBadge
                        RefereeTrackerList(referees: refState.referees),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
    );
  }
}
