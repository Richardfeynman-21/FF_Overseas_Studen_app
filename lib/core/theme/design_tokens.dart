import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/color_constants.dart';

/// Design tokens for the FF Overseas Liquid Glass Design System.
///
/// Built on an 8pt spatial grid with generous 24–32px card radii,
/// pill interactive controls, configurable backdrop blur sigmas,
/// and subtle specular glass shadows.
class DesignTokens {
  DesignTokens._();

  // ---------------------------------------------------------------------------
  // SPACING (8pt Grid)
  // ---------------------------------------------------------------------------
  static const double space2 = 2.0;
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;
  static const double space40 = 40.0;
  static const double space48 = 48.0;
  static const double space64 = 64.0;

  static const double pagePadding = 20.0;
  static const double sectionGap = 20.0;
  static const double cardPadding = 20.0;

  // ---------------------------------------------------------------------------
  // RADII (24–32px Cards, Pill Controls)
  // ---------------------------------------------------------------------------
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 16.0;
  static const double radiusChip = 20.0;
  static const double radiusCard = 24.0;
  static const double radiusHeroCard = 28.0;
  static const double radiusSheet = 32.0;
  static const double radiusPill = 999.0;

  // ---------------------------------------------------------------------------
  // BLUR SIGMAS (Configurable & Performance-Budgeted)
  // ---------------------------------------------------------------------------
  static const double blurLight = 12.0;
  static const double blurMedium = 20.0;
  static const double blurStrong = 28.0;
  static const double blurOrb = 60.0;

  // ---------------------------------------------------------------------------
  // GLASS TINTS & SPECULAR BORDERS
  // ---------------------------------------------------------------------------
  static Color glassTintLight([double alpha = 0.72]) =>
      Colors.white.withValues(alpha: alpha);

  static Color glassTintDark([double alpha = 0.62]) =>
      const Color(0xFF0F172A).withValues(alpha: alpha);

  static Color glassBorderLight([double alpha = 0.85]) =>
      Colors.white.withValues(alpha: alpha);

  static Color glassBorderDark([double alpha = 0.85]) =>
      AppColors.borderDark.withValues(alpha: alpha);

  // ---------------------------------------------------------------------------
  // ELEVATION & SHADOW TOKENS
  // ---------------------------------------------------------------------------
  static List<BoxShadow> glassShadowLight() => [
        BoxShadow(
          color: AppColors.sapphireBlue.withValues(alpha: 0.08),
          blurRadius: 28,
          offset: const Offset(0, 10),
          spreadRadius: -6,
        ),
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> glassShadowDark() => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.42),
          blurRadius: 32,
          offset: const Offset(0, 14),
          spreadRadius: -8,
        ),
      ];

  static List<BoxShadow> floatingNavShadow(bool isDark) => isDark
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.50),
            blurRadius: 32,
            offset: const Offset(0, 14),
            spreadRadius: -6,
          ),
        ]
      : [
          BoxShadow(
            color: AppColors.sapphireBlue.withValues(alpha: 0.16),
            blurRadius: 36,
            offset: const Offset(0, 16),
            spreadRadius: -10,
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ];

  static ImageFilter blurFilter(double sigma) =>
      ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);

  // ---------------------------------------------------------------------------
  // MOTION DURATIONS & CURVES
  // ---------------------------------------------------------------------------
  static const Duration fastMotion = Duration(milliseconds: 180);
  static const Duration standardMotion = Duration(milliseconds: 280);
  static const Duration slowMotion = Duration(milliseconds: 450);
  static const Curve springCurve = Curves.easeOutCubic;
}
