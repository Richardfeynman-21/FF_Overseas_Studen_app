import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/theme_provider.dart';

/// Floating pill-shaped Liquid Glass AppBar matching the Stitch redesign.
/// Supports both the branded portal header (logo, theme toggle, notifications,
/// profile avatar) and contextual sub-screen headers with a back button.
class GlassAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final bool showBrandLogo;
  final bool showThemeToggle;
  final bool showNotificationButton;
  final bool showProfileAvatar;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onBack;
  final List<Widget>? trailingActions;

  const GlassAppBar({
    super.key,
    this.title = 'FF Overseas',
    this.subtitle = 'Student Portal',
    this.showBackButton = false,
    this.showBrandLogo = true,
    this.showThemeToggle = true,
    this.showNotificationButton = true,
    this.showProfileAvatar = true,
    this.hasUnreadNotifications = true,
    this.onNotificationTap,
    this.onBack,
    this.trailingActions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final pillRadius = BorderRadius.circular(DesignTokens.radiusPill);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: pillRadius,
            boxShadow: isDark
                ? DesignTokens.glassShadowDark()
                : DesignTokens.glassShadowLight(),
          ),
          child: ClipRRect(
            borderRadius: pillRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: DesignTokens.blurStrong,
                sigmaY: DesignTokens.blurStrong,
              ),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            const Color(0xFF1E293B).withValues(alpha: 0.72),
                            const Color(0xFF0F172A).withValues(alpha: 0.62),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.82),
                            Colors.white.withValues(alpha: 0.62),
                          ],
                  ),
                  borderRadius: pillRadius,
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : Colors.white.withValues(alpha: 0.88),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    if (showBackButton) ...[
                      _GlassIconCircle(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: 'Back',
                        onTap: onBack ?? () => context.pop(),
                        isDark: isDark,
                        disableAnimations: disableAnimations,
                      ),
                      const SizedBox(width: 8),
                    ] else if (showBrandLogo) ...[
                      Container(
                        width: 34,
                        height: 34,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.95)
                              : Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Image.asset(
                          'assets/images/ff_logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.flight_takeoff,
                            size: 18,
                            color: AppColors.sapphireBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.sapphireBlue,
                            ),
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty)
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (trailingActions != null) ...trailingActions!,
                    if (showThemeToggle) ...[
                      const SizedBox(width: 4),
                      _GlassIconCircle(
                        icon: isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        iconColor:
                            isDark ? AppColors.secondaryLight : null,
                        semanticLabel: 'Toggle light and dark mode',
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .toggleLightDark(
                              currentBrightness: Theme.of(context).brightness,
                            ),
                        isDark: isDark,
                        disableAnimations: disableAnimations,
                      ),
                    ],
                    if (showNotificationButton && !showBackButton) ...[
                      const SizedBox(width: 4),
                      _GlassIconCircle(
                        icon: Icons.notifications_none_rounded,
                        semanticLabel: 'Notifications',
                        showDot: hasUnreadNotifications,
                        onTap: onNotificationTap ??
                            () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'You are all caught up on portal alerts.'),
                                ),
                              );
                            },
                        isDark: isDark,
                        disableAnimations: disableAnimations,
                      ),
                    ],
                    if (showProfileAvatar) ...[
                      const SizedBox(width: 4),
                      Semantics(
                        button: true,
                        label: 'Student Profile',
                        child: InkWell(
                          onTap: () => context.go(AppRoutes.profile),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : Colors.white,
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/aarav_avatar.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const CircleAvatar(
                                  backgroundColor: AppColors.sapphireBlue,
                                  child: Icon(
                                    Icons.person,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconCircle extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool isDark;
  final bool showDot;
  final bool disableAnimations;

  const _GlassIconCircle({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    required this.isDark,
    this.iconColor,
    this.showDot = false,
    this.disableAnimations = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.surfaceElevatedDark.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.72),
              border: Border.all(
                color: isDark
                    ? AppColors.borderDark
                    : Colors.white.withValues(alpha: 0.9),
                width: 1.0,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: iconColor ??
                      (isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight),
                ),
                if (showDot)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
