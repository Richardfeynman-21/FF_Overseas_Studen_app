import 'package:flutter/material.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/country_flag.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import 'university_card.dart';

/// Liquid Glass bottom sheet modal presenting a side-by-side comparison matrix
/// of up to 3 universities.
class ComparisonModal extends StatelessWidget {
  final List<University> universities;
  final ValueChanged<String> onSelectUniversity;
  final ValueChanged<String> onRemoveUniversity;

  const ComparisonModal({
    super.key,
    required this.universities,
    required this.onSelectUniversity,
    required this.onRemoveUniversity,
  });

  static void show(
    BuildContext context, {
    required List<University> universities,
    required ValueChanged<String> onSelectUniversity,
    required ValueChanged<String> onRemoveUniversity,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.38),
      builder: (ctx) => ComparisonModal(
        universities: universities,
        onSelectUniversity: onSelectUniversity,
        onRemoveUniversity: onRemoveUniversity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.width < 360;
    final labelWidth = isCompact ? 76.0 : 96.0;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: screenSize.height * 0.86),
      child: GlassBottomSheet(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Title Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'University Comparison Matrix',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Side-by-side evaluation of ${universities.length} institutions',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close comparison',
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Side-by-side scrollable matrix
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Universities Header Row
                    _buildSideBySideRow(
                      context,
                      labelWidth: labelWidth,
                      label: 'Institution',
                      cells: universities.map((u) {
                        return Column(
                          children: [
                            UniversityCrestAvatar(
                              university: u,
                              size: 44,
                              borderRadius: 12,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              u.shortName.isNotEmpty ? u.shortName : u.name,
                              style: AppTextStyles.labelMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CountryFlag(
                                    countryCode: u.countryCode, size: 12),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    u.country,
                                    style: AppTextStyles.caption.copyWith(
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () {
                                onRemoveUniversity(u.id);
                                if (universities.length <= 1) {
                                  Navigator.of(context).pop();
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                child: Text(
                                  'Remove',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 6),

                    // Profile Match Row
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'Profile Match',
                      icon: Icons.auto_awesome_rounded,
                      values: universities
                          .map((u) => '${computeUniversityMatchPercent(u)}%')
                          .toList(),
                      valueColor: isDark
                          ? AppColors.trustTealBright
                          : AppColors.trustTealDark,
                      highlight: true,
                    ),

                    // QS Ranking Row
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'QS World Rank',
                      icon: Icons.military_tech_rounded,
                      values: universities.map((u) => u.ranking).toList(),
                      valueColor: isDark
                          ? AppColors.secondaryLight
                          : AppColors.secondaryDark,
                      highlight: true,
                    ),

                    // Acceptance Rate
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'Acceptance Rate',
                      icon: Icons.pie_chart_outline_rounded,
                      values:
                          universities.map((u) => u.acceptanceRate).toList(),
                    ),

                    // Tuition Range
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'Annual Tuition',
                      icon: Icons.account_balance_wallet_outlined,
                      values: universities.map((u) => u.tuitionRange).toList(),
                    ),

                    // Scholarship Available
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'Scholarships',
                      icon: Icons.card_giftcard_rounded,
                      values: universities.map((u) => u.scholarship).toList(),
                    ),

                    // Programs Count
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'Programs',
                      icon: Icons.school_outlined,
                      values: universities
                          .map((u) => '${u.programsCount}+ Courses')
                          .toList(),
                    ),

                    // Minimum IELTS
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'Min. IELTS',
                      icon: Icons.language_rounded,
                      values: universities.map((u) {
                        if (u.courses.isEmpty) return '6.5';
                        final scores = u.courses
                            .map((c) => double.tryParse(c.ieltsScore) ?? 6.5);
                        final minScore = scores.reduce((a, b) => a < b ? a : b);
                        return '$minScore Band';
                      }).toList(),
                    ),

                    // GRE Requirement
                    _buildMatrixRow(
                      context,
                      labelWidth: labelWidth,
                      attribute: 'GRE / GMAT',
                      icon: Icons.assignment_outlined,
                      values: universities.map((u) {
                        final hasRequired = u.courses
                            .any((c) => c.greRequired.contains('Required'));
                        final hasOptional = u.courses
                            .any((c) => c.greRequired.contains('Optional'));
                        if (hasRequired) return 'Required';
                        if (hasOptional) return 'Optional';
                        return 'Not Required';
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    // Action Row: View Details CTA per university
                    Row(
                      children: [
                        SizedBox(width: labelWidth),
                        ...universities.map((u) {
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  onSelectUniversity(u.id);
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  backgroundColor: isDark
                                      ? AppColors.sapphireBright
                                      : AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        DesignTokens.radiusPill),
                                  ),
                                  elevation: 0,
                                ),
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'View Details',
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSideBySideRow(
    BuildContext context, {
    required double labelWidth,
    required String label,
    required List<Widget> cells,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.secondaryLight
                    : AppColors.secondaryDark,
              ),
            ),
          ),
        ),
        ...cells.map((cell) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: cell,
              ),
            )),
      ],
    );
  }

  Widget _buildMatrixRow(
    BuildContext context, {
    required double labelWidth,
    required String attribute,
    required IconData icon,
    required List<String> values,
    bool highlight = false,
    Color? valueColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: labelWidth,
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 14,
                  color: isDark
                      ? AppColors.secondaryLight
                      : AppColors.secondaryDark,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    attribute,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          ...values.map((v) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    v,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11.5,
                      fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                      color: valueColor ??
                          (isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
