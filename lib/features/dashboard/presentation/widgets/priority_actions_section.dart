import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/priority_action.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';

class PriorityActionsSection extends StatelessWidget {
  final List<PriorityActionItem> actions;
  final Function(String id, bool completed) onToggleAction;
  final Function(PriorityActionItem item) onActionNavigate;
  final Function({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  }) onAddAction;

  const PriorityActionsSection({
    super.key,
    required this.actions,
    required this.onToggleAction,
    required this.onActionNavigate,
    required this.onAddAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pendingCount = actions.where((a) => !a.isCompleted).length;
    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final sapphireAccent =
        isDark ? const Color(0xFF7DD3FC) : AppColors.sapphireBlue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Priority Actions',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                      color: primaryText,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusPill),
                    ),
                    child: Text(
                      '$pendingCount pending',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 10.5,
                        letterSpacing: 0,
                        color: isDark
                            ? AppColors.secondaryLight
                            : const Color(0xFF92400E),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () => _showAddActionDialog(context),
              icon: const Icon(Icons.add_circle_outline, size: 15),
              label: const Text('Add Item'),
              style: TextButton.styleFrom(
                foregroundColor: sapphireAccent,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: const Size(44, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: AppTextStyles.labelMedium.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (actions.isEmpty)
          GlassCard(
            borderRadius: DesignTokens.radiusCard,
            enableBlur: false,
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(
                'No pending actions! You are all caught up.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.textMutedDark
                      : AppColors.textMutedLight,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final action = actions[index];
              return _buildActionCard(context, action, isDark);
            },
          ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    PriorityActionItem action,
    bool isDark,
  ) {
    final isDone = action.isCompleted;
    final sapphireAccent =
        isDark ? const Color(0xFF7DD3FC) : AppColors.sapphireBlue;

    return GlassCard(
      borderRadius: 22,
      enableBlur: false,
      padding: const EdgeInsets.all(14),
      onTap: () => onActionNavigate(action),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isDone ? 0.45 : 1.0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onToggleAction(action.id, !isDone),
              child: Padding(
                padding: const EdgeInsets.only(top: 2, right: 12),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.trustTeal : Colors.transparent,
                    border: Border.all(
                      color: isDone
                          ? AppColors.trustTeal
                          : (isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          action.title,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            decoration: isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        status: action.badge,
                        size: StatusBadgeSize.small,
                        showDot: false,
                        customLabel: action.badge,
                        customBgColor:
                            _badgeBgColor(action.badgeColorToken, isDark),
                        customTextColor:
                            _badgeTextColor(action.badgeColorToken, isDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    action.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 12,
                      decoration: isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  if (action.actionRoute != null && !isDone) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _routeLabel(action.actionRoute!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 11,
                              letterSpacing: 0,
                              color: sapphireAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: sapphireAccent,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _badgeBgColor(String token, bool isDark) {
    switch (token) {
      case 'red':
        return AppColors.statusError.withValues(alpha: isDark ? 0.25 : 0.12);
      case 'teal':
        return AppColors.trustTeal.withValues(alpha: isDark ? 0.25 : 0.12);
      case 'blue':
        return AppColors.sapphireBlue.withValues(alpha: isDark ? 0.28 : 0.12);
      case 'amber':
      default:
        return AppColors.secondary.withValues(alpha: isDark ? 0.25 : 0.14);
    }
  }

  Color _badgeTextColor(String token, bool isDark) {
    switch (token) {
      case 'red':
        return isDark ? const Color(0xFFF87171) : AppColors.statusErrorDark;
      case 'teal':
        return isDark ? AppColors.trustTealBright : AppColors.trustTealDark;
      case 'blue':
        return isDark ? const Color(0xFF7DD3FC) : AppColors.sapphireBlue;
      case 'amber':
      default:
        return isDark ? AppColors.secondaryLight : const Color(0xFF92400E);
    }
  }

  String _routeLabel(String route) {
    if (route.contains('vault')) return 'Go to Document Vault';
    if (route.contains('visa')) return 'Open Visa Center';
    if (route.contains('consultation')) return 'View Consultation';
    return 'Take Action';
  }

  void _showAddActionDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedBadge = 'REQUIRED';
    String selectedRoute = '/vault';

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add Priority Action'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      hintText: 'e.g. Upload Bank Solvency Letter',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Details about this mandatory requirement',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBadge,
                    decoration:
                        const InputDecoration(labelText: 'Priority Badge'),
                    items: const [
                      DropdownMenuItem(
                          value: 'REQUIRED', child: Text('REQUIRED')),
                      DropdownMenuItem(
                          value: 'ACTION NEEDED', child: Text('ACTION NEEDED')),
                      DropdownMenuItem(
                          value: 'UPCOMING', child: Text('UPCOMING')),
                      DropdownMenuItem(
                          value: 'OPTIONAL', child: Text('OPTIONAL')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedBadge = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRoute,
                    decoration:
                        const InputDecoration(labelText: 'Target Feature'),
                    items: const [
                      DropdownMenuItem(
                          value: '/vault', child: Text('Document Vault')),
                      DropdownMenuItem(
                          value: '/visa', child: Text('Visa Center')),
                      DropdownMenuItem(
                          value: '/consultation', child: Text('Consultation')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedRoute = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () {
                  if (titleController.text.trim().isNotEmpty) {
                    onAddAction(
                      title: titleController.text.trim(),
                      description: descController.text.trim().isNotEmpty
                          ? descController.text.trim()
                          : 'Custom student priority task',
                      badge: selectedBadge,
                      badgeColorToken: selectedBadge == 'REQUIRED'
                          ? 'amber'
                          : (selectedBadge == 'UPCOMING' ? 'teal' : 'blue'),
                      actionRoute: selectedRoute,
                    );
                    Navigator.of(dialogCtx).pop();
                  }
                },
                child: const Text('Add Task'),
              ),
            ],
          );
        },
      ),
    );
  }
}
