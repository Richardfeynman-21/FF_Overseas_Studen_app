import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';

/// Liquid Glass container card featuring configurable backdrop blur,
/// translucent tint, 1.0px specular highlight border, and soft elevation shadow.
///
/// Set [enableBlur] to false on dense list items inside scrolling views that
/// already sit behind a blurred app bar/nav bar to keep frame times crisp.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double borderRadius;
  final double blurSigma;
  final bool enableBlur;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final Color? accentBorderColor;
  final double accentBorderWidth;
  final Axis accentBorderPosition;
  final List<BoxShadow>? customShadow;
  final String? semanticsLabel;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(DesignTokens.cardPadding),
    this.margin,
    this.onTap,
    this.borderRadius = DesignTokens.radiusCard,
    this.blurSigma = DesignTokens.blurMedium,
    this.enableBlur = true,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.accentBorderColor,
    this.accentBorderWidth = 3.0,
    this.accentBorderPosition = Axis.horizontal,
    this.customShadow,
    this.semanticsLabel,
  });

  /// Factory for bento metric/stat glass cards with an optional top accent bar.
  factory GlassCard.metric({
    Key? key,
    required Widget child,
    VoidCallback? onTap,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? accentColor,
    bool enableBlur = false,
  }) {
    return GlassCard(
      key: key,
      padding: padding ?? const EdgeInsets.all(DesignTokens.space16),
      margin: margin,
      onTap: onTap,
      enableBlur: enableBlur,
      accentBorderColor: accentColor,
      accentBorderWidth: accentColor != null ? 3.0 : 0.0,
      accentBorderPosition: Axis.horizontal,
      child: child,
    );
  }

  /// Factory for highlighted priority or counselor glass cards.
  factory GlassCard.highlight({
    Key? key,
    required Widget child,
    VoidCallback? onTap,
    Color accentColor = AppColors.secondary,
    EdgeInsetsGeometry? padding,
    bool enableBlur = true,
  }) {
    return GlassCard(
      key: key,
      padding: padding ?? const EdgeInsets.all(DesignTokens.cardPadding),
      accentBorderColor: accentColor,
      accentBorderWidth: 4.0,
      accentBorderPosition: Axis.vertical,
      onTap: onTap,
      enableBlur: enableBlur,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final effectiveTint = tintColor ??
        (isDark
            ? DesignTokens.glassTintDark(0.62)
            : DesignTokens.glassTintLight(0.74));

    final effectiveBorder = borderColor ??
        (isDark
            ? DesignTokens.glassBorderDark(0.95)
            : DesignTokens.glassBorderLight(0.88));

    final effectiveShadow = customShadow ??
        (isDark
            ? DesignTokens.glassShadowDark()
            : DesignTokens.glassShadowLight());

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (accentBorderColor != null && accentBorderWidth > 0) {
      if (accentBorderPosition == Axis.horizontal) {
        content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: accentBorderWidth,
              decoration: BoxDecoration(
                color: accentBorderColor,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(borderRadius),
                ),
              ),
            ),
            content,
          ],
        );
      } else {
        content = Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(left: accentBorderWidth),
              child: content,
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: accentBorderWidth,
              child: ColoredBox(color: accentBorderColor!),
            ),
          ],
        );
      }
    }

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: (isDark ? Colors.white : AppColors.sapphireBlue)
              .withValues(alpha: 0.08),
          highlightColor: (isDark ? Colors.white : AppColors.sapphireBlue)
              .withValues(alpha: 0.04),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: content,
          ),
        ),
      );
    }

    Widget surface = Container(
      decoration: BoxDecoration(
        gradient: tintColor == null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF1E293B).withValues(alpha: 0.66),
                        const Color(0xFF0F172A).withValues(alpha: 0.58),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.80),
                        Colors.white.withValues(alpha: 0.58),
                      ],
              )
            : null,
        color: tintColor != null ? effectiveTint : null,
        borderRadius: radius,
        border: Border.all(color: effectiveBorder, width: borderWidth),
      ),
      child: content,
    );

    if (enableBlur && blurSigma > 0) {
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: surface,
        ),
      );
    } else {
      surface = ClipRRect(
        borderRadius: radius,
        child: surface,
      );
    }

    Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: effectiveShadow,
      ),
      child: surface,
    );

    if (semanticsLabel != null) {
      card = Semantics(
        label: semanticsLabel,
        button: onTap != null,
        child: card,
      );
    }

    return card;
  }
}
