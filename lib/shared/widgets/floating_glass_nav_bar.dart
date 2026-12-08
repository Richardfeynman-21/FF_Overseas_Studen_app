import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';

/// Descriptor for a destination in [FloatingGlassNavBar].
class FloatingGlassNavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int? badgeCount;
  final bool showAlertDot;
  final int? branchIndex;

  const FloatingGlassNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount,
    this.showAlertDot = false,
    this.branchIndex,
  });
}

/// Floating Liquid Glass Split Dock + detached Advisor Chat Orb navigation bar,
/// matching the Stitch Phygital Liquid Glass navigation specification.
class FloatingGlassNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<FloatingGlassNavItem> items;
  final FloatingGlassNavItem chatItem;

  const FloatingGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.items = defaultItems,
    this.chatItem = defaultChatItem,
  });

  /// Default 4-tab frosted dock items mapped to StatefulShellRoute branches
  /// `0` (Dashboard/Home), `1` (Universities/Explore), `2` (Applications/Apps),
  /// and `4` (Profile). Branch `3` is represented by the detached Chat Orb.
  static const List<FloatingGlassNavItem> defaultItems = [
    FloatingGlassNavItem(
      label: 'Home',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      branchIndex: 0,
    ),
    FloatingGlassNavItem(
      label: 'Explore',
      icon: Icons.school_outlined,
      selectedIcon: Icons.school_rounded,
      branchIndex: 1,
    ),
    FloatingGlassNavItem(
      label: 'Apps',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description_rounded,
      branchIndex: 2,
    ),
    FloatingGlassNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      branchIndex: 4,
    ),
  ];

  /// Default detached Advisor Chat Orb item mapped to branch `3`.
  static const FloatingGlassNavItem defaultChatItem = FloatingGlassNavItem(
    label: 'Chat',
    icon: Icons.chat_bubble_outline_rounded,
    selectedIcon: Icons.chat_bubble_rounded,
    showAlertDot: true,
    branchIndex: 3,
  );

  @override
  State<FloatingGlassNavBar> createState() => _FloatingGlassNavBarState();
}

class _FloatingGlassNavBarState extends State<FloatingGlassNavBar> {
  static const double _dockHeight = 60.0;
  static const double _dockPadding = 6.0;
  static const double _tabGap = 4.0;
  static const double _orbSize = 60.0;
  static const double _dockOrbGap = 10.0;

  int _lastActiveDockSlot = 0;

