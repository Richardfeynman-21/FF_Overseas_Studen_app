import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';

enum GlassToastType { info, success, warning, error }

/// Floating Liquid Glass toast notification helper.
class GlassToast {
  GlassToast._();

  static void show(
    BuildContext context, {
    required String message,
    GlassToastType type = GlassToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 92),
        padding: EdgeInsets.zero,
        content: _GlassToastCard(message: message, type: type),
      ),
    );
  }
}

class _GlassToastCard extends StatelessWidget {
  final String message;
  final GlassToastType type;

  const _GlassToastCard({required this.message, required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (IconData icon, Color accent) = switch (type) {
      GlassToastType.success => (Icons.check_circle_rounded, AppColors.trustTeal),
      GlassToastType.warning => (Icons.warning_amber_rounded, AppColors.secondaryDark),
      GlassToastType.error => (Icons.error_outline_rounded, AppColors.statusError),
      GlassToastType.info => (Icons.info_outline_rounded, AppColors.sapphireBlue),
    };

    final radius = BorderRadius.circular(DesignTokens.radiusPill);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: DesignTokens.blurMedium,
          sigmaY: DesignTokens.blurMedium,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F172A).withValues(alpha: 0.88)
                : Colors.white.withValues(alpha: 0.90),
            borderRadius: radius,
            border: Border.all(
              color: accent.withValues(alpha: 0.45),
              width: 1.0,
            ),
            boxShadow: isDark
                ? DesignTokens.glassShadowDark()
                : DesignTokens.glassShadowLight(),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 17, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
