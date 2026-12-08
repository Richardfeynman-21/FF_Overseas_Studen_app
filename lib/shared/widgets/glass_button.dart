import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';

enum GlassButtonVariant { primary, secondary, teal, outline, ghost }

/// Pill-shaped Liquid Glass CTA button with 48px minimum tap height,
/// spring press scale, optional leading/trailing icons, and loading indicator.
class GlassButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final GlassButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final double minHeight;
  final String? semanticsLabel;

  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GlassButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.minHeight = 48.0,
    this.semanticsLabel,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onPressed != null && !widget.isLoading;

    final Color bg;
    final Color fg;
    final Color border;
    final bool useBlur;

    switch (widget.variant) {
      case GlassButtonVariant.primary:
        bg = isDark ? AppColors.sapphireBright : AppColors.primary;
        fg = Colors.white;
        border = Colors.white.withValues(alpha: 0.18);
        useBlur = false;
      case GlassButtonVariant.teal:
        bg = AppColors.trustTeal;
        fg = Colors.white;
        border = Colors.white.withValues(alpha: 0.22);
        useBlur = false;
      case GlassButtonVariant.secondary:
        bg = isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.78);
        fg = isDark ? AppColors.textPrimaryDark : AppColors.primary;
        border = isDark ? AppColors.borderDark : Colors.white.withValues(alpha: 0.9);
        useBlur = true;
      case GlassButtonVariant.outline:
        bg = Colors.transparent;
        fg = isDark ? AppColors.textPrimaryDark : AppColors.primary;
        border = isDark ? AppColors.borderDark : AppColors.borderLight;
        useBlur = false;
      case GlassButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isDark ? AppColors.textPrimaryDark : AppColors.sapphireBlue;
        border = Colors.transparent;
        useBlur = false;
    }

    final pillRadius = BorderRadius.circular(DesignTokens.radiusPill);

    Widget buttonBody = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? widget.onPressed : null,
        onHighlightChanged: (v) {
          if (!disableAnimations && mounted) setState(() => _pressed = v);
        },
        borderRadius: pillRadius,
        child: Container(
          constraints: BoxConstraints(minHeight: widget.minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: enabled ? bg : bg.withValues(alpha: 0.45),
            borderRadius: pillRadius,
            border: Border.all(color: border, width: 1.0),
          ),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(fg),
                  ),
                ),
                const SizedBox(width: 10),
              ] else if (widget.icon != null) ...[
                Icon(widget.icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.button.copyWith(color: fg),
                ),
              ),
              if (!widget.isLoading && widget.trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.trailingIcon, size: 18, color: fg),
              ],
            ],
          ),
        ),
      ),
    );

    if (useBlur) {
      buttonBody = ClipRRect(
        borderRadius: pillRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: DesignTokens.blurLight,
            sigmaY: DesignTokens.blurLight,
          ),
          child: buttonBody,
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticsLabel ?? widget.label,
      child: AnimatedScale(
        scale: _pressed && !disableAnimations ? 0.97 : 1.0,
        duration: DesignTokens.fastMotion,
        curve: DesignTokens.springCurve,
        child: buttonBody,
      ),
    );
  }
}
