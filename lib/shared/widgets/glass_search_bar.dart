import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';

/// Frosted Liquid Glass pill search bar with clear trigger and optional filter action.
class GlassSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final bool hasActiveFilters;
  final bool enableBlur;

  const GlassSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search...',
    this.onChanged,
    this.onClear,
    this.onFilterTap,
    this.hasActiveFilters = false,
    this.enableBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(DesignTokens.radiusPill);

    final field = Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.78),
        borderRadius: radius,
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.90),
          width: 1.0,
        ),
        boxShadow: isDark
            ? DesignTokens.glassShadowDark()
            : DesignTokens.glassShadowLight(),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 20,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.textMutedDark
                      : AppColors.textMutedLight,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (controller != null && controller!.text.isNotEmpty)
            Semantics(
              button: true,
              label: 'Clear search',
              child: IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                onPressed: () {
                  controller!.clear();
                  onChanged?.call('');
                  onClear?.call();
                },
              ),
            ),
          if (onFilterTap != null)
            Semantics(
              button: true,
              label: 'Open filters',
              child: InkWell(
                onTap: onFilterTap,
                borderRadius: radius,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasActiveFilters
                        ? AppColors.trustTeal
                        : (isDark
                            ? AppColors.surfaceElevatedDark
                            : AppColors.primarySubtle),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: hasActiveFilters
                        ? Colors.white
                        : (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.primary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (!enableBlur) return field;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: DesignTokens.blurLight,
          sigmaY: DesignTokens.blurLight,
        ),
        child: field,
      ),
    );
  }
}
