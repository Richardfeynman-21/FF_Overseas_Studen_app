import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/text_styles.dart';

enum StatusBadgeSize { small, medium, large }

/// Reusable color-coded tactile status badge widget adhering to Stitch Phygital Trust System
class StatusBadge extends StatelessWidget {
  final String status;
  final StatusBadgeSize size;
  final bool showDot;
  final IconData? icon;
  final String? customLabel;
  final Color? customTextColor;
  final Color? customBgColor;

  const StatusBadge({
    super.key,
    required this.status,
    this.size = StatusBadgeSize.medium,
    this.showDot = true,
    this.icon,
    this.customLabel,
    this.customTextColor,
    this.customBgColor,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status.toLowerCase().trim());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor =
        customTextColor ?? (isDark ? config.darkTextColor : config.textColor);
    final bgColor =
        customBgColor ?? (isDark ? config.darkBgColor : config.bgColor);
    final label = customLabel ?? config.displayName;

    final padding = _getPadding();
    final textStyle = _getTextStyle().copyWith(color: textColor);
    final dotSize = _getDotSize();
    final iconSize = _getIconSize();

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: textColor.withValues(alpha: 0.25),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: iconSize),
            SizedBox(width: size == StatusBadgeSize.small ? 4 : 6),
          ] else if (showDot) ...[
            Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: size == StatusBadgeSize.small ? 4 : 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case StatusBadgeSize.small:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 2);
      case StatusBadgeSize.medium:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 4);
      case StatusBadgeSize.large:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
    }
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case StatusBadgeSize.small:
        return AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600);
      case StatusBadgeSize.medium:
        return AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600);
      case StatusBadgeSize.large:
        return AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.w600);
    }
  }

  double _getDotSize() {
    switch (size) {
      case StatusBadgeSize.small:
        return 5.0;
      case StatusBadgeSize.medium:
        return 6.5;
      case StatusBadgeSize.large:
        return 8.0;
    }
  }

  double _getIconSize() {
    switch (size) {
      case StatusBadgeSize.small:
        return 12.0;
      case StatusBadgeSize.medium:
        return 14.0;
      case StatusBadgeSize.large:
        return 16.0;
    }
  }

  _BadgeConfig _getStatusConfig(String rawStatus) {
    switch (rawStatus) {
      case 'accepted':
      case 'admitted':
      case 'approved':
      case 'success':
        return const _BadgeConfig(
          displayName: 'Accepted',
          textColor: AppColors.trustTealDark,
          bgColor: AppColors.trustTealSubtle,
          darkTextColor: Color(0xFF2DD4BF),
          darkBgColor: Color(0x330D9488),
        );

      case 'verified':
        return const _BadgeConfig(
          displayName: 'Verified',
          textColor: AppColors.trustTealDark,
          bgColor: AppColors.trustTealSubtle,
          darkTextColor: Color(0xFF2DD4BF),
          darkBgColor: Color(0x330D9488),
        );

      case 'submitted':
      case 'active':
        return const _BadgeConfig(
          displayName: 'Submitted',
          textColor: AppColors.statusInfoDark,
          bgColor: AppColors.statusInfoBg,
          darkTextColor: Color(0xFF38BDF8),
          darkBgColor: Color(0x330284C7),
        );

      case 'under_review':
      case 'under review':
      case 'in_review':
      case 'reviewing':
        return const _BadgeConfig(
          displayName: 'Under Review',
          textColor: AppColors.statusUnderReviewDark,
          bgColor: AppColors.statusUnderReviewBg,
          darkTextColor: Color(0xFFA78BFA),
          darkBgColor: Color(0x337C3AED),
        );

      case 'pending':
      case 'action_required':
      case 'waiting':
        return const _BadgeConfig(
          displayName: 'Pending',
          textColor: Color(0xFF92400E), // Amber 800 for WCAG AA contrast on #FEF3C7
          bgColor: AppColors.secondarySubtle,
          darkTextColor: Color(0xFFFBBF24),
          darkBgColor: Color(0x33F59E0B),
        );

      case 'rejected':
      case 'declined':
      case 'failed':
        return const _BadgeConfig(
          displayName: 'Rejected',
          textColor: AppColors.statusErrorDark,
          bgColor: AppColors.statusErrorBg,
          darkTextColor: Color(0xFFF87171),
          darkBgColor: Color(0x33EF4444),
        );

      case 'draft':
      default:
        final formattedName = rawStatus.isEmpty
            ? 'Draft'
            : rawStatus
                .split(RegExp(r'[_\s]+'))
                .map((word) => word.isNotEmpty
                    ? '${word[0].toUpperCase()}${word.substring(1)}'
                    : '')
                .join(' ');

        return _BadgeConfig(
          displayName: formattedName,
          textColor: AppColors.statusDraft,
          bgColor: AppColors.statusDraftBg,
          darkTextColor: const Color(0xFF94A3B8),
          darkBgColor: const Color(0x33334155),
        );
    }
  }
}

class _BadgeConfig {
  final String displayName;
  final Color textColor;
  final Color bgColor;
  final Color darkTextColor;
  final Color darkBgColor;

  const _BadgeConfig({
    required this.displayName,
    required this.textColor,
    required this.bgColor,
    required this.darkTextColor,
    required this.darkBgColor,
  });
}
