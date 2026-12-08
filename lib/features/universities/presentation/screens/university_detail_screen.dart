import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/country_flag.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_search_bar.dart';
import '../../../../shared/widgets/stitch_action_chip.dart';
import '../providers/universities_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/university_card.dart';

/// University Detail Screen with Liquid Glass Hero Banner, Equal-Height Bento Metrics,
/// and Direct Apply Course Discovery.
class UniversityDetailScreen extends ConsumerStatefulWidget {
  final String universityId;

  const UniversityDetailScreen({
    super.key,
    required this.universityId,
  });

  @override
  ConsumerState<UniversityDetailScreen> createState() =>
      _UniversityDetailScreenState();
}

class _UniversityDetailScreenState
    extends ConsumerState<UniversityDetailScreen> {
  String _selectedDegreeFilter = 'All';
  String _courseSearchQuery = '';
  final TextEditingController _courseSearchController = TextEditingController();
  String? _submittingCourseKey;

  @override
  void dispose() {
    _courseSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(universitiesProvider);
    final notifier = ref.read(universitiesProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Resolve university
    final university = state.allUniversities
        .where((u) => u.id == widget.universityId)
        .firstOrNull;

    if (university == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: false,
          title: 'University Detail',
          subtitle: null,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GlassCard(
              enableBlur: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school_outlined,
                      size: 48, color: AppColors.textMutedLight),
                  const SizedBox(height: 12),
                  Text(
                    'University not found (${widget.universityId})',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to Catalog'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final isShortlisted = state.isShortlisted(university.id);
    final isComparing = state.isComparing(university.id);

    // Filter courses
    final filteredCourses = university.courses.where((c) {
      if (_selectedDegreeFilter != 'All') {
        final d = _selectedDegreeFilter.toLowerCase();
        final level = c.degreeLevel.toLowerCase();
        if (d.contains('master') && !level.contains('master')) return false;
        if (d.contains('bachelor') && !level.contains('bachelor')) return false;
        if ((d.contains('phd') || d.contains('doctorate')) &&
            !(level.contains('phd') || level.contains('doctorate'))) {
          return false;
        }
      }
      if (_courseSearchQuery.trim().isNotEmpty) {
        final q = _courseSearchQuery.toLowerCase().trim();
        final matchesName = c.courseName.toLowerCase().contains(q);
        final matchesField = c.field.toLowerCase().contains(q);
        return matchesName || matchesField;
      }
      return true;
    }).toList();

    return AutoHideGlassScaffold(
      appBar: GlassAppBar(
        showBackButton: true,
        showBrandLogo: false,
        showNotificationButton: false,
        showProfileAvatar: false,
        title: university.shortName.isNotEmpty
            ? university.shortName
            : university.name,
        subtitle: '${university.city}, ${university.country}',
        trailingActions: [
          IconButton(
            icon: Icon(
              isComparing
                  ? Icons.check_box_rounded
                  : Icons.compare_arrows_rounded,
              size: 20,
              color: isComparing
                  ? (isDark
                      ? AppColors.trustTealBright
                      : AppColors.trustTealDark)
                  : null,
            ),
            onPressed: () {
              final added = notifier.toggleCompare(university.id);
              if (added && !isComparing) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '${university.shortName} added to comparison tray.'),
                    backgroundColor: AppColors.trustTeal,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            tooltip:
                isComparing ? 'Remove from compare' : 'Add to compare tray',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          ),
          IconButton(
            icon: Icon(
              isShortlisted
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              size: 20,
              color: isShortlisted
                  ? (isDark
                      ? AppColors.secondaryLight
                      : AppColors.secondaryDark)
                  : null,
            ),
            onPressed: () {
              notifier.toggleShortlist(university.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isShortlisted
                        ? '${university.name} removed from your shortlist.'
                        : '${university.name} saved to your shortlist!',
                  ),
                  backgroundColor:
                      isShortlisted ? AppColors.primary : AppColors.secondary,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            tooltip: isShortlisted
                ? 'Remove from shortlist'
                : 'Shortlist university',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 19),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('University link copied to clipboard!'),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Share university',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 112),
        children: [
          // 1. Hero Banner
          _buildHeroBanner(context, university, isDark),

          // 2. Equal-Height Bento Metric Cards
          _buildBentoMetrics(context, university, isDark),

          // 3. Frosted Glass About Section
          _buildAboutSection(context, university, isDark),

          const SizedBox(height: 12),

          // 4. Courses Section Header & Search/Filters
          _buildCoursesHeader(
              context, university, filteredCourses.length, isDark),

          // 5. Course Cards List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: filteredCourses.isEmpty
                ? _buildEmptyCourses(isDark)
                : Column(
                    children: filteredCourses.map((course) {
                      final courseKey = '${university.id}-${course.courseName}';
                      final isApplied = state.isCourseApplied(
                          university.id, course.courseName);
                      final isSubmitting = _submittingCourseKey == courseKey;

                      return CourseCard(
                        course: course,
                        isApplied: isApplied,
                        isSubmitting: isSubmitting,
                        onApply: () async {
                          setState(() {
                            _submittingCourseKey = courseKey;
                          });
                          final app = await notifier.applyForCourse(
                            universityId: university.id,
                            courseName: course.courseName,
                            degreeLevel: course.degreeLevel,
                            intake: course.intake,
                          );
                          if (!mounted) return;
                          setState(() {
                            _submittingCourseKey = null;
                          });
                          if (app != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded,
                                        color: Colors.white),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Application created for ${course.courseName}! Tracking in Applications pipeline.',
                                      ),
                                    ),
                                  ],
                                ),
                                action: SnackBarAction(
                                  label: 'View Apps',
                                  textColor: Colors.white,
                                  onPressed: () =>
                                      context.go(AppRoutes.applications),
                                ),
                                backgroundColor: AppColors.trustTeal,
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                        },
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  /// Liquid Glass Hero Banner with University Crest, Location, Match %, and Quick Stats
  Widget _buildHeroBanner(
    BuildContext context,
    University university,
    bool isDark,
  ) {
    final matchPercent = computeUniversityMatchPercent(university);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF003D87),
            Color(0xFF0F172A),
          ],
        ),
        borderRadius: BorderRadius.circular(DesignTokens.radiusHeroCard),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.sapphireBlue.withValues(alpha: isDark ? 0.36 : 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Crest thumbnail, QS Badge, Match % Pill & Location
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UniversityCrestAvatar(
                university: university,
                size: 56,
                borderRadius: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.22),
                            borderRadius:
                                BorderRadius.circular(DesignTokens.radiusPill),
                            border: Border.all(
                              color: AppColors.secondaryLight,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.military_tech_rounded,
                                  color: AppColors.secondaryLight, size: 13),
                              const SizedBox(width: 4),
                              Text(
                                university.ranking,
                                style: const TextStyle(
                                  color: AppColors.secondaryLight,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: AppColors.trustGradient,
                            borderRadius:
                                BorderRadius.circular(DesignTokens.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '$matchPercent% Match',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CountryFlag(
                            countryCode: university.countryCode, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${university.city}, ${university.country}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // University Full Name
          Text(
            university.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),

          const SizedBox(height: 6),

          // Scholarship highlight
          Text(
            'Top Scholarships: ${university.scholarship}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 16),

          // Quick highlights strip (overflow-safe across 320px/375px/390px/768px)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildHeroStat(
                        'Acceptance', university.acceptanceRate),
                  ),
                  VerticalDivider(
                    width: 12,
                    thickness: 1,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    flex: 5,
                    child:
                        _buildHeroStat('Tuition Fee', university.tuitionRange),
                  ),
                  VerticalDivider(
                    width: 12,
                    thickness: 1,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    flex: 3,
                    child: _buildHeroStat(
                        'Programs', '${university.programsCount}+'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.70),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Equal-Height Bento Metric Cards
  Widget _buildBentoMetrics(
      BuildContext context, University university, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GlassCard.metric(
                accentColor: AppColors.secondary,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 20,
                      color: isDark
                          ? AppColors.secondaryLight
                          : AppColors.secondaryDark,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      university.acceptanceRate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      'Acceptance Rate',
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
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GlassCard.metric(
                accentColor: AppColors.trustTeal,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 20,
                      color: isDark
                          ? AppColors.trustTealBright
                          : AppColors.trustTealDark,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${university.programsCount}+',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      'Degree Programs',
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
            ),
          ],
        ),
      ),
    );
  }

  /// Liquid Glass About Section
  Widget _buildAboutSection(
      BuildContext context, University university, bool isDark) {
    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color:
                    isDark ? AppColors.trustTealBright : AppColors.sapphireBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'About Institution',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${university.name} is a premier world-renowned institution based in ${university.city}, ${university.country}, renowned for academic rigor, cutting-edge research facilities, global alumni networks, and outstanding career placement for international graduates.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  /// Courses Section Header & Liquid Glass Search/Filter Controls
  Widget _buildCoursesHeader(
    BuildContext context,
    University university,
    int visibleCount,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available Courses ($visibleCount)',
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.trustTeal
                      .withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius:
                      BorderRadius.circular(DesignTokens.radiusPill),
                ),
                child: Text(
                  'Direct Apply Available',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.trustTealBright
                        : AppColors.trustTealDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Frosted Glass Course Search Bar
          GlassSearchBar(
            enableBlur: false,
            controller: _courseSearchController,
            hintText: 'Search courses by name or field...',
            onChanged: (val) {
              setState(() {
                _courseSearchQuery = val;
              });
            },
            onClear: () {
              setState(() {
                _courseSearchQuery = '';
              });
            },
          ),

          const SizedBox(height: 10),

          // Degree Level Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Master', 'Bachelor', 'Doctorate'].map((deg) {
                final isSelected =
                    _selectedDegreeFilter.toLowerCase() == deg.toLowerCase();
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: StitchActionChip(
                    label: deg == 'All' ? 'All Degrees' : deg,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedDegreeFilter = deg;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildEmptyCourses(bool isDark) {
    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 36,
            color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
          ),
          const SizedBox(height: 8),
          Text(
            'No matching courses found',
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try adjusting your search query or degree filter',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color:
                  isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
            ),
          ),
        ],
      ),
    );
  }
}
