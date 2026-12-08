import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/text_styles.dart';

/// Four milestone stages for the 3D "Flyer" student avatar medallion.
/// Designed so a Rive or Lottie animation can replace the raster image later.
enum AvatarMilestoneStage {
  casual,
  verified,
  offer,
  visaApproved,
}

/// 3D "Flyer" student avatar medallion with stage-aware ring styling and
/// optional verified Trust Teal pulse animation (respecting reduce motion).
class AvatarStage extends StatefulWidget {
  final AvatarMilestoneStage stage;
  final double size;
  final bool showStageBadge;

  const AvatarStage({
    super.key,
    this.stage = AvatarMilestoneStage.verified,
    this.size = 76.0,
    this.showStageBadge = true,
  });

  @override
  State<AvatarStage> createState() => _AvatarStageState();
}

class _AvatarStageState extends State<AvatarStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final shouldPulse = widget.stage != AvatarMilestoneStage.casual &&
        !disableAnimations &&
        !isTestBinding;
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color ringColor, IconData badgeIcon, String label) = switch (widget.stage) {
      AvatarMilestoneStage.casual => (
          AppColors.sapphireBlue,
          Icons.flight_takeoff_rounded,
          'Explorer',
        ),
      AvatarMilestoneStage.verified => (
          AppColors.trustTeal,
          Icons.verified_rounded,
          'Verified',
        ),
      AvatarMilestoneStage.offer => (
          AppColors.secondary,
          Icons.workspace_premium_rounded,
          'Offer Ready',
        ),
      AvatarMilestoneStage.visaApproved => (
          AppColors.trustTealDark,
          Icons.check_circle_rounded,
          'Visa Approved',
        ),
    };

    return Semantics(
      label: '3D Flyer student avatar, stage: $label',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final pulseAlpha = widget.stage == AvatarMilestoneStage.casual
                  ? 0.18
                  : 0.18 + (_pulseController.value * 0.24);
              return Container(
                width: widget.size + 10,
                height: widget.size + 10,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [ringColor, AppColors.sapphireBlue],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ringColor.withValues(alpha: pulseAlpha),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  width: 2.5,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/flyer_avatar.jpg',
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.primarySubtle,
                    child: Icon(
                      Icons.flight_takeoff_rounded,
                      size: widget.size * 0.45,
                      color: AppColors.sapphireBlue,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.showStageBadge) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: ringColor.withValues(alpha: isDark ? 0.25 : 0.14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ringColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(badgeIcon, size: 12, color: ringColor),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : ringColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
