import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/avatar_stage.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Liquid Glass Telemetry Flight Path Hero Card featuring the architectural
/// backdrop grid, curved FF Signature Red Swoosh journey path, milestone dots,
/// 3D Flyer avatar ([AvatarStage]), and Apple-style 5-stage segmented track.
class WelcomeHeroCard extends StatelessWidget {
  final String studentName;
  final bool isVerifiedProfile;
  final int applicationsCount;
  final double averageProgress;
  final VoidCallback onResumePressed;

  const WelcomeHeroCard({
    super.key,
    required this.studentName,
    this.isVerifiedProfile = true,
    required this.applicationsCount,
    required this.averageProgress,
    required this.onResumePressed,
  });

  AvatarMilestoneStage get _stage {
    if (averageProgress >= 85) return AvatarMilestoneStage.visaApproved;
    if (averageProgress >= 65) return AvatarMilestoneStage.offer;
    if (isVerifiedProfile) return AvatarMilestoneStage.verified;
    return AvatarMilestoneStage.casual;
  }

  static const _stageTitles = [
    'Profile Ready',
    'Shortlisted',
    'Applied',
    'Offer Ready',
    'Boarding Pass',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progressRatio = (averageProgress / 100.0).clamp(0.0, 1.0);
    final stageNumber =
        averageProgress <= 0 ? 1 : (progressRatio * 5).ceil().clamp(1, 5);
    final stageTitle = _stageTitles[stageNumber - 1];
    final remaining = (5 - stageNumber).clamp(0, 4);
    final subtitleText = remaining == 0
        ? '${averageProgress.round()}% complete • Ready for takeoff'
        : '${averageProgress.round()}% complete • $remaining milestone${remaining == 1 ? '' : 's'} to takeoff';

    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final sapphireAccent =
        isDark ? const Color(0xFF7DD3FC) : AppColors.sapphireBlue;

    return GlassCard(
      borderRadius: DesignTokens.radiusHeroCard,
      blurSigma: DesignTokens.blurStrong,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DesignTokens.radiusHeroCard),
        child: Stack(
          children: [
            // Subtle architectural telemetry grid
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroGridPainter(isDark: isDark),
              ),
            ),
            // Soft ambient altitude glows
            Positioned(
              right: -32,
              top: -32,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8)
                      .withValues(alpha: isDark ? 0.10 : 0.12),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: 48,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.trustTeal
                      .withValues(alpha: isDark ? 0.08 : 0.10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.flight_takeoff_rounded,
                                  size: 14,
                                  color: sapphireAccent,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'Flight Path',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      color: sapphireAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Stage $stageNumber of 5 • $stageTitle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.25,
                                color: primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Spatial Red Swoosh Flight Path + 3D Flyer AvatarStage
                  SizedBox(
                    height: 158,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final effectiveProgress =
                            progressRatio == 0 ? 0.56 : progressRatio;
                        // Compute Flyer point along the cubic curve for smooth positioning
                        final avatarX = (w * (0.24 + effectiveProgress * 0.44))
                            .clamp(54.0, (w - 54.0).clamp(54.0, w));
                        final avatarBottom =
                            (22.0 + effectiveProgress * 30.0).clamp(18.0, 56.0);

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _SwooshFlightPathPainter(
                                  progress: effectiveProgress,
                                  isDark: isDark,
                                ),
                              ),
                            ),
                            // Destination Takeoff Plane Badge (top-right)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? AppColors.surfaceElevatedDark
                                          .withValues(alpha: 0.95)
                                      : Colors.white.withValues(alpha: 0.95),
                                  border: Border.all(
                                    color: AppColors.swooshRedDeep,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.swooshRedDeep
                                          .withValues(alpha: 0.16),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Transform.rotate(
                                  angle: 0.42,
                                  child: Icon(
                                    Icons.airplanemode_active_rounded,
                                    size: 18,
                                    color: sapphireAccent,
                                  ),
                                ),
                              ),
                            ),
                            // Destination Takeoff Label (bottom-right)
                            Positioned(
                              right: 0,
                              bottom: 6,
                              child: Text(
                                'Fall ’26 Takeoff',
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0.2,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                ),
                              ),
                            ),
                            // 3D Soft-Clay Flyer Medallion riding the Red Swoosh
                            Positioned(
                              left: (avatarX - 68)
                                  .clamp(0.0, (w - 136).clamp(0.0, w)),
                              bottom: avatarBottom,
                              width: 136,
                              child: Center(
                                child: AvatarStage(
                                  stage: _stage,
                                  size: 68,
                                  showStageBadge: false,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Apple-style Segmented 5-Stage Milestone Track
                  _MilestoneStrip(activeStage: stageNumber, isDark: isDark),
                  const SizedBox(height: 16),

                  // Sync caption + Resume Journey CTA
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '$applicationsCount active application${applicationsCount == 1 ? '' : 's'} synced',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 11,
                          letterSpacing: 0.1,
                          color: secondaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GlassButton(
                        label: 'Resume Journey',
                        trailingIcon: Icons.arrow_forward_rounded,
                        minHeight: 48,
                        onPressed: onResumePressed,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroGridPainter extends CustomPainter {
  final bool isDark;

  _HeroGridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? const Color(0xFF94A3B8).withValues(alpha: 0.06)
          : AppColors.sapphireBlue.withValues(alpha: 0.035)
      ..strokeWidth = 1.0;

    const step = 24.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _SwooshFlightPathPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _SwooshFlightPathPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(14, size.height * 0.80);
    final c1 = Offset(size.width * 0.30, size.height * 0.86);
    final c2 = Offset(size.width * 0.64, size.height * 0.64);
    final end = Offset(size.width - 22, 22);

    final fullPath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

    // Dotted future flight arc
    final metrics = fullPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;

    final trackPaint = Paint()
      ..color = isDark
          ? AppColors.borderDark
          : const Color(0xFFCBD5E1).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    const dashLen = 5.0;
    const gapLen = 7.0;
    double dist = 0;
    while (dist < metric.length) {
      final next = (dist + dashLen).clamp(0.0, metric.length);
      canvas.drawPath(metric.extractPath(dist, next), trackPaint);
      dist += dashLen + gapLen;
    }

    // Active FF Signature Red Swoosh portion with subtle glow
    final activeLen = metric.length * progress.clamp(0.18, 0.96);
    final activePath = metric.extractPath(0, activeLen);

    final glowPaint = Paint()
      ..color = AppColors.swooshRedDeep.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4.0);
    canvas.drawPath(activePath, glowPaint);

    final swooshPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          AppColors.swooshRedDeep,
          AppColors.swooshRed,
          AppColors.swooshRedDeep,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(activePath, swooshPaint);

    // Milestone dots along the curve
    for (final t in [0.0, 0.25, 0.72]) {
      final pos = metric.getTangentForOffset(metric.length * t)?.position;
      if (pos == null) continue;
      final reached = t <= progress;
      final dotColor = reached
          ? AppColors.trustTealDark
          : (isDark ? AppColors.surfaceElevatedDark : Colors.white);
      final strokeColor = reached
          ? Colors.white
          : (isDark ? AppColors.textMutedDark : const Color(0xFFCBD5E1));

      canvas.drawCircle(
        pos,
        reached ? 5.0 : 4.2,
        Paint()..color = dotColor,
      );
      canvas.drawCircle(
        pos,
        reached ? 5.0 : 4.2,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SwooshFlightPathPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}

class _MilestoneStrip extends StatelessWidget {
  final int activeStage;
  final bool isDark;

  const _MilestoneStrip({required this.activeStage, required this.isDark});

  static const _stages = [
    (label: 'Profile', icon: Icons.person_rounded),
    (label: 'Shortlist', icon: Icons.school_rounded),
    (label: 'Applied', icon: Icons.near_me_rounded),
    (label: 'Offer', icon: Icons.celebration_rounded),
    (label: 'Visa', icon: Icons.airplane_ticket_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final wellBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : AppColors.primary.withValues(alpha: 0.045);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: wellBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(_stages.length, (i) {
          final stageIndex = i + 1;
          final isCompleted = stageIndex < activeStage;
          final isActive = stageIndex == activeStage;
          final item = _stages[i];

          final IconData iconData;
          final Color fgColor;
          final Color? pillBg;

          if (isActive) {
            iconData = item.icon;
            fgColor = Colors.white;
            pillBg = isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;
          } else if (isCompleted) {
            iconData = item.icon;
            fgColor =
                isDark ? AppColors.trustTealBright : AppColors.trustTealDark;
            pillBg = null;
          } else {
            iconData = item.icon;
            fgColor =
                isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
            pillBg = null;
          }

          return Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(12),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: (isDark
                                  ? AppColors.sapphireBright
                                  : AppColors.sapphireBlue)
                              .withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(iconData, size: 14, color: fgColor),
                  const SizedBox(height: 3),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 10,
                      letterSpacing: 0,
                      fontWeight: isActive
                          ? FontWeight.w700
                          : (isCompleted ? FontWeight.w600 : FontWeight.w500),
                      color: fgColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
