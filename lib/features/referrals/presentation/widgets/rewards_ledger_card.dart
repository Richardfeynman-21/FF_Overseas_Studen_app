import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/status_badge.dart';

class RewardsLedgerCard extends StatelessWidget {
  final int totalFriendsReferred;
  final int applicationsSubmitted;
  final double totalRewardsEarned;
  final double pendingRewards;

  const RewardsLedgerCard({
    super.key,
    required this.totalFriendsReferred,
    required this.applicationsSubmitted,
    required this.totalRewardsEarned,
    required this.pendingRewards,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: DesignTokens.radiusHeroCard,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Rewards Ledger',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const StatusBadge(
                status: 'verified',
                customLabel: 'ACTIVE TIER 2',
                size: StatusBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.borderDark
                : AppColors.borderLight.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 14),
          // Equal-height 2x2 Grid of Metrics
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMetricTile(
                    context,
                    label: 'Friends Referred',
                    targetValue: totalFriendsReferred,
                    icon: Icons.people_outline_rounded,
                    iconColor: isDark
                        ? AppColors.trustTealBright
                        : AppColors.sapphireBlue,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricTile(
                    context,
                    label: 'Apps Submitted',
                    targetValue: applicationsSubmitted,
                    icon: Icons.assignment_turned_in_outlined,
                    iconColor: AppColors.secondary,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMetricTile(
                    context,
                    label: 'Rewards Earned',
                    targetValue: totalRewardsEarned.round(),
                    prefix: '\$',
                    icon: Icons.monetization_on_outlined,
                    iconColor: isDark
                        ? AppColors.trustTealBright
                        : AppColors.trustTeal,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricTile(
                    context,
                    label: 'Pending Rewards',
                    targetValue: pendingRewards.round(),
                    prefix: '\$',
                    icon: Icons.hourglass_top_rounded,
                    iconColor: AppColors.statusDraft,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String label,
    required int targetValue,
    String prefix = '',
    required IconData icon,
    required Color iconColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.85),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedCountUp(
            target: targetValue,
            prefix: prefix,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
