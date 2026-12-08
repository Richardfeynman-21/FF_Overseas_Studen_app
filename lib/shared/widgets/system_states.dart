import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';
import 'glass_button.dart';
import 'glass_card.dart';

/// Liquid Glass empty state card.
class GlassEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GlassEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.space24),
        child: GlassCard(
          enableBlur: false,
          padding: const EdgeInsets.all(DesignTokens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.sapphireBlue.withValues(alpha: 0.12),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
                ),
              ),
              const SizedBox(height: DesignTokens.space16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: DesignTokens.space8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: DesignTokens.space20),
                GlassButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  expand: false,
                  variant: GlassButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Liquid Glass error state card with retry button.
class GlassErrorState extends StatelessWidget {
  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  const GlassErrorState({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.retryLabel = 'Try Again',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.space24),
        child: GlassCard(
          enableBlur: false,
          borderColor: AppColors.statusError.withValues(alpha: 0.35),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.statusError.withValues(alpha: 0.12),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 28,
                  color: AppColors.statusError,
                ),
              ),
              const SizedBox(height: DesignTokens.space16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: DesignTokens.space8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: DesignTokens.space20),
                GlassButton(
                  label: retryLabel,
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact Liquid Glass offline banner.
class GlassOfflineBanner extends StatelessWidget {
  final VoidCallback? onRetry;

  const GlassOfflineBanner({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderColor: AppColors.secondary.withValues(alpha: 0.45),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: AppColors.secondaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Offline mode — changes will sync automatically.',
              style: AppTextStyles.labelSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}

/// Liquid Glass skeleton shimmer placeholder card.
class GlassSkeletonCard extends StatelessWidget {
  final double height;

  const GlassSkeletonCard({super.key, this.height = 104});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final box = GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 14,
              width: 150,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.shimmerBaseDark
                    : AppColors.shimmerBaseLight,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.shimmerBaseDark
                    : AppColors.shimmerBaseLight,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            Container(
              height: 12,
              width: 200,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.shimmerBaseDark
                    : AppColors.shimmerBaseLight,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );

    if (disableAnimations) return box;

    return Shimmer.fromColors(
      baseColor:
          isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBaseLight,
      highlightColor: isDark
          ? AppColors.shimmerHighlightDark
          : AppColors.shimmerHighlightLight,
      child: box,
    );
  }
}
