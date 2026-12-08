import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';

class VisaReadinessRing extends StatelessWidget {
  final double readinessScore;
  final int completedTasks;
  final int totalTasks;
  final VoidCallback onBookMockInterview;
  final VoidCallback onDownloadLog;

  const VisaReadinessRing({
    super.key,
    required this.readinessScore,
    required this.completedTasks,
    required this.totalTasks,
    required this.onBookMockInterview,
    required this.onDownloadLog,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scoreInt = readinessScore.round();
    final progress = totalTasks > 0
        ? (completedTasks / totalTasks).clamp(0.0, 1.0)
        : (scoreInt / 100.0).clamp(0.0, 1.0);

    final ringColor = scoreInt >= 75
        ? (isDark ? AppColors.trustTealBright : AppColors.trustTeal)
        : scoreInt >= 40
            ? AppColors.secondary
            : AppColors.accentRed;

    return GlassCard(
      borderRadius: DesignTokens.radiusHeroCard,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Circular Percentage Meter
              SizedBox(
                width: 86,
                height: 86,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7.5,
                      strokeCap: StrokeCap.round,
                      backgroundColor: isDark
                          ? AppColors.borderDark
                          : AppColors.surfaceSecondaryLight,
                      valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedCountUp(
                            target: scoreInt,
                            suffix: '%',
                            style: AppTextStyles.headlineSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          Text(
                            'READY',
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMutedLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              // Status & Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.sapphireBright
                                    .withValues(alpha: 0.22)
                                : AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(
                                DesignTokens.radiusPill),
                          ),
                          child: Text(
                            'USA F-1 VISA',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark
                                  ? AppColors.trustTealBright
                                  : AppColors.sapphireBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Visa Readiness',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: ringColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            scoreInt >= 70
                                ? 'On Track • $completedTasks of $totalTasks tasks'
                                : 'In Progress • $completedTasks of $totalTasks tasks',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.trustTealBright
                                  : AppColors.trustTealDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'DS-160, biometrics & mock interview prep',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.borderDark
                : AppColors.borderLight.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 14),
          // Responsive Actions Row (stacks cleanly below 290px inner width)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 290) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassButton(
                      label: 'Mock Interview',
                      icon: Icons.psychology_outlined,
                      onPressed: onBookMockInterview,
                    ),
                    const SizedBox(height: 8),
                    GlassButton(
                      label: 'Log Export',
                      icon: Icons.download_rounded,
                      variant: GlassButtonVariant.secondary,
                      onPressed: onDownloadLog,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      label: 'Mock Interview',
                      icon: Icons.psychology_outlined,
                      onPressed: onBookMockInterview,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GlassButton(
                      label: 'Log Export',
                      icon: Icons.download_rounded,
                      variant: GlassButtonVariant.secondary,
                      onPressed: onDownloadLog,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
