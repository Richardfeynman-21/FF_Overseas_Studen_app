import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import 'app_chrome_controller.dart';

/// Interactive Liquid Glass backdrop featuring multi-layer radial orbs and a
/// subtle skyline silhouette that react to scroll depth, active tab section,
/// and user touch/pointer movement across the whole app.
///
/// Respects [MediaQuery.disableAnimationsOf] and test bindings to disable
/// continuous idle drift cleanly.
class AnimatedGradientBackdrop extends StatefulWidget {
  final Widget child;
  final bool showSkyline;

  const AnimatedGradientBackdrop({
    super.key,
    required this.child,
    this.showSkyline = true,
  });

  @override
  State<AnimatedGradientBackdrop> createState() =>
      _AnimatedGradientBackdropState();
}

class _AnimatedGradientBackdropState extends State<AnimatedGradientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (disableAnimations || isTestBinding) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ({Color primary, Color secondary, Color tertiary}) _branchPalette(
    int branch,
    bool isDark,
  ) {
    return switch (branch) {
      1 => (
          // Explore: Sky + Sapphire + Teal
          primary: AppColors.statusInfo,
          secondary: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
          tertiary: AppColors.trustTeal,
        ),
      2 => (
          // Apps: Violet + Sapphire + Teal
          primary: AppColors.statusUnderReview,
          secondary: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
          tertiary: AppColors.trustTeal,
        ),
      3 => (
          // Chat: Trust Teal + Sky + Sapphire
          primary: AppColors.trustTeal,
          secondary: AppColors.statusInfo,
          tertiary: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
        ),
      4 => (
          // Profile: Amber + Teal + Sapphire
          primary: AppColors.secondary,
          secondary: AppColors.trustTeal,
          tertiary: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
        ),
      _ => (
          // Home: Deep Sapphire + Trust Teal + Warm Amber
          primary: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
          secondary: AppColors.trustTeal,
          tertiary: AppColors.secondary,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final size = MediaQuery.sizeOf(context);
    final baseColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final instantMotion = disableAnimations || isTestBinding;

    return Container(
      color: baseColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ValueListenableBuilder<BackdropInteractionState>(
                  valueListenable: AppChromeController.instance.backdrop,
                  builder: (context, interaction, _) {
                    final palette =
                        _branchPalette(interaction.activeBranch, isDark);
                    final scroll = interaction.scrollOffset;
                    final scrollBoost = interaction.scrollIntensity;
                    final scrollPhase = (scroll / 420.0).clamp(0.0, 3.0);

                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final t = _controller.value;
                        final dx = math.sin(t * math.pi + scrollPhase) * 18.0;
                        final dy =
                            math.cos(t * math.pi + scrollPhase * 0.7) * 20.0;

                        // Multi-layer vertical scroll parallax & touch attraction
                        final p1 = (scroll * 0.14).clamp(0.0, 140.0);
                        final p2 = (scroll * 0.22).clamp(0.0, 190.0);
                        final p3 = (scroll * 0.10).clamp(0.0, 110.0);
                        final touchX =
                            (interaction.pointerNormalized.dx * size.width) -
                                150.0;
                        final touchY =
                            (interaction.pointerNormalized.dy * size.height) -
                                150.0;

                        final activeGlowAlpha = (isDark ? 0.14 : 0.10) +
                            (scrollBoost * (isDark ? 0.08 : 0.06));

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            // Ambient section-tinted sheen
                            AnimatedContainer(
                              duration: instantMotion
                                  ? Duration.zero
                                  : DesignTokens.slowMotion,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    palette.primary
                                        .withValues(alpha: isDark ? 0.12 : 0.08),
                                    baseColor.withValues(alpha: 0.0),
                                    palette.secondary
                                        .withValues(alpha: isDark ? 0.10 : 0.06),
                                  ],
                                ),
                              ),
                            ),

                            // Primary Section Orb (top-left, parallax drift)
                            Positioned(
                              top: -90 + dy - p1,
                              left: -80 + dx,
                              child: _LiquidOrb(
                                size: 330,
                                color: palette.primary.withValues(
                                  alpha: (isDark ? 0.26 : 0.17) +
                                      scrollBoost * 0.05,
                                ),
                                duration: instantMotion
                                    ? Duration.zero
                                    : DesignTokens.slowMotion,
                              ),
                            ),

                            // Secondary Section Orb (mid-right, counter parallax)
                            Positioned(
                              top: 170 - dy - p2 * 0.45,
                              right: -100 - dx,
                              child: _LiquidOrb(
                                size: 290,
                                color: palette.secondary.withValues(
                                  alpha: (isDark ? 0.21 : 0.16) +
                                      scrollBoost * 0.04,
                                ),
                                duration: instantMotion
                                    ? Duration.zero
                                    : DesignTokens.slowMotion,
                              ),
                            ),

                            // Tertiary Warm/Accent Orb (lower-left)
                            Positioned(
                              bottom: 100 + dx + p3 * 0.5,
                              left: -70 - dy * 0.5,
                              child: _LiquidOrb(
                                size: 260,
                                color: palette.tertiary.withValues(
                                  alpha: isDark ? 0.13 : 0.13,
                                ),
                                duration: instantMotion
                                    ? Duration.zero
                                    : DesignTokens.slowMotion,
                              ),
                            ),

                            // Interactive Pointer / Touch Reactive Halo Orb
                            AnimatedPositioned(
                              duration: instantMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 420),
                              curve: Curves.easeOutCubic,
                              left: touchX,
                              top: touchY,
                              child: _LiquidOrb(
                                size: 300,
                                color: palette.secondary
                                    .withValues(alpha: activeGlowAlpha),
                                duration: instantMotion
                                    ? Duration.zero
                                    : DesignTokens.standardMotion,
                              ),
                            ),

                            // Depth Orb (bottom-right)
                            Positioned(
                              bottom: -95 - dy * 0.6 + p1 * 0.25,
                              right: -20 + dx * 0.5,
                              child: _LiquidOrb(
                                size: 280,
                                color: palette.primary.withValues(
                                  alpha: isDark ? 0.22 : 0.13,
                                ),
                                duration: instantMotion
                                    ? Duration.zero
                                    : DesignTokens.slowMotion,
                              ),
                            ),

                            if (widget.showSkyline)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 68 - (p3 * 0.2),
                                height: 112,
                                child: CustomPaint(
                                  painter: _SkylineSilhouettePainter(
                                    color: (isDark
                                            ? Colors.white
                                            : palette.primary)
                                        .withValues(
                                            alpha: isDark ? 0.045 : 0.038),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _LiquidOrb extends StatelessWidget {
  final double size;
  final Color color;
  final Duration duration;

  const _LiquidOrb({
    required this.size,
    required this.color,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: color.a * 0.45),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

class _SkylineSilhouettePainter extends CustomPainter {
  final Color color;

  _SkylineSilhouettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()..moveTo(0, size.height);
    const heights = [
      0.30, 0.48, 0.25, 0.60, 0.35, 0.72, 0.42, 0.55,
      0.85, 0.45, 0.62, 0.38, 0.70, 0.40, 0.52, 0.68, 0.32,
    ];
    final step = size.width / heights.length;
    for (int i = 0; i < heights.length; i++) {
      final x = i * step;
      final topY = size.height * (1.0 - heights[i]);
      path.lineTo(x, topY);
      path.lineTo(x + step * 0.88, topY);
      path.lineTo(x + step * 0.88, size.height * 0.78);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SkylineSilhouettePainter oldDelegate) =>
      oldDelegate.color != color;
}
