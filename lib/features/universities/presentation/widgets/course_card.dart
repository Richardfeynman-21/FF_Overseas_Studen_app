import 'package:flutter/material.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Detailed Liquid Glass Course Offering Card with Direct Apply action
class CourseCard extends StatelessWidget {
  final Course course;
  final bool isApplied;
  final bool isSubmitting;
  final VoidCallback onApply;

  const CourseCard({
    super.key,
    required this.course,
    this.isApplied = false,
    this.isSubmitting = false,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 14),
      borderColor: isApplied
          ? AppColors.trustTeal.withValues(alpha: isDark ? 0.65 : 0.55)
          : null,
      borderWidth: isApplied ? 1.5 : 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Field badge & Degree Level badge (overflow-safe)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.sapphireBright.withValues(alpha: 0.22)
                        : AppColors.sapphireBlue.withValues(alpha: 0.10),
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                    border: Border.all(
                      color: isDark
                          ? AppColors.sapphireBright.withValues(alpha: 0.45)
                          : AppColors.sapphireBlue.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    course.field,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11,
                      color: isDark
                          ? const Color(0xFF93C5FD)
                          : AppColors.sapphireBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceElevatedDark.withValues(alpha: 0.72)
                        : Colors.white.withValues(alpha: 0.75),
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.borderLight,
                    ),
                  ),
                  child: Text(
                    '${course.degreeLevel} • ${course.duration}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Course Name
          Text(
            course.courseName,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),

          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.8)
                : AppColors.borderLight.withValues(alpha: 0.75),
          ),
          const SizedBox(height: 12),

          // Course Specs Matrix (2 columns x 2 rows)
          Row(
            children: [
              Expanded(
                child: _buildSpecItem(
                  label: 'Annual Tuition',
                  value: course.tuition,
                  icon: Icons.attach_money_rounded,
                  isDark: isDark,
                  tabular: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSpecItem(
                  label: 'Target Intake',
                  value: course.intake,
                  icon: Icons.event_rounded,
                  isDark: isDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildSpecItem(
                  label: 'Min IELTS',
                  value: '${course.ieltsScore} Band',
                  icon: Icons.language_rounded,
                  isDark: isDark,
                  tabular: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSpecItem(
                  label: 'GRE / GMAT',
                  value: course.greRequired,
                  icon: Icons.edit_note_rounded,
                  isDark: isDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Scholarship estimate bar
          if (course.scholarship.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.secondary.withValues(alpha: 0.16)
                    : AppColors.secondarySubtle.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.secondary
                      .withValues(alpha: isDark ? 0.35 : 0.30),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.card_giftcard_rounded,
                    size: 16,
                    color: isDark
                        ? AppColors.secondaryLight
                        : AppColors.secondaryDark,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Scholarship: ${course.scholarship}',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.secondaryLight
                            : const Color(0xFF92400E),
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Footer: Acceptance Rate & Direct Apply CTA
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                // Acceptance Rate
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 16,
                      color: isDark
                          ? AppColors.trustTealBright
                          : AppColors.trustTealDark,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${course.acceptanceRate} acceptance',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: isDark
                            ? AppColors.trustTealBright
                            : AppColors.trustTealDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                // Direct Apply CTA
                if (isApplied)
                  Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.trustTeal
                          .withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusPill),
                      border: Border.all(
                        color: isDark
                            ? AppColors.trustTealBright
                            : AppColors.trustTeal,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: isDark
                              ? AppColors.trustTealBright
                              : AppColors.trustTealDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Applied',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.trustTealDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: isSubmitting ? null : onApply,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      backgroundColor: AppColors.secondary,
                      foregroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                      ),
                      elevation: 0,
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryDark,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.send_rounded, size: 15),
                              SizedBox(width: 6),
                              Text(
                                'Direct Apply',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecItem({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
    bool tabular = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            icon,
            size: 14,
            color:
                isDark ? AppColors.textMutedDark : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: isDark
                      ? AppColors.textMutedDark
                      : AppColors.textSecondaryLight,
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFeatures:
                      tabular ? const [FontFeature.tabularFigures()] : null,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
