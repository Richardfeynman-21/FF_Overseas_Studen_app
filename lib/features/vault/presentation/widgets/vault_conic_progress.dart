import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';

/// Conic / circular progress hero card displaying verified documents count,
/// multi-segment progress ring, pending pill, and trust shield accent.
class VaultConicProgress extends StatelessWidget {
  final int verifiedCount;
  final int totalCount;
  final int pendingCount;
  final int rejectedCount;
  final int notUploadedCount;

  const VaultConicProgress({
    super.key,
    required this.verifiedCount,
    required this.totalCount,
    required this.pendingCount,
    required this.rejectedCount,
    required this.notUploadedCount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final verifiedRatio =
        totalCount == 0 ? 0.0 : (verifiedCount / totalCount).clamp(0.0, 1.0);
    final pendingRatio =
        totalCount == 0 ? 0.0 : (pendingCount / totalCount).clamp(0.0, 1.0);
    final rejectedRatio =
        totalCount == 0 ? 0.0 : (rejectedCount / totalCount).clamp(0.0, 1.0);
    final percentage = (verifiedRatio * 100).round();
    final attentionCount = pendingCount + rejectedCount + notUploadedCount;

    return GlassCard(
      borderRadius: DesignTokens.radiusHeroCard,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Custom Multi-Segment Conic Progress Ring
              SizedBox(
                width: 88,
                height: 88,
                child: CustomPaint(
                  painter: _ConicProgressPainter(
                    verifiedRatio: verifiedRatio,
                    pendingRatio: pendingRatio,
                    rejectedRatio: rejectedRatio,
                    isDark: isDark,
                  ),
                  child: Center(
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? AppColors.surfaceDark.withValues(alpha: 0.92)
                            : Colors.white.withValues(alpha: 0.94),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedCountUp(
                            target: percentage,
                            suffix: '%',
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            'VERIFIED',
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 8.5,
                              color: AppColors.trustTeal,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Title, X / Y Verified, pending pill, trust shield accent
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.trustTeal
                            .withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                        border: Border.all(
                          color: AppColors.trustTeal.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            size: 12,
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.trustTealDark,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '256-bit Trust Shield',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.trustTealBright
                                    : AppColors.trustTealDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$verifiedCount / $totalCount Verified',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: attentionCount > 0
                                ? AppColors.secondary
                                    .withValues(alpha: isDark ? 0.20 : 0.14)
                                : AppColors.trustTeal
                                    .withValues(alpha: isDark ? 0.20 : 0.12),
                            borderRadius:
                                BorderRadius.circular(DesignTokens.radiusPill),
                          ),
                          child: Text(
                            attentionCount > 0
                                ? '$pendingCount pending · $attentionCount open'
                                : 'All docs verified',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: attentionCount > 0
                                  ? (isDark
                                      ? AppColors.secondaryLight
                                      : const Color(0xFF92400E))
                                  : (isDark
                                      ? AppColors.trustTealBright
                                      : AppColors.trustTealDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Divider(
            height: 1,
            thickness: 0.8,
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.8)
                : AppColors.borderLight.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 12),

          // Breakdown Summary Pills
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _buildSummaryItem(
                label: 'Verified',
                count: verifiedCount,
                color: isDark
                    ? AppColors.trustTealBright
                    : AppColors.trustTealDark,
                isDark: isDark,
              ),
              _buildSummaryItem(
                label: 'Pending',
                count: pendingCount,
                color: isDark
                    ? AppColors.secondaryLight
                    : AppColors.secondaryDark,
                isDark: isDark,
              ),
              _buildSummaryItem(
                label: 'Rejected',
                count: rejectedCount,
                color: AppColors.statusError,
                isDark: isDark,
              ),
              _buildSummaryItem(
                label: 'Missing',
                count: notUploadedCount,
                color: isDark
                    ? AppColors.textMutedDark
                    : AppColors.textMutedLight,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required int count,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$count $label',
          style: AppTextStyles.labelSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
      ],
    );
  }
}

class _ConicProgressPainter extends CustomPainter {
  final double verifiedRatio;
  final double pendingRatio;
  final double rejectedRatio;
  final bool isDark;

  _ConicProgressPainter({
    required this.verifiedRatio,
    required this.pendingRatio,
    required this.rejectedRatio,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 9.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    final trackPaint = Paint()
      ..color = isDark
          ? AppColors.surfaceSecondaryDark
          : AppColors.surfaceSecondaryLight
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);

    double currentStart = -math.pi / 2;

    void drawSegment(double ratio, Color color) {
      if (ratio <= 0.0) return;
      final sweep = 2 * math.pi * ratio;
      final paint = Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..style = PaintingStyle.stroke;
      canvas.drawArc(rect, currentStart, sweep, false, paint);
      currentStart += sweep;
    }

    drawSegment(verifiedRatio, AppColors.trustTealDark);
    drawSegment(pendingRatio, AppColors.secondaryDark);
    drawSegment(rejectedRatio, AppColors.statusErrorDark);
  }

  @override
  bool shouldRepaint(covariant _ConicProgressPainter oldDelegate) {
    return oldDelegate.verifiedRatio != verifiedRatio ||
        oldDelegate.pendingRatio != pendingRatio ||
        oldDelegate.rejectedRatio != rejectedRatio ||
        oldDelegate.isDark != isDark;
  }
}
