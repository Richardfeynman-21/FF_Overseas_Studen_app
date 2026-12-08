import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';

class DualModeSwitcher extends StatelessWidget {
  final String activeThread; // 'ai' or 'counselor'
  final ValueChanged<String> onSwitchThread;
  final int aiUnreadCount;
  final int counselorUnreadCount;

  const DualModeSwitcher({
    super.key,
    required this.activeThread,
    required this.onSwitchThread,
    this.aiUnreadCount = 0,
    this.counselorUnreadCount = 0,
  });

  static const Color _onlineEmerald = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAI = activeThread == 'ai';
    final activeColor =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: GlassCard(
        enableBlur: false,
        padding: const EdgeInsets.all(4),
        borderRadius: DesignTokens.radiusPill,
        child: Row(
          children: [
                // AI Assistant Tab
                Expanded(
                  child: InkWell(
                    onTap: () => onSwitchThread('ai'),
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                    child: AnimatedContainer(
                      duration: DesignTokens.fastMotion,
                      curve: DesignTokens.springCurve,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 9),
                      decoration: BoxDecoration(
                        color: isAI ? activeColor : Colors.transparent,
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                        boxShadow: isAI
                            ? [
                                BoxShadow(
                                  color: activeColor.withValues(alpha: 0.25),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: isAI
                                ? Colors.white
                                : (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textSecondaryLight),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'AI Assistant',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMedium.copyWith(
                                fontWeight:
                                    isAI ? FontWeight.w700 : FontWeight.w600,
                                color: isAI
                                    ? Colors.white
                                    : (isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight),
                              ),
                            ),
                          ),
                          if (aiUnreadCount > 0 && !isAI) ...[
                            const SizedBox(width: 6),
                            _UnreadDotBadge(count: aiUnreadCount),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Counselor Tab
                Expanded(
                  child: InkWell(
                    onTap: () => onSwitchThread('counselor'),
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                    child: AnimatedContainer(
                      duration: DesignTokens.fastMotion,
                      curve: DesignTokens.springCurve,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 9),
                      decoration: BoxDecoration(
                        color: !isAI ? activeColor : Colors.transparent,
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                        boxShadow: !isAI
                            ? [
                                BoxShadow(
                                  color: activeColor.withValues(alpha: 0.25),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _PriyaMiniAvatar(size: 20, isDark: isDark),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Ms. Priya Sharma',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMedium.copyWith(
                                fontWeight:
                                    !isAI ? FontWeight.w700 : FontWeight.w600,
                                color: !isAI
                                    ? Colors.white
                                    : (isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight),
                              ),
                            ),
                          ),
                          if (counselorUnreadCount > 0 && isAI) ...[
                            const SizedBox(width: 6),
                            _UnreadDotBadge(count: counselorUnreadCount),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
  }
}

class _PriyaMiniAvatar extends StatelessWidget {
  final double size;
  final bool isDark;

  const _PriyaMiniAvatar({required this.size, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? AppColors.borderDark : Colors.white,
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/priya_avatar.jpg',
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.primarySubtle,
                alignment: Alignment.center,
                child: Text(
                  'PS',
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    color: AppColors.sapphireBlue,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: size * 0.32,
            height: size * 0.32,
            decoration: BoxDecoration(
              color: DualModeSwitcher._onlineEmerald,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                width: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UnreadDotBadge extends StatelessWidget {
  final int count;

  const _UnreadDotBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: const BoxDecoration(
        color: AppColors.secondary,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.black,
        ),
      ),
    );
  }
}
