import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_chip.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/applications_provider.dart';
import '../widgets/application_progress_card.dart';

/// Applications Tracker screen matching the Stitch Liquid Glass design.
class ApplicationsScreen extends ConsumerStatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  ConsumerState<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends ConsumerState<ApplicationsScreen> {
  static const List<String> _filterTabs = [
    'All',
    'Submitted',
    'Under Review',
    'Accepted',
    'Action Required',
  ];

  String _statusFilter = 'All';

  bool _matchesFilter(Application app, String filter) {
    if (filter == 'All') return true;
    final s = app.status.toLowerCase().trim();
    switch (filter) {
      case 'Accepted':
        return s == 'accepted' ||
            s == 'offered' ||
            s == 'admitted' ||
            s == 'approved' ||
            s == 'conditional_offer';
      case 'Under Review':
        return s == 'under_review' ||
            s == 'under review' ||
            s == 'in_review' ||
            s == 'reviewing';
      case 'Action Required':
        return s == 'action_required' ||
            s == 'action required' ||
            s == 'pending' ||
            s == 'docs_needed' ||
            s == 'draft';
      case 'Submitted':
        return s == 'submitted' || s == 'active';
      default:
        return s.contains(filter.toLowerCase().replaceAll(' ', '_'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredApps = state.applications
        .where((app) => _matchesFilter(app, _statusFilter))
        .toList();

    return AutoHideGlassScaffold(
      appBar: GlassAppBar(
        title: 'Applications',
        subtitle: '${state.applications.length} active • Fall 2026',
        showBrandLogo: false,
      ),
      body: state.isLoading
          ? ListView(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.pagePadding,
                16,
                DesignTokens.pagePadding,
                112,
              ),
              children: const [
                GlassSkeletonCard(height: 170),
                SizedBox(height: 16),
                GlassSkeletonCard(height: 170),
                SizedBox(height: 16),
                GlassSkeletonCard(height: 170),
              ],
            )
          : state.applications.isEmpty
              ? GlassEmptyState(
                  icon: Icons.school_outlined,
                  title: 'No Applications Yet',
                  message:
                      'Start your journey abroad by applying to your target universities.',
                  actionLabel: 'Start New Application',
                  onAction: () => context.push(AppRoutes.newApplication),
                )
              : SwooshRefreshIndicator(
                  onRefresh: () => ref
                      .read(applicationsProvider.notifier)
                      .loadApplications(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 14, bottom: 112),
                    children: [
                      // Page Header Band
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.pagePadding,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Application Tracker',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.displaySmall.copyWith(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.6,
                                      height: 1.15,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Monitor your university admissions',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            _NewApplicationButton(
                              isDark: isDark,
                              onTap: () =>
                                  context.push(AppRoutes.newApplication),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Horizontal Status Filter Tabs
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.pagePadding,
                          ),
                          itemCount: _filterTabs.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final status = _filterTabs[index];
                            return GlassChip(
                              label: status,
                              isSelected: _statusFilter == status,
                              onTap: () =>
                                  setState(() => _statusFilter = status),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Vertical Stack of Application Cards
                      if (filteredApps.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.pagePadding,
                          ),
                          child: GlassCard(
                            borderRadius: DesignTokens.radiusCard,
                            padding: const EdgeInsets.all(24),
                            enableBlur: false,
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: (isDark
                                            ? AppColors.sapphireBright
                                            : AppColors.primary)
                                        .withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.filter_list_off_rounded,
                                    size: 24,
                                    color: isDark
                                        ? AppColors.sapphireBright
                                        : AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No $_statusFilter Applications',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'There are currently no applications with the "$_statusFilter" status.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                GlassButton(
                                  label: 'Show All Applications',
                                  variant: GlassButtonVariant.secondary,
                                  expand: false,
                                  minHeight: 42,
                                  onPressed: () =>
                                      setState(() => _statusFilter = 'All'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        for (final app in filteredApps)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              DesignTokens.pagePadding,
                              0,
                              DesignTokens.pagePadding,
                              16,
                            ),
                            child: ApplicationProgressCard(
                              application: app,
                              onTap: () {
                                ref
                                    .read(applicationsProvider.notifier)
                                    .selectApplication(app.id);
                                context.push(
                                  AppRoutes.applicationDetailPath(app.id),
                                );
                              },
                            ),
                          ),
                    ],
                  ),
                ),
    );
  }
}

class _NewApplicationButton extends StatelessWidget {
  final bool isDark;
  final VoidCallback onTap;

  const _NewApplicationButton({
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? AppColors.sapphireBright : AppColors.primary;
    final radius = BorderRadius.circular(DesignTokens.radiusPill);

    return Semantics(
      button: true,
      label: 'New Application',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: bgColor.withValues(alpha: 0.24),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  'New',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
