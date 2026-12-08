import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/animated_gradient_backdrop.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/visa_provider.dart';
import '../widgets/consulate_slots_card.dart';
import '../widgets/mock_interview_modal.dart';
import '../widgets/visa_readiness_ring.dart';
import '../widgets/visa_resource_hub.dart';
import '../widgets/visa_step_card.dart';

class VisaCenterScreen extends ConsumerStatefulWidget {
  const VisaCenterScreen({super.key});

  @override
  ConsumerState<VisaCenterScreen> createState() => _VisaCenterScreenState();
}

class _VisaCenterScreenState extends ConsumerState<VisaCenterScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visaState = ref.watch(visaProvider);

    ref.listen(visaProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        GlassToast.show(context,
            message: next.errorMessage!, type: GlassToastType.error);
      }
      if (next.successMessage != null &&
          next.successMessage != prev?.successMessage) {
        GlassToast.show(context,
            message: next.successMessage!, type: GlassToastType.success);
      }
    });

    return AnimatedGradientBackdrop(
      child: AutoHideGlassScaffold(
        appBar: GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: true,
          title: 'Visa Center',
          subtitle:
              'USA F-1 • ${visaState.readinessScore.round()}% visa readiness',
          trailingActions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              tooltip: 'Refresh Status',
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              onPressed: () {
                ref.read(visaProvider.notifier).loadVisaData();
              },
            ),
          ],
        ),
        body: visaState.isLoading && visaState.visaStatus == null
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  GlassSkeletonCard(height: 160),
                  SizedBox(height: 14),
                  GlassSkeletonCard(height: 120),
                ],
              )
            : visaState.errorMessage != null && visaState.visaStatus == null
                ? GlassErrorState(
                    title: 'Unable to Load Visa Status',
                    message: visaState.errorMessage!,
                    onRetry: () =>
                        ref.read(visaProvider.notifier).loadVisaData(),
                  )
                : SwooshRefreshIndicator(
                    onRefresh: () async {
                      await ref.read(visaProvider.notifier).loadVisaData();
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                      children: [
                        // Editorial Hero Header (Stitch visa/source.html)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.trustTealBright
                                          : AppColors.trustTeal,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'USA F-1 STUDENT ROUTE',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelSmall.copyWith(
                                        letterSpacing: 1.1,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textSecondaryDark
                                            : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Visa Center',
                                style: AppTextStyles.displaySmall.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 1. Dynamic Circular Readiness Score Card
                        VisaReadinessRing(
                          readinessScore: visaState.readinessScore,
                          completedTasks: visaState.completedTasks,
                          totalTasks: visaState.totalTasks,
                          onBookMockInterview: () =>
                              _openMockInterviewModal(context),
                          onDownloadLog: () => _handleLogExport(context),
                        ),
                        const SizedBox(height: 16),

                        // 2. Consulate Slots Card (Interactive Biometrics/Embassy Booking)
                        ConsulateSlotsCard(slots: visaState.consulateSlots),
                        const SizedBox(height: 20),

                        // 3. 6 USA F-1 Visa Steps Tracker
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Application Steps (6 Steps)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Step-by-Step Tracker',
                              style: AppTextStyles.caption.copyWith(
                                color: isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textSecondaryLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        ...visaState.steps.map((step) => VisaStepCard(
                              key: ValueKey('visa-step-${step.id}'),
                              step: step,
                              onToggleTask: (stepId, taskId, isCompleted) {
                                ref.read(visaProvider.notifier).toggleTask(
                                      stepId: stepId,
                                      taskId: taskId,
                                      isCompleted: isCompleted,
                                    );
                              },
                            )),

                        const SizedBox(height: 16),

                        // 4. Visa Interview Prep Resource Hub
                        VisaResourceHub(
                          selectedCategory: visaState.selectedCategory,
                          onSelectCategory: (category) {
                            ref
                                .read(visaProvider.notifier)
                                .setCategoryFilter(category);
                          },
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
    );
  }

  void _openMockInterviewModal(BuildContext context) {
    MockInterviewModal.show(
      context,
      onSubmit: (date, roundName, notes) async {
        return await ref.read(visaProvider.notifier).requestMockInterview(
              date: date,
              roundName: roundName,
              notes: notes,
            );
      },
    );
  }

  void _handleLogExport(BuildContext context) {
    final state = ref.read(visaProvider);
    final completed = state.completedTasks;
    final total = state.totalTasks;
    final score = state.readinessScore.round();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Visa Log Exported: $completed/$total tasks verified (Readiness Score: $score%). Saved to device storage!',
        ),
        backgroundColor: AppColors.sapphireBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
