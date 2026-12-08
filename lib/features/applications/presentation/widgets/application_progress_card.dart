import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Stitch-aligned Liquid Glass application card displaying university,
/// course & intake, status dot indicator, 4-segment milestone progress bar,
/// and next deadline/milestone footer.
class ApplicationProgressCard extends StatelessWidget {
  final Application application;
  final VoidCallback? onTap;
  final VoidCallback? onViewDetails;

  const ApplicationProgressCard({
    super.key,
    required this.application,
    this.onTap,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visual = _ApplicationStatusVisual.fromApplication(application);
    final completedStages =
        application.stages.where((s) => s.status == 'completed').length;
    final totalStages = application.stages.length;
    final effectiveTap = onTap ?? onViewDetails;

    final primaryTextColor =
        isDark ? Colors.white : AppColors.textPrimaryLight;
    final secondaryTextColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final mutedTextColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    final statusTextColor =
        isDark ? visual.darkTextColor : visual.lightTextColor;
    final statusDotColor =
        isDark ? visual.darkDotColor : visual.lightDotColor;
    final completedBarColor =
        isDark ? const Color(0xFF2DD4BF) : AppColors.trustTeal;
    final emptyBarColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0).withValues(alpha: 0.85);

    return GlassCard(
      borderRadius: DesignTokens.radiusCard,
      padding: const EdgeInsets.all(20),
      enableBlur: false,
      onTap: effectiveTap,
      semanticsLabel:
          '${application.universityName}, ${application.programName}, ${visual.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: University, Course • Intake, and Status Dot Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.universityName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        height: 1.25,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${application.programName} • ${application.intake}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                        height: 1.3,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusDotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    visual.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                      color: statusTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress Block: Label Row + 4-Segment Bar + 4 Stage Captions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                  color: mutedTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$completedStages of $totalStages stages',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    color: statusTextColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 4-Segment Milestone Bar
          Row(
            children: List.generate(4, (index) {
              Color barColor;
              if (index < visual.activeSegmentIndex) {
                barColor = completedBarColor;
              } else if (index == visual.activeSegmentIndex) {
                barColor = statusDotColor;
              } else {
                barColor = emptyBarColor;
              }
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 3 ? 6 : 0),
                  child: AnimatedContainer(
                    duration: DesignTokens.standardMotion,
                    curve: DesignTokens.springCurve,
                    height: 6,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),

          // 4 Stage Captions Underneath
          Row(
            children: List.generate(4, (index) {
              final isActive = index == visual.activeSegmentIndex;
              final alignment = index == 0
                  ? Alignment.centerLeft
                  : (index == 3 ? Alignment.centerRight : Alignment.center);
              return Expanded(
                child: Align(
                  alignment: alignment,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: alignment,
                    child: Text(
                      visual.segmentLabels[index],
                      maxLines: 1,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 10,
                        fontWeight:
                            isActive ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0,
                        color: isActive ? statusTextColor : mutedTextColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 16),

          // Footer Row: Thin top divider + Deadline/Milestone + Chevron
          Container(
            height: 1,
            color: isDark
                ? const Color(0xFF334155).withValues(alpha: 0.8)
                : const Color(0xFFE2E8F0).withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 12,
                      letterSpacing: 0,
                      fontWeight: visual.isActionRequired
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: visual.isActionRequired
                          ? statusTextColor
                          : secondaryTextColor,
                    ),
                    children: [
                      TextSpan(text: '${visual.deadlinePrefix} '),
                      TextSpan(
                        text: visual.deadlineValue,
                        style: TextStyle(
                          fontWeight: visual.isActionRequired
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: visual.isActionRequired
                              ? statusTextColor
                              : primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ApplicationStatusVisual {
  final String label;
  final Color lightTextColor;
  final Color darkTextColor;
  final Color lightDotColor;
  final Color darkDotColor;
  final int activeSegmentIndex;
  final List<String> segmentLabels;
  final String deadlinePrefix;
  final String deadlineValue;
  final bool isActionRequired;

  const _ApplicationStatusVisual({
    required this.label,
    required this.lightTextColor,
    required this.darkTextColor,
    required this.lightDotColor,
    required this.darkDotColor,
    required this.activeSegmentIndex,
    required this.segmentLabels,
    required this.deadlinePrefix,
    required this.deadlineValue,
    this.isActionRequired = false,
  });

  factory _ApplicationStatusVisual.fromApplication(Application app) {
    final s = app.status.toLowerCase().trim();

    if (s == 'accepted' ||
        s == 'offered' ||
        s == 'admitted' ||
        s == 'approved' ||
        s == 'conditional_offer') {
      return const _ApplicationStatusVisual(
        label: 'Accepted',
        lightTextColor: Color(0xFF115E59), // teal-800
        darkTextColor: Color(0xFF5EEAD4), // teal-300
        lightDotColor: Color(0xFF0D9488), // teal-600
        darkDotColor: Color(0xFF2DD4BF), // teal-400
        activeSegmentIndex: 3,
        segmentLabels: ['Applied', 'Verified', 'Review', 'Offer'],
        deadlinePrefix: 'Deposit due',
        deadlineValue: 'May 15, 2026',
      );
    }

    if (s == 'under_review' ||
        s == 'under review' ||
        s == 'in_review' ||
        s == 'reviewing') {
      return const _ApplicationStatusVisual(
        label: 'Under Review',
        lightTextColor: Color(0xFF5B21B6), // violet-800
        darkTextColor: Color(0xFFC4B5FD), // violet-300
        lightDotColor: Color(0xFF7C3AED), // violet-600
        darkDotColor: Color(0xFFA78BFA), // violet-400
        activeSegmentIndex: 2,
        segmentLabels: ['Applied', 'Verified', 'Review', 'Decision'],
        deadlinePrefix: 'Decision expected',
        deadlineValue: 'Apr 30, 2026',
      );
    }

    if (s == 'action_required' ||
        s == 'action required' ||
        s == 'pending' ||
        s == 'docs_needed' ||
        s == 'draft') {
      return const _ApplicationStatusVisual(
        label: 'Action Required',
        lightTextColor: Color(0xFF92400E), // amber-800
        darkTextColor: Color(0xFFFCD34D), // amber-300
        lightDotColor: Color(0xFFD97706), // amber-600
        darkDotColor: Color(0xFFFBBF24), // amber-400
        activeSegmentIndex: 1,
        segmentLabels: ['Applied', 'Docs Needed', 'Review', 'Decision'],
        deadlinePrefix: 'Documents due',
        deadlineValue: 'Apr 18, 2026',
        isActionRequired: true,
      );
    }

    if (s == 'rejected' || s == 'declined' || s == 'failed') {
      return const _ApplicationStatusVisual(
        label: 'Rejected',
        lightTextColor: Color(0xFF991B1B), // red-800
        darkTextColor: Color(0xFFFCA5A5), // red-300
        lightDotColor: Color(0xFFDC2626), // red-600
        darkDotColor: Color(0xFFF87171), // red-400
        activeSegmentIndex: 3,
        segmentLabels: ['Applied', 'Verified', 'Review', 'Decision'],
        deadlinePrefix: 'Status',
        deadlineValue: 'Decision finalized',
      );
    }

    // Default / Submitted
    return const _ApplicationStatusVisual(
      label: 'Submitted',
      lightTextColor: Color(0xFF075985), // sky-800
      darkTextColor: Color(0xFF7DD3FC), // sky-300
      lightDotColor: Color(0xFF0284C7), // sky-600
      darkDotColor: Color(0xFF38BDF8), // sky-400
      activeSegmentIndex: 0,
      segmentLabels: ['Submitted', 'Verify', 'Review', 'Decision'],
      deadlinePrefix: 'Review starts',
      deadlineValue: 'May 02, 2026',
    );
  }
}
