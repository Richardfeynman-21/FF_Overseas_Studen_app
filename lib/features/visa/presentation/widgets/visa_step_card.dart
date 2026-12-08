import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';

class VisaStepCard extends StatefulWidget {
  final VisaStep step;
  final Function(int stepId, String taskId, bool isCompleted) onToggleTask;
  final bool isInitiallyExpanded;

  const VisaStepCard({
    super.key,
    required this.step,
    required this.onToggleTask,
    this.isInitiallyExpanded = false,
  });

  @override
  State<VisaStepCard> createState() => _VisaStepCardState();
}

class _VisaStepCardState extends State<VisaStepCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isInitiallyExpanded || widget.step.status == 'active';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final step = widget.step;
    final isLocked = step.status == 'locked';
    final isCompleted = step.status == 'completed';
    final isActive = step.status == 'active';

    final statusColor = isCompleted
        ? (isDark ? AppColors.trustTealBright : AppColors.trustTeal)
        : isActive
            ? AppColors.secondary
            : isLocked
                ? AppColors.statusDraft
                : (isDark ? AppColors.sapphireBright : AppColors.sapphireBlue);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        enableBlur: false,
        borderRadius: DesignTokens.radiusCard,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: isLocked
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Step 6 is locked until Steps 1 through 5 are completed.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  : () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
              borderRadius: BorderRadius.circular(14),
              child: Row(
                children: [
                  // Step Number Node
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppColors.trustTeal.withValues(alpha: 0.15)
                          : isActive
                              ? AppColors.secondary.withValues(alpha: 0.16)
                              : (isDark
                                  ? const Color(0xFF1E293B)
                                      .withValues(alpha: 0.65)
                                  : Colors.white.withValues(alpha: 0.72)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.45),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? Icon(Icons.verified_rounded,
                              color: statusColor, size: 20)
                          : isLocked
                              ? const Icon(Icons.lock_outline_rounded,
                                  color: AppColors.statusDraft, size: 18)
                              : Text(
                                  '${step.id}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: statusColor,
                                  ),
                                ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Title & Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isLocked
                                ? (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textMutedLight)
                                : (isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildStatusBadge(step.status),
                            if (step.dateCompleted != null &&
                                step.dateCompleted!.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '• ${step.dateCompleted}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption.copyWith(
                                    color: isDark
                                        ? AppColors.textMutedDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isLocked)
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textSecondaryLight,
                    ),
                ],
              ),
            ),
            if (_isExpanded && !isLocked) ...[
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: isDark
                    ? AppColors.borderDark
                    : AppColors.borderLight.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 12),
              Text(
                step.description,
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Sub-Tasks Checklist',
                style: AppTextStyles.labelSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              ...step.checklist.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: item.isCompleted
                        ? AppColors.trustTeal
                            .withValues(alpha: isDark ? 0.16 : 0.10)
                        : (isDark
                            ? const Color(0xFF1E293B).withValues(alpha: 0.6)
                            : Colors.white.withValues(alpha: 0.68)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: item.isCompleted
                          ? AppColors.trustTeal.withValues(alpha: 0.35)
                          : (isDark
                              ? AppColors.borderDark
                              : Colors.white.withValues(alpha: 0.85)),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: Checkbox(
                          value: item.isCompleted,
                          activeColor: AppColors.trustTeal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          onChanged: (val) {
                            widget.onToggleTask(
                              step.id,
                              item.id,
                              val ?? false,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.label,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                            decoration: item.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: item.isCompleted
                                ? (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textMutedLight)
                                : (isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (step.documentGuides.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Related Guides & Reference Docs',
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 6),
                ...step.documentGuides.map((doc) => Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.sapphireBright.withValues(alpha: 0.16)
                            : AppColors.primarySubtle.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 16,
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.sapphireBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              doc,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.sapphireBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.download_rounded,
                            size: 16,
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.sapphireBlue,
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    switch (status) {
      case 'completed':
        return const StatusBadge(
          status: 'verified',
          customLabel: 'Verified',
          size: StatusBadgeSize.small,
        );
      case 'active':
        return const StatusBadge(
          status: 'pending',
          customLabel: 'Action',
          size: StatusBadgeSize.small,
        );
      case 'locked':
        return const StatusBadge(
          status: 'draft',
          customLabel: 'Locked',
          size: StatusBadgeSize.small,
        );
      case 'pending':
      default:
        return const StatusBadge(
          status: 'submitted',
          customLabel: 'Pending',
          size: StatusBadgeSize.small,
        );
    }
  }
}
