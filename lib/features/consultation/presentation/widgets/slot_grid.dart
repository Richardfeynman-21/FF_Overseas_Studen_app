import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';

class SlotGrid extends StatelessWidget {
  final List<ConsultationSlot> slots;
  final String? selectedSlotTime;
  final ValueChanged<String> onSelectSlot;

  const SlotGrid({
    super.key,
    required this.slots,
    required this.selectedSlotTime,
    required this.onSelectSlot,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final morningSlots = slots.where((s) => s.slotTime.contains('AM')).toList();
    final afternoonSlots =
        slots.where((s) => s.slotTime.contains('PM')).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Available Time Slots',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'IST (GMT+5:30)',
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textMutedDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (morningSlots.isNotEmpty) ...[
          _buildSectionHeader('Morning Slots', Icons.wb_sunny_outlined, isDark),
          const SizedBox(height: 8),
          _buildResponsiveGrid(context, morningSlots, isDark),
          const SizedBox(height: 16),
        ],
        if (afternoonSlots.isNotEmpty) ...[
          _buildSectionHeader(
              'Afternoon & Evening Slots', Icons.wb_twilight_rounded, isDark),
          const SizedBox(height: 8),
          _buildResponsiveGrid(context, afternoonSlots, isDark),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.secondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResponsiveGrid(
    BuildContext context,
    List<ConsultationSlot> groupSlots,
    bool isDark,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final cols = constraints.maxWidth >= 560
            ? 4
            : constraints.maxWidth >= 320
                ? 3
                : 2;
        final tileWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: groupSlots
              .map((slot) => SizedBox(
                    width: tileWidth,
                    child: _buildSlotChip(context, slot, isDark),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildSlotChip(
      BuildContext context, ConsultationSlot slot, bool isDark) {
    final isSelected = selectedSlotTime == slot.slotTime;
    final isBooked = slot.status == 'fully_booked';
    final isLastSlot = slot.status == 'last_slot';
    final activeBg =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isBooked ? null : () => onSelectSlot(slot.slotTime),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: DesignTokens.fastMotion,
          curve: DesignTokens.springCurve,
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? activeBg
                : isBooked
                    ? (isDark
                        ? AppColors.surfaceSecondaryDark.withValues(alpha: 0.35)
                        : AppColors.surfaceSecondaryLight
                            .withValues(alpha: 0.6))
                    : (isDark
                        ? const Color(0xFF1E293B).withValues(alpha: 0.62)
                        : Colors.white.withValues(alpha: 0.70)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? activeBg
                  : isLastSlot
                      ? AppColors.secondary.withValues(alpha: 0.65)
                      : (isDark
                          ? AppColors.borderDark
                          : Colors.white.withValues(alpha: 0.88)),
              width: isSelected || isLastSlot ? 1.4 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeBg.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      slot.slotTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : isBooked
                                ? (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textMutedLight)
                                : (isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                        decoration:
                            isBooked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
              ),
              if (isLastSlot && !isSelected) ...[
                const SizedBox(height: 3),
                Text(
                  '1 left',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.secondaryLight
                        : AppColors.secondaryDark,
                  ),
                ),
              ] else if (isBooked) ...[
                const SizedBox(height: 3),
                const Text(
                  'Booked',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.statusDraft,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
