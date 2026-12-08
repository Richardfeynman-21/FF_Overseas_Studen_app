import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';

/// Smooth count-up numeric text widget that respects [MediaQuery.disableAnimationsOf].
class AnimatedCountUp extends StatelessWidget {
  final int target;
  final String suffix;
  final String prefix;
  final TextStyle? style;

  const AnimatedCountUp({
    super.key,
    required this.target,
    this.prefix = '',
    this.suffix = '',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      return Text('$prefix$target$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target.toDouble()),
      duration: DesignTokens.slowMotion,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(
          '$prefix${value.round()}$suffix',
          style: style,
        );
      },
    );
  }
}

/// Brand-aligned pull-to-refresh wrapper using Trust Teal / Sapphire accents.
class SwooshRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const SwooshRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.swooshRed,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.surfaceDark
          : Colors.white,
      strokeWidth: 2.6,
      child: child,
    );
  }
}
