import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import 'glass_card.dart';

/// Backwards-compatible StitchCard upgraded to the Liquid Glass surface system.
/// Delegates to [GlassCard] while preserving all legacy factory constructors
/// and properties.
class StitchCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final Color? accentBorderColor;
  final double accentBorderWidth;
  final Axis accentBorderPosition;
  final List<BoxShadow>? customShadow;
  final Clip clipBehavior;
  final bool enableBlur;

  const StitchCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(DesignTokens.space16),
    this.margin,
    this.onTap,
    this.borderRadius = DesignTokens.radiusCard,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.accentBorderColor,
    this.accentBorderWidth = 3.0,
    this.accentBorderPosition = Axis.horizontal,
    this.customShadow,
    this.clipBehavior = Clip.antiAlias,
    this.enableBlur = false,
  });

  /// Factory constructor for bento metric / stat cards.
  factory StitchCard.metric({
    Key? key,
    required Widget child,
    VoidCallback? onTap,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? accentColor,
  }) {
    return StitchCard(
      key: key,
      padding: padding ?? const EdgeInsets.all(DesignTokens.space16),
      margin: margin,
      onTap: onTap,
      accentBorderColor: accentColor,
      accentBorderWidth: accentColor != null ? 3.0 : 0.0,
      accentBorderPosition: Axis.horizontal,
      child: child,
    );
  }

  /// Factory constructor for high-priority cards (counselor, urgent action).
  factory StitchCard.highlight({
    Key? key,
    required Widget child,
    VoidCallback? onTap,
    Color accentColor = AppColors.secondary,
  }) {
    return StitchCard(
      key: key,
      accentBorderColor: accentColor,
      accentBorderWidth: 4.0,
      accentBorderPosition: Axis.vertical,
      onTap: onTap,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: padding,
      margin: margin,
      onTap: onTap,
      borderRadius: borderRadius,
      tintColor: backgroundColor,
      borderColor: borderColor,
      borderWidth: borderWidth,
      accentBorderColor: accentBorderColor,
      accentBorderWidth: accentBorderWidth,
      accentBorderPosition: accentBorderPosition,
      customShadow: customShadow,
      enableBlur: enableBlur,
      child: child,
    );
  }
}
