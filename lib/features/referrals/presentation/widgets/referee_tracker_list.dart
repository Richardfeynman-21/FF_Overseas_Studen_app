import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';

class RefereeTrackerList extends StatelessWidget {
  final List<Referee> referees;

  const RefereeTrackerList({
    super.key,
    required this.referees,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Referee Tracker',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${referees.length} Total',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.trustTealBright
                    : AppColors.sapphireBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...referees
            .map((referee) => _buildRefereeTile(context, referee, isDark)),
      ],
    );
  }

  Widget _buildRefereeTile(
      BuildContext context, Referee referee, bool isDark) {
    final badgeStatus = switch (referee.status.toLowerCase()) {
      'enrolled' => 'verified',
      'applied' => 'submitted',
      _ => 'pending',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        enableBlur: false,
        borderRadius: DesignTokens.radiusCard,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: isDark
                  ? AppColors.sapphireBright.withValues(alpha: 0.22)
                  : AppColors.primarySubtle,
              child: Text(
                referee.name
                    .split(' ')
                    .map((e) => e.isNotEmpty ? e[0] : '')
                    .take(2)
                    .join(),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: isDark
                      ? AppColors.trustTealBright
                      : AppColors.sapphireBlue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    referee.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    referee.university,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Joined: ${referee.dateJoined}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMutedLight,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(
              status: badgeStatus,
              customLabel: referee.status,
              size: StatusBadgeSize.small,
            ),
          ],
        ),
      ),
    );
  }
}
