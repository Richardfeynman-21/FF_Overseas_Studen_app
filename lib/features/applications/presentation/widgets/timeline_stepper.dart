import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Connected 7-stage vertical timeline stepper with expandable sub-task checklists.
class TimelineStepper extends StatefulWidget {
  final List<ApplicationStage> stages;
  final Future<void> Function(int stageId, String taskId, bool completed)
      onToggleTask;

  const TimelineStepper({
    super.key,
    required this.stages,
    required this.onToggleTask,
  });

  @override
  State<TimelineStepper> createState() => _TimelineStepperState();
}

class _TimelineStepperState extends State<TimelineStepper> {
  // Store expanded state per stage ID. Default to expanding current stage.
  final Set<int> _expandedStageIds = {};

  @override
  void initState() {
    super.initState();
    _expandActiveStage();
  }

  @override
  void didUpdateWidget(covariant TimelineStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_expandedStageIds.isEmpty) {
      _expandActiveStage();
    }
  }

  void _expandActiveStage() {
    for (final stage in widget.stages) {
      if (stage.status == 'current' || stage.status == 'in_progress') {
        _expandedStageIds.add(stage.id);
        return;
      }
    }
    if (widget.stages.isNotEmpty && _expandedStageIds.isEmpty) {
      _expandedStageIds.add(widget.stages.first.id);
    }
  }

  void _toggleExpanded(int stageId) {
    setState(() {
      if (_expandedStageIds.contains(stageId)) {
        _expandedStageIds.remove(stageId);
      } else {
        _expandedStageIds.add(stageId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final stages = widget.stages;
    if (stages.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stages.length,
      itemBuilder: (context, index) {
        final stage = stages[index];
        final isFirst = index == 0;
        final isLast = index == stages.length - 1;
        final isExpanded = _expandedStageIds.contains(stage.id);

        return _buildStageStep(
          context: context,
          stage: stage,
          index: index,
          isFirst: isFirst,
          isLast: isLast,
          isExpanded: isExpanded,
        );
      },
    );
  }

  Widget _buildStageStep({
    required BuildContext context,
    required ApplicationStage stage,
    required int index,
    required bool isFirst,
    required bool isLast,
    required bool isExpanded,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompleted = stage.status == 'completed';
    final isCurrent =
        stage.status == 'current' || stage.status == 'in_progress';
    final isPending = !isCompleted && !isCurrent;

    final completedTasks = stage.tasks.where((t) => t.isCompleted).length;
    final totalTasks = stage.tasks.length;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left timeline column: Node indicator + connecting line
          SizedBox(
            width: 38,
            child: Column(
              children: [
                // Connecting line from previous
                Container(
                  width: 2.0,
                  height: 16,
                  color: isFirst
                      ? Colors.transparent
                      : (isCompleted || isCurrent
                          ? AppColors.trustTeal
                          : (isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight)),
                ),
                // Timeline node circle
                _buildNodeCircle(
                  stage,
                  isCompleted,
                  isCurrent,
                  isPending,
                  isDark,
                ),
                // Connecting line to next
                Expanded(
                  child: Container(
                    width: 2.0,
                    color: isLast
                        ? Colors.transparent
                        : (isCompleted
                            ? AppColors.trustTeal
                            : (isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right content card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            const Color(0xFF1E293B).withValues(alpha: 0.70),
                            const Color(0xFF0F172A).withValues(alpha: 0.62),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.84),
                            Colors.white.withValues(alpha: 0.64),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.secondary.withValues(alpha: 0.8)
                        : (isCompleted
                            ? AppColors.trustTeal.withValues(alpha: 0.35)
                            : (isDark
                                ? AppColors.borderDark
                                : Colors.white.withValues(alpha: 0.90))),
                    width: isCurrent ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isCurrent
                          ? AppColors.secondary.withValues(alpha: 0.10)
                          : AppColors.sapphireBlue.withValues(alpha: 0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stage Header (tap to expand/collapse)
                    InkWell(
                      onTap: () => _toggleExpanded(stage.id),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 2,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'STAGE ${stage.id}',
                                        style: AppTextStyles.caption.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: isCurrent
                                              ? AppColors.secondaryDark
                                              : (isCompleted
                                                  ? AppColors.trustTeal
                                                  : AppColors.textMutedLight),
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      if (stage.completionDate.isNotEmpty)
                                        Text(
                                          '•  ${stage.completionDate}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption.copyWith(
                                            color: isDark
                                                ? AppColors.textMutedDark
                                                : AppColors.textMutedLight,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    stage.name,
                                    style: AppTextStyles.titleSmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.textPrimaryDark
                                          : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  if (totalTasks > 0) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '$completedTasks of $totalTasks sub-tasks completed',
                                      style: AppTextStyles.caption.copyWith(
                                        color: isDark
                                            ? AppColors.textSecondaryDark
                                            : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                StatusBadge(
                                  status: _getStageStatusLabel(stage.status),
                                  size: StatusBadgeSize.small,
                                ),
                                const SizedBox(height: 6),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: AppColors.textMutedLight,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Expandable Details & Checklist
                    if (isExpanded) ...[
                      const Divider(height: 1, thickness: 0.8),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (stage.description.isNotEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.surfaceSecondaryDark
                                      : AppColors.surfaceSecondaryLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  stage.description,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (stage.tasks.isNotEmpty) ...[
                              Text(
                                'CHECKLIST SUB-TASKS',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMutedLight,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...stage.tasks.map((task) => _buildTaskItem(
                                    stageId: stage.id,
                                    task: task,
                                    isDark: isDark,
                                  )),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeCircle(
    ApplicationStage stage,
    bool isCompleted,
    bool isCurrent,
    bool isPending,
    bool isDark,
  ) {
    if (isCompleted) {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.trustTeal,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 18,
        ),
      );
    }

    if (isCurrent) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.4),
            width: 3.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '${stage.id}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    // Pending / Locked
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 2.0,
        ),
      ),
      child: Center(
        child: Text(
          '${stage.id}',
          style: AppTextStyles.caption.copyWith(
            color:
                isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskItem({
    required int stageId,
    required StageTask task,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        widget.onToggleTask(stageId, task.id, !task.isCompleted);
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: task.isCompleted,
                onChanged: (val) {
                  if (val != null) {
                    widget.onToggleTask(stageId, task.id, val);
                  }
                },
                activeColor: AppColors.trustTeal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                task.label,
                style: AppTextStyles.bodyMedium.copyWith(
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  color: task.isCompleted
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
      ),
    );
  }

  String _getStageStatusLabel(String raw) {
    switch (raw.toLowerCase()) {
      case 'completed':
        return 'Approved';
      case 'current':
      case 'in_progress':
        return 'In Progress';
      case 'locked':
        return 'Locked';
      case 'pending':
      default:
        return 'Pending';
    }
  }
}
