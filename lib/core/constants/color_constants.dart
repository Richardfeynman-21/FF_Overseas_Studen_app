import 'package:flutter/material.dart';

/// App Color Palette & Stitch Phygital Trust Design Tokens
/// for FF Overseas Educational Consultancy Student Portal.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // PRIMARY BRAND TOKENS (Deep Authority Blue — Slate 900)
  // ---------------------------------------------------------------------------
  static const Color primary = Color(0xFF0F172A); // Deep Authority Blue
  static const Color primaryDark = Color(0xFF020617); // Slate 950 (Midnight)
  static const Color primaryLight = Color(0xFF1E293B); // Slate 800
  static const Color primaryMuted = Color(0xFF334155); // Slate 700
  static const Color primarySubtle = Color(0xFFF1F5F9); // Slate 100

  // ---------------------------------------------------------------------------
  // SECONDARY / ACCENT TOKENS (Vibrant Amber — Amber 500)
  // ---------------------------------------------------------------------------
  static const Color secondary = Color(0xFFF59E0B); // Vibrant Amber
  static const Color secondaryDark = Color(0xFFD97706); // Amber 600
  static const Color secondaryLight = Color(0xFFFBBF24); // Amber 400
  static const Color secondarySubtle = Color(0xFFFEF3C7); // Amber 100
  static const Color secondarySurface = Color(0xFFFFFBEB); // Amber 50

  // ---------------------------------------------------------------------------
  // TRUST / SUCCESS TOKENS (Trust Teal — Teal 600)
  // ---------------------------------------------------------------------------
  static const Color trustTeal = Color(0xFF0D9488); // Trust Teal (Signature)
  static const Color trustTealDark = Color(0xFF0F766E); // Teal 700
  static const Color trustTealLight = Color(0xFF14B8A6); // Teal 500
  static const Color trustTealBright = Color(0xFF2DD4BF); // Teal 400
  static const Color trustTealSubtle = Color(0xFFCCFBF1); // Teal 100
  static const Color trustTealSurface = Color(0xFFF0FDFA); // Teal 50

  // ---------------------------------------------------------------------------
  // BRAND & SWOOSH ACCENTS (Logo & Liquid Glass Refracted Orbs)
  // ---------------------------------------------------------------------------
  static const Color sapphireBlue = Color(0xFF003D87); // Brand Sapphire
  static const Color sapphireBright = Color(0xFF0A58CA); // Dark-mode Sapphire
  static const Color sapphireHover = Color(0xFF002B61);
  /// Brand-only crimson swoosh accent. Never use for errors or validation.
  static const Color swooshRed = Color(0xFFE11D2E);
  static const Color swooshRedDeep = Color(0xFFC41224);

  // ---------------------------------------------------------------------------
  // CANVAS & BACKGROUND TOKENS
  // ---------------------------------------------------------------------------
  static const Color backgroundLight =
      Color(0xFFF8FAFC); // Clean Canvas (Slate 50)
  static const Color backgroundDark =
      Color(0xFF020617); // Slate 950 Liquid Glass Dark Canvas
  static const Color canvasLight = Color(0xFFF8FAFC);
  static const Color canvasDark = Color(0xFF020617);

  // ---------------------------------------------------------------------------
  // SURFACE & CONTAINER TOKENS
  // ---------------------------------------------------------------------------
  static const Color surfaceLight = Color(0xFFFFFFFF); // Pure White Surface
  static const Color surfaceDark = Color(0xFF0F172A); // Slate 900 Dark Card
  static const Color surfaceElevatedDark = Color(0xFF1E293B); // Slate 800 Elevated
  static const Color surfaceSecondaryLight = Color(0xFFF1F5F9); // Slate 100
  static const Color surfaceSecondaryDark = Color(0xFF1E293B); // Slate 800

  // Card Colors
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF0F172A);

  // ---------------------------------------------------------------------------
  // MICRO-BORDER & DIVIDER TOKENS (1.0px Tactile Micro-borders)
  // ---------------------------------------------------------------------------
  static const Color borderLight = Color(0xFFE2E8F0); // Slate 200 (1.0px)
  static const Color borderDark = Color(0xFF334155); // Slate 700 (1.0px)
  static const Color dividerLight = Color(0xFFE2E8F0);
  static const Color dividerDark = Color(0xFF334155);

  // ---------------------------------------------------------------------------
  // TEXT & TYPOGRAPHY TOKENS
  // ---------------------------------------------------------------------------
  static const Color textPrimaryLight = Color(0xFF0F172A); // Slate 900
  static const Color textPrimaryDark = Color(0xFFF8FAFC); // Slate 50

  static const Color textSecondaryLight = Color(0xFF475569); // Slate 600
  static const Color textSecondaryDark = Color(0xFF94A3B8); // Slate 400

  static const Color textMutedLight = Color(0xFF94A3B8); // Slate 400
  static const Color textMutedDark = Color(0xFF64748B); // Slate 500

  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textAmber = Color(0xFFD97706);
  static const Color textTeal = Color(0xFF0D9488);

  // ---------------------------------------------------------------------------
  // STATUS & SEMANTIC TOKENS
  // ---------------------------------------------------------------------------
  // Verified / Accepted / Success (Trust Teal / Emerald)
  static const Color statusSuccess = Color(0xFF0D9488); // Trust Teal
  static const Color statusSuccessBg = Color(0xFFCCFBF1);
  static const Color statusSuccessDark = Color(0xFF0F766E);
  static const Color statusVerified = Color(0xFF0D9488);
  static const Color statusVerifiedBg = Color(0xFFCCFBF1);
  static const Color statusAccepted = Color(0xFF0D9488);
  static const Color statusAcceptedBg = Color(0xFFCCFBF1);

  // Pending / Action Required / Warning (Vibrant Amber)
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusWarningBg = Color(0xFFFEF3C7);
  static const Color statusWarningDark = Color(0xFFD97706);
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusPendingBg = Color(0xFFFEF3C7);

  // Rejected / Error (Red 500)
  static const Color statusError = Color(0xFFEF4444);
  static const Color statusErrorBg = Color(0xFFFEE2E2);
  static const Color statusErrorDark = Color(0xFFDC2626);
  static const Color statusRejected = Color(0xFFEF4444);
  static const Color statusRejectedBg = Color(0xFFFEE2E2);
  static const Color error = Color(0xFFEF4444);
  static const Color accentRed = Color(0xFFEF4444);

  // Submitted / Active (Sky 600)
  static const Color statusInfo = Color(0xFF0284C7);
  static const Color statusInfoBg = Color(0xFFE0F2FE);
  static const Color statusInfoDark = Color(0xFF0369A1);
  static const Color statusSubmitted = Color(0xFF0284C7);
  static const Color statusSubmittedBg = Color(0xFFE0F2FE);

  // Under Review (Violet 600)
  static const Color statusUnderReview = Color(0xFF7C3AED);
  static const Color statusUnderReviewBg = Color(0xFFEDE9FE);
  static const Color statusUnderReviewDark = Color(0xFF6D28D9);

  // Draft (Slate 500)
  static const Color statusDraft = Color(0xFF64748B);
  static const Color statusDraftBg = Color(0xFFF1F5F9);

  // ---------------------------------------------------------------------------
  // SHIMMER & SKELETON TOKENS
  // ---------------------------------------------------------------------------
  static const Color shimmerBaseLight = Color(0xFFE2E8F0);
  static const Color shimmerHighlightLight = Color(0xFFF8FAFC);
  static const Color shimmerBaseDark = Color(0xFF1E293B);
  static const Color shimmerHighlightDark = Color(0xFF334155);

  // ---------------------------------------------------------------------------
  // GLASSMORPHISM & OVERLAY TOKENS
  // ---------------------------------------------------------------------------
  static const Color glassFillLight = Color(0xB8FFFFFF); // 72% opacity
  static const Color glassFillDark = Color(0x9E0F172A); // 62% opacity
  static const Color glassBorderLight = Color(0xD9FFFFFF);
  static const Color glassBorderDark = Color(0xFF334155);

  // ---------------------------------------------------------------------------
  // GRADIENTS (Stitch Liquid Glass Authority, Ambient Depths & Highlights)
  // ---------------------------------------------------------------------------
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F172A), Color(0xFF003D87)],
  );

  static const LinearGradient sapphireTealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF003D87), Color(0xFF0D9488)],
  );

  static const LinearGradient swooshGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFE11D2E), Color(0xFFF59E0B)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF020617), Color(0xFF0F172A), Color(0xFF1E293B)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
  );

  static const LinearGradient trustGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
  );

  static const LinearGradient cardDarkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
  );
}
