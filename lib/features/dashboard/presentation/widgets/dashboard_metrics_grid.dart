import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';

/// 2x2 Bento Overview Grid featuring micro-visualizations (Visa Readiness ring,
/// 10-segment Document Vault progress bar, Applications & Offer Letters counts).
///
/// Both rows use [IntrinsicHeight] + [CrossAxisAlignment.stretch] so paired
/// cards always match height identically across light/dark and all viewports.
class DashboardMetricsGrid extends StatelessWidget {
  final int activeApplicationsCount;
  final int offersCount;
  final int verifiedDocsCount;
  final int totalDocsCount;
  final int visaReadinessPercent;
  final int? reviewCount;
  final int? submittedCount;
  final VoidCallback? onApplicationsTap;
  final VoidCallback? onOffersTap;
  final VoidCallback? onDocsTap;
  final VoidCallback? onVisaTap;

  const DashboardMetricsGrid({
    super.key,
    required this.activeApplicationsCount,
    required this.offersCount,
    required this.verifiedDocsCount,
    required this.totalDocsCount,
    required this.visaReadinessPercent,
    this.reviewCount,
    this.submittedCount,
    this.onApplicationsTap,
    this.onOffersTap,
    this.onDocsTap,
    this.onVisaTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeTotalDocs = totalDocsCount <= 0 ? 1 : totalDocsCount;
    final docFilledSegments =
        ((verifiedDocsCount / safeTotalDocs) * 10).round().clamp(0, 10);
    final pendingDocs = (totalDocsCount - verifiedDocsCount).clamp(0, 99);

    final tealColor =
        isDark ? AppColors.trustTealBright : AppColors.trustTealDark;
    final amberTextColor =
        isDark ? AppColors.secondaryLight : const Color(0xFFB45309);
    final violetColor =
        isDark ? const Color(0xFFA78BFA) : AppColors.statusUnderReview;
    final skyColor = isDark ? const Color(0xFF38BDF8) : AppColors.statusInfo;
    final mutedArrowColor =
        isDark ? AppColors.textMutedDark : AppColors.textMutedLight;
    final primaryTextColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final String appsSubtitle;
    if (reviewCount != null && submittedCount != null) {
      appsSubtitle = '$reviewCount review • $submittedCount sent';
    } else {
      appsSubtitle = '$activeApplicationsCount active';
    }

    final offersSubtitle = offersCount > 0
        ? '$offersCount offer${offersCount == 1 ? '' : 's'} ready'
        : 'Awaiting offers';

    return Column(
      children: [
        // Row 1: Visa Readiness & Documents (equalized height via IntrinsicHeight)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GlassCard.metric(
                  onTap: onVisaTap,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: CircularProgressIndicator(
                                      value: (visaReadinessPercent / 100.0)
                                          .clamp(0.0, 1.0),
                                      strokeWidth: 4.5,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor: isDark
                                          ? AppColors.borderDark
                                          : const Color(0xFFE2E8F0)
                                              .withValues(alpha: 0.85),
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                              tealColor),
                                    ),
                                  ),
                                  Icon(
                                    Icons.verified_user_rounded,
                                    size: 16,
                                    color: tealColor,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.north_east_rounded,
                              size: 18,
                              color: mutedArrowColor,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedCountUp(
                            target: visaReadinessPercent,
                            suffix: '%',
                            style: AppTextStyles.displaySmall.copyWith(
                              fontSize: 26,
                              height: 1.0,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: primaryTextColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Visa Readiness',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: tealColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  visaReadinessPercent >= 75
                                      ? 'CAS cleared'
                                      : 'In progress',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    fontSize: 11,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w600,
                                    color: tealColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: GlassCard.metric(
                  onTap: onDocsTap,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Documents',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.north_east_rounded,
                              size: 18,
                              color: mutedArrowColor,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              AnimatedCountUp(
                                target: verifiedDocsCount,
                                style: AppTextStyles.displaySmall.copyWith(
                                  fontSize: 26,
                                  height: 1.0,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  color: primaryTextColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '/$totalDocsCount',
                                style: AppTextStyles.titleSmall.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: secondaryTextColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // 10-segment micro progress bar (teal verified + amber pending)
                          Row(
                            children: List.generate(10, (i) {
                              final filled = i < docFilledSegments;
                              final Color segmentColor;
                              if (filled) {
                                segmentColor = tealColor;
                              } else if (pendingDocs > 0) {
                                segmentColor = isDark
                                    ? AppColors.secondaryLight
                                    : AppColors.secondary
                                        .withValues(alpha: 0.85);
                              } else {
                                segmentColor = isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight;
                              }
                              return Expanded(
                                child: Container(
                                  height: 6,
                                  margin: EdgeInsets.only(right: i == 9 ? 0 : 3),
                                  decoration: BoxDecoration(
                                    color: segmentColor,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            pendingDocs > 0
                                ? '$pendingDocs pending upload'
                                : 'All docs verified',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 11,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w600,
                              color:
                                  pendingDocs > 0 ? amberTextColor : tealColor,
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
        const SizedBox(height: 14),
        // Row 2: Applications & Offer Letters (equalized height via IntrinsicHeight)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GlassCard.metric(
                  onTap: onApplicationsTap,
                  padding: const EdgeInsets.all(16),
                  child: _BentoBottomStatBody(
                    title: 'Applications',
                    value: activeApplicationsCount,
                    subtitle: appsSubtitle,
                    dotColor: violetColor,
                    subtitleColor: secondaryTextColor,
                    primaryTextColor: primaryTextColor,
                    secondaryTextColor: secondaryTextColor,
                    mutedArrowColor: mutedArrowColor,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: GlassCard.metric(
                  onTap: onOffersTap,
                  padding: const EdgeInsets.all(16),
                  child: _BentoBottomStatBody(
                    title: 'Offer Letters',
                    value: offersCount,
                    subtitle: offersSubtitle,
                    dotColor: skyColor,
                    subtitleColor: skyColor,
                    primaryTextColor: primaryTextColor,
                    secondaryTextColor: secondaryTextColor,
                    mutedArrowColor: mutedArrowColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BentoBottomStatBody extends StatelessWidget {
  final String title;
  final int value;
  final String subtitle;
  final Color dotColor;
  final Color subtitleColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color mutedArrowColor;

  const _BentoBottomStatBody({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.dotColor,
    required this.subtitleColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.mutedArrowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: secondaryTextColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.north_east_rounded,
                size: 18,
                color: mutedArrowColor,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedCountUp(
              target: value,
              style: AppTextStyles.displaySmall.copyWith(
                fontSize: 26,
                height: 1.0,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: primaryTextColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
