import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';

/// Reusable Liquid Glass filter and action chip preserving the StitchActionChip API.
class StitchActionChip extends StatelessWidget {
  final String label;
  final Widget? icon;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onSelected;
  final int? badgeCount;
  final bool isAccent;

  const StitchActionChip({
    super.key,
    required this.label,
    this.icon,
    this.isSelected = false,
    this.onTap,
    this.onSelected,
    this.badgeCount,
    this.isAccent = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final selectedBg = isAccent
        ? AppColors.secondaryDark
        : (isDark ? AppColors.sapphireBright : AppColors.primary);
    final selectedText = Colors.white;
    final selectedBorder = isAccent
        ? AppColors.secondaryDark
        : (isDark ? AppColors.sapphireBright : AppColors.primary);

    final unselectedBg = isDark
        ? AppColors.surfaceElevatedDark.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.76);
    final unselectedText =
        isDark ? AppColors.textSecondaryDark : AppColors.textPrimaryLight;
    final unselectedBorder = isDark
        ? AppColors.borderDark
        : Colors.white.withValues(alpha: 0.90);

    final radius = BorderRadius.circular(DesignTokens.radiusPill);

    return Semantics(
      button: (onTap ?? onSelected) != null,
      selected: isSelected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? onSelected,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: DesignTokens.fastMotion,
            curve: DesignTokens.springCurve,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? selectedBg : unselectedBg,
              borderRadius: radius,
              border: Border.all(
                color: isSelected ? selectedBorder : unselectedBorder,
                width: 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: selectedBg.withValues(alpha: 0.24),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isSelected ? selectedText : unselectedText,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.22)
                          : (isDark
                              ? AppColors.surfaceSecondaryDark
                              : AppColors.primarySubtle),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
