import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/country_flag.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_search_bar.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/stitch_action_chip.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/universities_provider.dart';
import '../providers/universities_state.dart';
import '../widgets/comparison_modal.dart';
import '../widgets/comparison_tray.dart';
import '../widgets/university_card.dart';

/// Complete Universities Catalog and Shortlisting Screen
class UniversitiesScreen extends ConsumerStatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  ConsumerState<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends ConsumerState<UniversitiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Computes match counts per country given current tab and non-country filters.
  int _countForCountry(UniversitiesState state, String countryValue) {
    Iterable<University> base = state.allUniversities;

    if (state.currentTab == UniversitiesTab.shortlisted) {
      base = base.where((u) => state.shortlistedIds.contains(u.id));
    }

    if (state.searchQuery.trim().isNotEmpty) {
      final q = state.searchQuery.toLowerCase().trim();
      base = base.where((u) {
        return u.name.toLowerCase().contains(q) ||
            u.shortName.toLowerCase().contains(q) ||
            u.city.toLowerCase().contains(q) ||
            u.country.toLowerCase().contains(q) ||
            u.courses.any((c) =>
                c.courseName.toLowerCase().contains(q) ||
                c.field.toLowerCase().contains(q));
      });
    }

    if (state.selectedDegree != 'All') {
      final d = state.selectedDegree.toLowerCase().trim();
      base = base.where((u) => u.courses.any((c) {
            final level = c.degreeLevel.toLowerCase();
            if (d.contains('master') && level.contains('master')) return true;
            if (d.contains('bachelor') && level.contains('bachelor')) {
              return true;
            }
            if ((d.contains('phd') || d.contains('doctorate')) &&
                (level.contains('phd') || level.contains('doctorate'))) {
              return true;
            }
            return level == d;
          }));
    }

    if (state.selectedIntake != 'All') {
      final intakeLower = state.selectedIntake.toLowerCase().trim();
      base = base.where((u) =>
          u.courses.any((c) => c.intake.toLowerCase().contains(intakeLower)));
    }

    if (state.maxTuition != null && state.maxTuition! > 0) {
      base = base.where((u) => u.minTuition <= state.maxTuition!);
    }

    if (countryValue == 'All') {
      return base.length;
    }

    final countryQuery = countryValue.toLowerCase().trim();
    return base.where((u) {
      final uniCountry = u.country.toLowerCase();
      final uniCode = u.countryCode.toLowerCase();
      if (countryQuery == 'usa' || countryQuery == 'us') {
        return uniCountry.contains('united states') ||
            uniCountry == 'usa' ||
            uniCode == 'us';
      }
      if (countryQuery == 'uk' || countryQuery == 'gb') {
        return uniCountry.contains('united kingdom') ||
            uniCountry == 'uk' ||
            uniCode == 'gb';
      }
      return uniCountry == countryQuery || uniCode == countryQuery;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(universitiesProvider);
    final notifier = ref.read(universitiesProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen to messages
    ref.listen<UniversitiesState>(universitiesProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        GlassToast.show(context,
            message: next.errorMessage!, type: GlassToastType.error);
        notifier.clearMessages();
      }
      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        GlassToast.show(context,
            message: next.successMessage!, type: GlassToastType.success);
        notifier.clearMessages();
      }
    });

    final universitiesList = state.filteredUniversities;
    final totalCourses = state.allUniversities
        .fold<int>(0, (sum, u) => sum + u.programsCount);

    return AutoHideGlassScaffold(
      appBar: GlassAppBar(
        title: 'Explore',
        subtitle: totalCourses > 0
            ? '${state.allUniversities.length} universities • $totalCourses+ programs'
            : '${state.allUniversities.length} institutions',
        trailingActions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 19),
            onPressed: () => notifier.loadUniversities(),
            tooltip: 'Refresh catalog',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // 1. Editorial Curated Matches Header & Match Count Pill
              _buildEditorialHeader(
                  context, state, universitiesList.length, isDark),

              // 2. Frosted Capsule Toggle: Explore Universities vs Shortlisted (N)
              _buildTabSelector(context, state, notifier, isDark),

              // 3. Frosted Glass Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                child: GlassSearchBar(
                  controller: _searchController,
                  hintText: 'Search university, city, or course...',
                  onChanged: (val) => notifier.setSearchQuery(val),
                  onClear: () => notifier.setSearchQuery(''),
                  hasActiveFilters: state.hasActiveFilters || _showFilters,
                  onFilterTap: () {
                    setState(() {
                      _showFilters = !_showFilters;
                    });
                  },
                ),
              ),

              // 4. Horizontal Country Filter Chips with live match counts
              _buildCountryChips(context, state, notifier),

              // 5. Expandable Advanced Multi-Parameter Filter Panel
              if (_showFilters)
                _buildAdvancedFilterPanel(context, state, notifier, isDark),

              // 6. Active Filters Indicator & Reset
              if (state.hasActiveFilters)
                _buildActiveFilterSummary(
                    context, state, notifier, universitiesList.length, isDark),

              const SizedBox(height: 4),

              // 7. University Cards List
              Expanded(
                child: state.isLoading
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
                        children: const [
                          GlassSkeletonCard(height: 168),
                          SizedBox(height: 14),
                          GlassSkeletonCard(height: 168),
                        ],
                      )
                    : universitiesList.isEmpty
                        ? _buildEmptyState(context, state, notifier, isDark)
                        : ListView.builder(
                            padding: EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top: 6,
                              bottom: state.compareUniversityIds.isNotEmpty
                                  ? 220
                                  : 112,
                            ),
                            itemCount: universitiesList.length,
                            itemBuilder: (context, index) {
                              final uni = universitiesList[index];
                              return UniversityCard(
                                university: uni,
                                isShortlisted: state.isShortlisted(uni.id),
                                isComparing: state.isComparing(uni.id),
                                onTap: () {
                                  context.push('/universities/${uni.id}');
                                },
                                onToggleShortlist: () {
                                  notifier.toggleShortlist(uni.id);
                                },
                                onToggleCompare: () {
                                  notifier.toggleCompare(uni.id);
                                },
                              );
                            },
                          ),
              ),
            ],
          ),

          // 8. Floating Dark/Glass Comparison Dock above FloatingGlassNavBar
          if (state.compareUniversityIds.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 94,
              child: ComparisonTray(
                universities: state.comparisonUniversities,
                onComparePressed: () {
                  ComparisonModal.show(
                    context,
                    universities: state.comparisonUniversities,
                    onSelectUniversity: (id) {
                      context.push('/universities/$id');
                    },
                    onRemoveUniversity: (id) {
                      notifier.removeFromCompare(id);
                    },
                  );
                },
                onRemoveUniversity: (id) => notifier.removeFromCompare(id),
                onClearAll: () => notifier.clearCompare(),
              ),
            ),
        ],
      ),
    );
  }

  /// Stitch editorial header: "CURATED MATCHES" + "Universities" + active count pill
  Widget _buildEditorialHeader(
    BuildContext context,
    UniversitiesState state,
    int visibleCount,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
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
                            : AppColors.sapphireBright,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'CURATED MATCHES',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 11,
                          letterSpacing: 0.9,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Universities',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headlineLarge.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.15,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.trustTeal.withValues(alpha: 0.20)
                  : AppColors.trustTealSubtle.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
              border: Border.all(
                color: AppColors.trustTeal
                    .withValues(alpha: isDark ? 0.40 : 0.25),
              ),
            ),
            child: Text(
              '$visibleCount ${visibleCount == 1 ? 'match' : 'matches'}',
              style: AppTextStyles.labelSmall.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.trustTealBright
                    : AppColors.trustTealDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Frosted Capsule Segmented Toggle: Explore Universities vs Shortlisted (N)
  Widget _buildTabSelector(
    BuildContext context,
    UniversitiesState state,
    UniversitiesNotifier notifier,
    bool isDark,
  ) {
    return GlassCard(
      enableBlur: true,
      blurSigma: DesignTokens.blurLight,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(4),
      borderRadius: DesignTokens.radiusPill,
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              title: 'Explore Universities',
              icon: Icons.explore_outlined,
              isSelected: state.currentTab == UniversitiesTab.explore,
              onTap: () => notifier.setTab(UniversitiesTab.explore),
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              title: 'Shortlisted (${state.shortlistedCount})',
              icon: Icons.bookmark_rounded,
              isSelected: state.currentTab == UniversitiesTab.shortlisted,
              onTap: () => notifier.setTab(UniversitiesTab.shortlisted),
              isDark: isDark,
              isShortlistTab: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    bool isShortlistTab = false,
  }) {
    final pillRadius = BorderRadius.circular(DesignTokens.radiusPill);

    final Color activeBg;
    final Color activeBorder;
    final Color activeContentColor;

    if (isShortlistTab) {
      activeBg = isDark
          ? AppColors.secondary.withValues(alpha: 0.22)
          : Colors.white;
      activeBorder = AppColors.secondary.withValues(alpha: isDark ? 0.55 : 0.7);
      activeContentColor =
          isDark ? AppColors.secondaryLight : AppColors.secondaryDark;
    } else {
      activeBg = isDark ? const Color(0xFF334155) : Colors.white;
      activeBorder = isDark
          ? Colors.white.withValues(alpha: 0.16)
          : Colors.white.withValues(alpha: 0.95);
      activeContentColor = isDark ? Colors.white : AppColors.sapphireBlue;
    }

    final inactiveColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Semantics(
      button: true,
      selected: isSelected,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: pillRadius,
          child: AnimatedContainer(
            duration: DesignTokens.fastMotion,
            curve: DesignTokens.springCurve,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? activeBg : Colors.transparent,
              borderRadius: pillRadius,
              border: isSelected
                  ? Border.all(color: activeBorder, width: 1.0)
                  : null,
              boxShadow: isSelected && !isDark
                  ? [
                      BoxShadow(
                        color: AppColors.sapphireBlue.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? activeContentColor : inactiveColor,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? activeContentColor : inactiveColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Horizontal Country Filter Chips with CountryFlag & live match counts
  Widget _buildCountryChips(
    BuildContext context,
    UniversitiesState state,
    UniversitiesNotifier notifier,
  ) {
    const countries = [
      {'label': 'All Countries', 'value': 'All', 'code': null},
      {'label': 'UK', 'value': 'UK', 'code': 'GB'},
      {'label': 'Canada', 'value': 'Canada', 'code': 'CA'},
      {'label': 'Germany', 'value': 'Germany', 'code': 'DE'},
      {'label': 'Australia', 'value': 'Australia', 'code': 'AU'},
      {'label': 'USA', 'value': 'USA', 'code': 'US'},
    ];

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final c = countries[index];
          final val = c['value'] ?? 'All';
          final isSelected =
              state.selectedCountry.toLowerCase() == val.toLowerCase();
          final code = c['code'];
          final matchCount = _countForCountry(state, val);

          return Padding(
            padding: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
            child: StitchActionChip(
              label: c['label'] ?? '',
              icon: code != null
                  ? CountryFlag(countryCode: code, size: 14)
                  : null,
              badgeCount: matchCount,
              isSelected: isSelected,
              onTap: () => notifier.setCountry(val),
            ),
          );
        },
      ),
    );
  }

  /// Advanced Multi-Parameter Filter Bar (Degree Level, Intake Season, Budget)
  Widget _buildAdvancedFilterPanel(
    BuildContext context,
    UniversitiesState state,
    UniversitiesNotifier notifier,
    bool isDark,
  ) {
    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Degree Level
          Row(
            children: [
              SizedBox(
                width: 68,
                child: Text(
                  'Degree:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        ['All', 'Master', 'Bachelor', 'Doctorate'].map((deg) {
                      final isSelected = state.selectedDegree.toLowerCase() ==
                          deg.toLowerCase();
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StitchActionChip(
                          label: deg == 'All' ? 'All Degrees' : deg,
                          isSelected: isSelected,
                          onTap: () => notifier.setDegreeLevel(deg),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 2: Intake Season
          Row(
            children: [
              SizedBox(
                width: 68,
                child: Text(
                  'Intake:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Fall', 'Spring'].map((intake) {
                      final isSelected = state.selectedIntake.toLowerCase() ==
                          intake.toLowerCase();
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StitchActionChip(
                          label: intake == 'All' ? 'All Intakes' : intake,
                          isSelected: isSelected,
                          onTap: () => notifier.setIntake(intake),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 3: Budget / Annual Tuition Max Range Chips
          Row(
            children: [
              SizedBox(
                width: 68,
                child: Text(
                  'Budget:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StitchActionChip(
                          label: 'Any Budget',
                          isSelected: state.maxTuition == null,
                          onTap: () => notifier.setMaxTuition(null),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StitchActionChip(
                          label: '< \$30k/yr',
                          isSelected: state.maxTuition == 30000,
                          onTap: () => notifier.setMaxTuition(30000),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StitchActionChip(
                          label: '< \$50k/yr',
                          isSelected: state.maxTuition == 50000,
                          onTap: () => notifier.setMaxTuition(50000),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StitchActionChip(
                          label: '< \$65k/yr',
                          isSelected: state.maxTuition == 65000,
                          onTap: () => notifier.setMaxTuition(65000),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Active filter indicators and Reset Filters button
  Widget _buildActiveFilterSummary(
    BuildContext context,
    UniversitiesState state,
    UniversitiesNotifier notifier,
    int filteredCount,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Showing $filteredCount of ${state.allUniversities.length} matches',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              _searchController.clear();
              notifier.clearFilters();
            },
            borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.restart_alt_rounded,
                    size: 14,
                    color: isDark
                        ? AppColors.secondaryLight
                        : AppColors.secondaryDark,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Reset Filters',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isDark
                          ? AppColors.secondaryLight
                          : AppColors.secondaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Empty State for filtered or empty shortlist
  Widget _buildEmptyState(
    BuildContext context,
    UniversitiesState state,
    UniversitiesNotifier notifier,
    bool isDark,
  ) {
    final isShortlistTab = state.currentTab == UniversitiesTab.shortlisted;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 112),
      child: GlassEmptyState(
        icon: isShortlistTab
            ? Icons.bookmark_border_rounded
            : Icons.search_off_rounded,
        title: isShortlistTab
            ? 'No Shortlisted Universities'
            : 'No Universities Found',
        message: isShortlistTab
            ? 'Tap the bookmark icon on any university card to save it to your personal shortlist.'
            : 'Try adjusting your search or filter criteria.',
        actionLabel: isShortlistTab
            ? 'Explore All Universities'
            : 'Reset All Filters',
        onAction: () {
          if (isShortlistTab) {
            notifier.setTab(UniversitiesTab.explore);
          } else {
            _searchController.clear();
            notifier.clearFilters();
          }
        },
      ),
    );
  }
}
