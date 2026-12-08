import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/priority_action.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/application_progression_card.dart';
import '../widgets/assigned_counselor_card.dart';
import '../widgets/dashboard_metrics_grid.dart';
import '../widgets/live_updates_strip.dart';
import '../widgets/priority_actions_section.dart';
import '../widgets/welcome_hero_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _navigateToRoute(BuildContext context, String route) {
    if (route == '/vault' || route == AppRoutes.vault) {
      context.push('/profile/vault');
    } else if (route == '/visa' || route == AppRoutes.visa) {
      context.push('/profile/visa');
    } else if (route == '/consultation' || route == AppRoutes.consultation) {
      context.push('/profile/consultation');
    } else if (route == '/refer' || route == AppRoutes.refer) {
      context.push('/profile/refer');
    } else {
      context.go(route);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final notifier = ref.read(dashboardProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AutoHideGlassScaffold(
      appBar: const GlassAppBar(
        title: 'FF Overseas',
        subtitle: 'Student Portal',
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading && state.data == null) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
              children: const [
                GlassSkeletonCard(height: 180),
                SizedBox(height: 16),
                GlassSkeletonCard(height: 120),
                SizedBox(height: 16),
                GlassSkeletonCard(height: 120),
              ],
            );
          }

          if (state.errorMessage != null && state.data == null) {
            return GlassErrorState(
              title: 'Failed to load Dashboard',
              message: state.errorMessage!,
              onRetry: () => notifier.loadDashboard(),
            );
          }

          final data = state.data;
          if (data == null) return const SizedBox.shrink();

          final firstName = data.studentName.trim().split(' ').first;
          final avgProgress = data.applications.isNotEmpty
              ? (data.applications
                      .map((a) => a.progressPercentage)
                      .reduce((a, b) => a + b) /
                  data.applications.length)
              : 0.0;
          final reviewCount = data.applications
              .where((a) =>
                  a.status == 'under_review' || a.status == 'in_review')
              .length;
          final submittedCount =
              data.applications.where((a) => a.status == 'submitted').length;

          return SwooshRefreshIndicator(
            onRefresh: () => notifier.loadDashboard(silent: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.pagePadding,
                14,
                DesignTokens.pagePadding,
                116,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.callbackSuccessMessage != null) ...[
                    GlassCard(
                      enableBlur: false,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      borderColor: AppColors.trustTeal,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: AppColors.trustTeal,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.callbackSuccessMessage!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textPrimaryLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () => notifier.clearCallbackMessage(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Editorial Greeting & Streak Row (Stitch source.html lines 213-226)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.trustTealBright
                                        : AppColors.trustTealDark,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'FALL 2026 INTAKE',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      fontSize: 11,
                                      letterSpacing: 0.85,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Hi, $firstName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.displayMedium.copyWith(
                                fontSize: 30,
                                height: 1.13,
                                letterSpacing: -0.75,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceElevatedDark
                                  .withValues(alpha: 0.65)
                              : Colors.white.withValues(alpha: 0.70),
                          borderRadius:
                              BorderRadius.circular(DesignTokens.radiusPill),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : Colors.white.withValues(alpha: 0.85),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: isDark
                                  ? AppColors.secondaryLight
                                  : AppColors.secondaryDark,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '12d streak',
                              style: AppTextStyles.labelMedium.copyWith(
                                fontSize: 12,
                                letterSpacing: 0,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 1. Telemetry Flight Path & 3D Flyer Hero Card
                  WelcomeHeroCard(
                    studentName: data.studentName,
                    isVerifiedProfile: data.isVerifiedProfile,
                    applicationsCount: data.activeApplicationsCount,
                    averageProgress: avgProgress,
                    onResumePressed: () =>
                        _navigateToRoute(context, AppRoutes.applications),
                  ),
                  const SizedBox(height: DesignTokens.sectionGap),

                  // 2. Live Updates Story Rings
                  const LiveUpdatesStrip(),
                  const SizedBox(height: DesignTokens.sectionGap),

                  // 3. Bento Overview Grid
                  Text(
                    'Application Pipeline Metrics',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DashboardMetricsGrid(
                    activeApplicationsCount: data.activeApplicationsCount,
                    offersCount: data.offersCount,
                    verifiedDocsCount: data.verifiedDocsCount,
                    totalDocsCount: data.totalDocsCount,
                    visaReadinessPercent: data.visaReadinessPercent,
                    reviewCount: reviewCount,
                    submittedCount: submittedCount,
                    onApplicationsTap: () =>
                        _navigateToRoute(context, AppRoutes.applications),
                    onOffersTap: () =>
                        _navigateToRoute(context, AppRoutes.applications),
                    onDocsTap: () => _navigateToRoute(context, '/vault'),
                    onVisaTap: () => _navigateToRoute(context, '/visa'),
                  ),
                  const SizedBox(height: DesignTokens.sectionGap),

                  // 4. Active Stack & 7-Stage Connected Progression Stepper
                  ApplicationProgressionCard(
                    applications: data.applications,
                    selectedApplicationId: state.selectedApplicationId,
                    onSelectApplication: (id) => notifier.selectApplication(id),
                    onViewDetails: () =>
                        _navigateToRoute(context, AppRoutes.applications),
                  ),
                  const SizedBox(height: DesignTokens.sectionGap),

                  // 5. Priority Action Cards
                  PriorityActionsSection(
                    actions: data.priorityActions,
                    onToggleAction: (id, completed) =>
                        notifier.togglePriorityAction(id, completed),
                    onActionNavigate: (PriorityActionItem action) {
                      if (action.actionRoute != null) {
                        _navigateToRoute(context, action.actionRoute!);
                      }
                    },
                    onAddAction: ({
                      required String title,
                      required String description,
                      required String badge,
                      String? badgeColorToken,
                      String? actionRoute,
                    }) =>
                        notifier.addPriorityAction(
                      title: title,
                      description: description,
                      badge: badge,
                      badgeColorToken: badgeColorToken,
                      actionRoute: actionRoute,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.sectionGap),

                  // 6. Assigned Counselor Glass Card
                  Text(
                    'Your Advisor',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AssignedCounselorCard(
                    counselorName: data.counselorName,
                    counselorTitle: data.counselorTitle,
                    counselorRating: data.counselorRating,
                    counselorExperience: data.counselorExperience,
                    isSubmittingCallback: state.isCallbackSubmitting,
                    onChatPressed: () =>
                        _navigateToRoute(context, AppRoutes.chat),
                    onCallbackPressed: () =>
                        context.push(AppRoutes.consultation),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
