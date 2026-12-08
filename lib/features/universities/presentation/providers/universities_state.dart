import '../../../../core/models/models.dart';

/// Tab modes for Universities Catalog
enum UniversitiesTab { explore, shortlisted }

/// Immutable state for Universities screen and course discovery
class UniversitiesState {
  final bool isLoading;
  final String? errorMessage;
  final List<University> allUniversities;
  final Set<String> shortlistedIds;
  final Set<String> appliedCourseKeys;
  final UniversitiesTab currentTab;
  final String searchQuery;
  final String selectedCountry;
  final String selectedDegree;
  final String selectedIntake;
  final double? maxTuition;
  final List<String> compareUniversityIds;
  final Application? lastCreatedApplication;
  final String? successMessage;

  const UniversitiesState({
    this.isLoading = false,
    this.errorMessage,
    this.allUniversities = const [],
    this.shortlistedIds = const {},
    this.appliedCourseKeys = const {},
    this.currentTab = UniversitiesTab.explore,
    this.searchQuery = '',
    this.selectedCountry = 'All',
    this.selectedDegree = 'All',
    this.selectedIntake = 'All',
    this.maxTuition,
    this.compareUniversityIds = const [],
    this.lastCreatedApplication,
    this.successMessage,
  });

  /// Count of shortlisted universities
  int get shortlistedCount => shortlistedIds.length;

  /// Whether a specific university is shortlisted
  bool isShortlisted(String id) => shortlistedIds.contains(id);

  /// Whether a specific university is added to comparison tray
  bool isComparing(String id) => compareUniversityIds.contains(id);

  /// Whether a specific course has an active application
  bool isCourseApplied(String uniId, String courseName) =>
      appliedCourseKeys.contains('$uniId-$courseName');

  /// Indicates if any non-default filters are active
  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCountry != 'All' ||
      selectedDegree != 'All' ||
      selectedIntake != 'All' ||
      (maxTuition != null && maxTuition! > 0);

  /// Filtered universities according to tab, search query, and active filter parameters
  List<University> get filteredUniversities {
    var list = allUniversities;

    // 1. Tab filtering (Explore vs Shortlisted)
    if (currentTab == UniversitiesTab.shortlisted) {
      list = list.where((u) => shortlistedIds.contains(u.id)).toList();
    }

    // 2. Country filtering
    if (selectedCountry != 'All' && selectedCountry.trim().isNotEmpty) {
      final countryQuery = selectedCountry.toLowerCase().trim();
      list = list.where((u) {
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
      }).toList();
    }

    // 3. Text search across university names, locations, and programs
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      list = list.where((u) {
        final matchesName = u.name.toLowerCase().contains(q);
        final matchesShortName = u.shortName.toLowerCase().contains(q);
        final matchesCity = u.city.toLowerCase().contains(q);
        final matchesCountry = u.country.toLowerCase().contains(q);
        final matchesCourse = u.courses.any((c) =>
            c.courseName.toLowerCase().contains(q) ||
            c.field.toLowerCase().contains(q));
        return matchesName ||
            matchesShortName ||
            matchesCity ||
            matchesCountry ||
            matchesCourse;
      }).toList();
    }

    // 4. Degree Level filtering
    if (selectedDegree != 'All' && selectedDegree.trim().isNotEmpty) {
      final d = selectedDegree.toLowerCase().trim();
      list = list
          .where((u) => u.courses.any((c) {
                final level = c.degreeLevel.toLowerCase();
                if (d.contains('master') && level.contains('master'))
                  return true;
                if (d.contains('bachelor') && level.contains('bachelor'))
                  return true;
                if ((d.contains('phd') || d.contains('doctorate')) &&
                    (level.contains('phd') || level.contains('doctorate')))
                  return true;
                return level == d;
              }))
          .toList();
    }

    // 5. Intake season filtering
    if (selectedIntake != 'All' && selectedIntake.trim().isNotEmpty) {
      final intakeLower = selectedIntake.toLowerCase().trim();
      list = list
          .where((u) => u.courses
              .any((c) => c.intake.toLowerCase().contains(intakeLower)))
          .toList();
    }

    // 6. Max tuition filtering
    if (maxTuition != null && maxTuition! > 0) {
      list = list.where((u) => u.minTuition <= maxTuition!).toList();
    }

    return list;
  }

  /// Universities currently selected for side-by-side comparison
  List<University> get comparisonUniversities {
    final Map<String, University> map = {
      for (final u in allUniversities) u.id: u,
    };
    return compareUniversityIds
        .map((id) => map[id])
        .whereType<University>()
        .toList();
  }

  UniversitiesState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<University>? allUniversities,
    Set<String>? shortlistedIds,
    Set<String>? appliedCourseKeys,
    UniversitiesTab? currentTab,
    String? searchQuery,
    String? selectedCountry,
    String? selectedDegree,
    String? selectedIntake,
    double? maxTuition,
    bool clearMaxTuition = false,
    List<String>? compareUniversityIds,
    Application? lastCreatedApplication,
    String? successMessage,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
  }) {
    return UniversitiesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      allUniversities: allUniversities ?? this.allUniversities,
      shortlistedIds: shortlistedIds ?? this.shortlistedIds,
      appliedCourseKeys: appliedCourseKeys ?? this.appliedCourseKeys,
      currentTab: currentTab ?? this.currentTab,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedDegree: selectedDegree ?? this.selectedDegree,
      selectedIntake: selectedIntake ?? this.selectedIntake,
      maxTuition: clearMaxTuition ? null : (maxTuition ?? this.maxTuition),
      compareUniversityIds: compareUniversityIds ?? this.compareUniversityIds,
      lastCreatedApplication:
          lastCreatedApplication ?? this.lastCreatedApplication,
      successMessage:
          clearSuccessMessage ? null : (successMessage ?? this.successMessage),
    );
  }
}
