import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/status_badge.dart';

class ConsulateSlotsCard extends StatefulWidget {
  final List<ConsulateSlot> slots;

  const ConsulateSlotsCard({
    super.key,
    required this.slots,
  });

  @override
  State<ConsulateSlotsCard> createState() => _ConsulateSlotsCardState();
}

class _ConsulateSlotsCardState extends State<ConsulateSlotsCard> {
  String? _selectedCity;
  String? _reservedSummary;

  @override
  void initState() {
    super.initState();
    _ensureDefaultSelection();
  }

  @override
  void didUpdateWidget(covariant ConsulateSlotsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedCity == null) {
      _ensureDefaultSelection();
    }
  }

  void _ensureDefaultSelection() {
    for (final slot in widget.slots) {
      if (slot.status != 'closed') {
        _selectedCity = slot.city;
        break;
      }
    }
  }

  ConsulateSlot? get _selectedSlot {
    if (_selectedCity == null) return null;
    for (final s in widget.slots) {
      if (s.city == _selectedCity) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedSlot;

    return GlassCard(
      borderRadius: DesignTokens.radiusHeroCard,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.secondaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Consulate Slots',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      'VAC Biometrics & US Embassy Feed',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const StatusBadge(
                status: 'verified',
                customLabel: 'LIVE',
                size: StatusBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.borderDark
                : AppColors.borderLight.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          // Selectable Slots List
          ...widget.slots.map((slot) => _buildSlotRow(context, slot, isDark)),
          if (widget.slots.isNotEmpty) ...[
            const SizedBox(height: 12),
            GlassButton(
              label: _reservedSummary != null
                  ? 'Slot Reserved: $_reservedSummary'
                  : selected != null
                      ? 'Book ${selected.city} Slot'
                      : 'Select an Open Slot',
              variant: _reservedSummary != null
                  ? GlassButtonVariant.teal
                  : GlassButtonVariant.primary,
              icon: _reservedSummary != null
                  ? Icons.check_circle_rounded
                  : Icons.event_available_rounded,
              onPressed: selected == null
                  ? null
                  : () {
                      setState(() {
                        _reservedSummary =
                            '${selected.city} • ${selected.appointmentDate}';
                      });
                      GlassToast.show(
                        context,
                        message:
                            'Biometrics & embassy slot reserved for ${selected.city} (${selected.appointmentDate}).',
                        type: GlassToastType.success,
                      );
                    },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlotRow(
      BuildContext context, ConsulateSlot slot, bool isDark) {
    final isLimited = slot.status == 'limited';
    final isAvailable = slot.status == 'available';
    final isClosed = !isAvailable && !isLimited;
    final isSelected = _selectedCity == slot.city && !isClosed;

    final activeColor =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    final badgeStatus = isAvailable
        ? 'verified'
        : isLimited
            ? 'pending'
            : 'rejected';
    final statusLabel = isAvailable
        ? 'Available'
        : isLimited
            ? 'Limited'
            : 'Closed';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isClosed
              ? null
              : () {
                  setState(() {
                    _selectedCity = slot.city;
                    _reservedSummary = null;
                  });
                },
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: DesignTokens.fastMotion,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? activeColor.withValues(alpha: isDark ? 0.22 : 0.10)
                  : (isDark
                      ? const Color(0xFF1E293B).withValues(alpha: 0.55)
                      : Colors.white.withValues(alpha: 0.65)),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? activeColor
                    : (isDark
                        ? AppColors.borderDark
                        : Colors.white.withValues(alpha: 0.85)),
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? activeColor
                        : (isDark
                            ? AppColors.surfaceDark
                            : Colors.white.withValues(alpha: 0.9)),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isSelected
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: Colors.white)
                        : Text(
                            slot.city.isNotEmpty
                                ? slot.city.substring(0, 1)
                                : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: isDark
                                  ? AppColors.trustTealBright
                                  : AppColors.sapphireBlue,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${slot.city} (${slot.country})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.event_available_outlined,
                            size: 13,
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textSecondaryLight,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Next: ${slot.appointmentDate}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusBadge(
                      status: badgeStatus,
                      customLabel: statusLabel,
                      size: StatusBadgeSize.small,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${slot.availableSlots} open',
                      style: AppTextStyles.caption.copyWith(
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textSecondaryLight,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
