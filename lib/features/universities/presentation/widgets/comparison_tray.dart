import 'package:flutter/material.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import 'university_card.dart';

/// Floating dark Liquid Glass University Comparison Dock (select up to 3 universities)
class ComparisonTray extends StatelessWidget {
  final List<University> universities;
  final VoidCallback onComparePressed;
  final ValueChanged<String> onRemoveUniversity;
  final VoidCallback onClearAll;

  const ComparisonTray({
    super.key,
    required this.universities,
    required this.onComparePressed,
    required this.onRemoveUniversity,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    if (universities.isEmpty) return const SizedBox.shrink();

    final isReady = universities.length >= 2;

    return GlassCard(
      enableBlur: true,
      blurSigma: DesignTokens.blurStrong,
      borderRadius: DesignTokens.radiusCard,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      tintColor: const Color(0xFF0F172A).withValues(alpha: 0.90),
      borderColor: Colors.white.withValues(alpha: 0.16),
      customShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.36),
          blurRadius: 28,
          offset: const Offset(0, 12),
          spreadRadius: -4,
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row with count and clear
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.trustTeal.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              AppColors.trustTealBright.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Icon(
                        Icons.compare_arrows_rounded,
                        size: 15,
                        color: AppColors.trustTealBright,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Compare Universities (${universities.length}/3)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Clear all selected universities',
                child: InkWell(
                  onTap: onClearAll,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      'Clear All',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Selected universities chips and Compare Button
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: universities.map((u) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.only(
                            left: 5, right: 6, top: 4, bottom: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(DesignTokens.radiusPill),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            UniversityCrestAvatar(
                              university: u,
                              size: 22,
                              borderRadius: 7,
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 96),
                              child: Text(
                                u.shortName.isNotEmpty ? u.shortName : u.name,
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Semantics(
                              button: true,
                              label: 'Remove ${u.shortName} from comparison',
                              child: InkWell(
                                onTap: () => onRemoveUniversity(u.id),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 15,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Compare Now Button
              ElevatedButton(
                onPressed: isReady ? onComparePressed : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  backgroundColor: AppColors.trustTeal,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white.withValues(alpha: 0.10),
                  disabledForegroundColor: Colors.white.withValues(alpha: 0.55),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.analytics_outlined, size: 15),
                    const SizedBox(width: 5),
                    Text(
                      isReady ? 'Compare Now' : 'Select 2+',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
