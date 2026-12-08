import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../shared/widgets/glass_chip.dart';

class ProfileTabBar extends StatelessWidget {
  final int activeIndex;
  final Function(int index) onTabChanged;

  const ProfileTabBar({
    super.key,
    required this.activeIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    const tabs = [
      _TabConfig(title: 'General', icon: Icons.person_outline_rounded),
      _TabConfig(title: 'Academics', icon: Icons.school_outlined),
      _TabConfig(title: 'Scores', icon: Icons.assignment_outlined),
      _TabConfig(title: 'Visas', icon: Icons.badge_outlined),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (index) {
          final tab = tabs[index];
          final isSelected = activeIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GlassChip(
              label: tab.title,
              icon: tab.icon,
              isSelected: isSelected,
              selectedColor: AppColors.primary,
              onTap: () => onTabChanged(index),
            ),
          );
        }),
      ),
    );
  }
}

class _TabConfig {
  final String title;
  final IconData icon;

  const _TabConfig({required this.title, required this.icon});
}
