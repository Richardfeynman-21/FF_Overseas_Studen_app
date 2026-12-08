import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/status_badge.dart';

class RewardBentoCards extends StatelessWidget {
  final List<ReferralReward> rewards;
  final double totalRewardsEarned;
  final double pendingRewards;
  final int enrolledCount;

  const RewardBentoCards({
    super.key,
    required this.rewards,
    this.totalRewardsEarned = 0,
    this.pendingRewards = 0,
    this.enrolledCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final earnedInt = totalRewardsEarned.round();
    final pendingInt = pendingRewards.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. 2-Column Equal-Height Reward Summary Bento Row (Stitch referrals/source.html)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GlassCard.metric(
                  accentColor:
                      isDark ? AppColors.trustTealBright : AppColors.trustTeal,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Earned',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMedium.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.payments_outlined,
                            size: 18,
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.trustTeal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedCountUp(
                            target: earnedInt,
                            prefix: '\$',
                            style: AppTextStyles.displaySmall.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: isDark
                                  ? AppColors.trustTealBright
                                  : AppColors.trustTealDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$enrolledCount Enrolled',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GlassCard.metric(
                  accentColor: AppColors.secondary,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Pending',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMedium.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.hourglass_top_rounded,
                            size: 18,
                            color: isDark
                                ? AppColors.secondaryLight
                                : AppColors.secondaryDark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedCountUp(
                            target: pendingInt,
                            prefix: '\$',
                            style: AppTextStyles.displaySmall.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Potential Rewards',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.secondaryLight
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        if (rewards.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'Unlocked Referral Perks (${rewards.length} Tiers)',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 10),
          // 2-Column Equal-Height Bento Rows for Referral Perks
          for (int i = 0; i < rewards.length; i += 2) ...[
            if (i + 1 < rewards.length)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildPerkBentoCard(
                            context, rewards[i], isDark),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildPerkBentoCard(
                            context, rewards[i + 1], isDark),
                      ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildPerkBentoCard(context, rewards[i], isDark),
              ),
          ],
        ],
      ],
    );
  }

  Widget _buildPerkBentoCard(
      BuildContext context, ReferralReward reward, bool isDark) {
    final isUnlocked = reward.isUnlocked;

    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? AppColors.trustTeal.withValues(alpha: 0.15)
                          : (isDark
                              ? const Color(0xFF1E293B).withValues(alpha: 0.65)
                              : Colors.white.withValues(alpha: 0.72)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isUnlocked
                          ? Icons.verified_rounded
                          : Icons.lock_outline_rounded,
                      color: isUnlocked
                          ? (isDark
                              ? AppColors.trustTealBright
                              : AppColors.trustTeal)
                          : AppColors.statusDraft,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: StatusBadge(
                      status: isUnlocked ? 'verified' : 'draft',
                      customLabel: isUnlocked ? 'Unlocked' : 'Locked',
                      size: StatusBadgeSize.small,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                reward.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                reward.rewardAmount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: isDark
                      ? AppColors.secondaryLight
                      : AppColors.secondaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            reward.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