  ({
    List<FloatingGlassNavItem> dockItems,
    List<int> dockBranches,
    FloatingGlassNavItem chatItem,
    int chatBranch,
  }) _resolveDestinations() {
    // Support legacy 5-item callers transparently while defaulting to the
    // 4-tab dock + detached Chat orb layout.
    if (widget.items.length == 5) {
      final dockItems = <FloatingGlassNavItem>[
        widget.items[0],
        widget.items[1],
        widget.items[2],
        widget.items[4],
      ];
      final dockBranches = <int>[
        widget.items[0].branchIndex ?? 0,
        widget.items[1].branchIndex ?? 1,
        widget.items[2].branchIndex ?? 2,
        widget.items[4].branchIndex ?? 4,
      ];
      final chat = widget.items[3];
      return (
        dockItems: dockItems,
        dockBranches: dockBranches,
        chatItem: chat,
        chatBranch: chat.branchIndex ?? 3,
      );
    }

    final dockBranches = <int>[
      for (int i = 0; i < widget.items.length; i++)
        widget.items[i].branchIndex ?? (i >= 3 ? i + 1 : i),
    ];
    return (
      dockItems: widget.items,
      dockBranches: dockBranches,
      chatItem: widget.chatItem,
      chatBranch: widget.chatItem.branchIndex ?? 3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalMargin = screenWidth < 360 ? 12.0 : 20.0;
    final animDuration =
        disableAnimations ? Duration.zero : DesignTokens.standardMotion;

    final resolved = _resolveDestinations();
    final dockItems = resolved.dockItems;
    final dockBranches = resolved.dockBranches;
    final chatItem = resolved.chatItem;
    final chatBranch = resolved.chatBranch;

    final activeDockSlotIndex = dockBranches.indexOf(widget.currentIndex);
    final int? activeDockSlot =
        activeDockSlotIndex >= 0 ? activeDockSlotIndex : null;
    final bool isChatActive = widget.currentIndex == chatBranch;

    if (activeDockSlot != null) {
      _lastActiveDockSlot = activeDockSlot;
    }
    final clampedLastSlot = dockItems.isEmpty
        ? 0
        : _lastActiveDockSlot.clamp(0, dockItems.length - 1);

    final pillRadius = BorderRadius.circular(DesignTokens.radiusPill);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalMargin,
          4,
          horizontalMargin,
          16,
        ),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: pillRadius,
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                color: const Color(0xFF020617)
                                    .withValues(alpha: 0.85),
                                blurRadius: 44,
                                offset: const Offset(0, 20),
                                spreadRadius: -10,
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: AppColors.sapphireBlue
                                    .withValues(alpha: 0.16),
                                blurRadius: 40,
                                offset: const Offset(0, 18),
                                spreadRadius: -10,
                              ),
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius: pillRadius,
                      child: BackdropFilter(
                        filter: DesignTokens.blurFilter(DesignTokens.blurStrong),
                        child: Container(
                          height: _dockHeight,
                          padding: const EdgeInsets.all(_dockPadding),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isDark
                                  ? [
                                      const Color(0xFF1E293B)
                                          .withValues(alpha: 0.74),
                                      const Color(0xFF0F172A)
                                          .withValues(alpha: 0.66),
                                    ]
                                  : [
                                      Colors.white.withValues(alpha: 0.82),
                                      Colors.white.withValues(alpha: 0.68),
                                    ],
                            ),
                            borderRadius: pillRadius,
                            border: Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : Colors.white.withValues(alpha: 0.92),
                              width: 1.0,
                            ),
                          ),
                          child: dockItems.isEmpty
                              ? const SizedBox.shrink()
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final totalGap =
                                        _tabGap * (dockItems.length - 1);
                                    final tabWidth = ((constraints.maxWidth -
                                                totalGap) /
                                            dockItems.length)
                                        .clamp(0.0, double.infinity);
                                    final pillLeft =
                                        clampedLastSlot * (tabWidth + _tabGap);

                                    return Stack(
                                      children: [
                                        AnimatedPositioned(
                                          duration: animDuration,
                                          curve: DesignTokens.springCurve,
                                          left: pillLeft,
                                          top: 0,
                                          bottom: 0,
                                          width: tabWidth,
                                          child: IgnorePointer(
                                            child: AnimatedOpacity(
                                              duration: animDuration,
                                              opacity: activeDockSlot != null
                                                  ? 1.0
                                                  : 0.0,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? const Color(0xFF334155)
                                                          .withValues(
                                                              alpha: 0.85)
                                                      : Colors.white.withValues(
                                                          alpha: 0.92),
                                                  borderRadius: pillRadius,
                                                  border: Border.all(
                                                    color: isDark
                                                        ? Colors.white
                                                            .withValues(
                                                                alpha: 0.16)
                                                        : Colors.white
                                                            .withValues(
                                                                alpha: 0.95),
                                                    width: 0.8,
                                                  ),
                                                  boxShadow: isDark
                                                      ? [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withValues(
                                                                    alpha:
                                                                        0.25),
                                                            blurRadius: 8,
                                                            offset:
                                                                const Offset(
                                                                    0, 2),
                                                          ),
                                                        ]
                                                      : [
                                                          BoxShadow(
                                                            color: AppColors
                                                                .sapphireBlue
                                                                .withValues(
                                                                    alpha:
                                                                        0.12),
                                                            blurRadius: 12,
                                                            offset:
                                                                const Offset(
                                                                    0, 4),
                                                            spreadRadius: -2,
                                                          ),
                                                        ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            for (int i = 0;
                                                i < dockItems.length;
                                                i++) ...[
                                              if (i > 0)
                                                const SizedBox(width: _tabGap),
                                              Expanded(
                                                child: _DockTabButton(
                                                  item: dockItems[i],
                                                  isSelected:
                                                      activeDockSlot == i,
                                                  isDark: isDark,
                                                  animDuration: animDuration,
                                                  onTap: () => widget
                                                      .onDestinationSelected(
                                                    dockBranches[i],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: _dockOrbGap),
                _AdvisorChatOrb(
                  item: chatItem,
                  size: _orbSize,
                  isActive: isChatActive,
                  isDark: isDark,
                  animDuration: animDuration,
                  onTap: () => widget.onDestinationSelected(chatBranch),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DockTabButton extends StatelessWidget {
  final FloatingGlassNavItem item;
  final bool isSelected;
  final bool isDark;
  final Duration animDuration;
  final VoidCallback onTap;

  const _DockTabButton({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.animDuration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor =
        isDark ? const Color(0xFF7DD3FC) : AppColors.sapphireBlue;
    final inactiveColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final color = isSelected ? activeColor : inactiveColor;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: AnimatedScale(
                duration: animDuration,
                curve: Curves.easeOutBack,
                scale: isSelected ? 1.05 : 0.96,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedSwitcher(
                          duration: animDuration,
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: Icon(
                            isSelected ? item.selectedIcon : item.icon,
                            key: ValueKey('${item.label}_$isSelected'),
                            size: 20,
                            color: color,
                          ),
                        ),
                        if (item.badgeCount != null && item.badgeCount! > 0)
                          Positioned(
                            top: -4,
                            right: -8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.sapphireBlue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${item.badgeCount}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 10,
                        letterSpacing: 0.1,
                        height: 1.15,
                        color: color,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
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

class _AdvisorChatOrb extends StatelessWidget {
  final FloatingGlassNavItem item;
  final double size;
  final bool isActive;
  final bool isDark;
  final Duration animDuration;
  final VoidCallback onTap;

  const _AdvisorChatOrb({
    required this.item,
    required this.size,
    required this.isActive,
    required this.isDark,
    required this.animDuration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isActive,
      label: 'Advisor ${item.label}',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -4,
              right: -4,
              top: -4,
              bottom: -4,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: animDuration,
                  opacity: isActive ? 1.0 : 0.0,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.trustTealBright.withValues(alpha: 0.85),
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              AppColors.trustTealBright.withValues(alpha: 0.35),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.sapphireBlue,
                    AppColors.sapphireBright,
                    AppColors.trustTealDark,
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isActive ? 0.55 : 0.40),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sapphireBlue.withValues(alpha: 0.45),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.selectedIcon,
                          size: 22,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.25,
                            height: 1.1,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (item.showAlertDot)
              Positioned(
                top: 1,
                right: 1,
                child: IgnorePointer(
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.swooshRedDeep,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        width: 2.0,
                      ),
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
