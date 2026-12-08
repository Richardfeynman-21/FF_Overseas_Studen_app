import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store_provider.dart';
import '../../data/repositories/universities_repository.dart';
import '../../domain/repositories/i_universities_repository.dart';
import 'universities_state.dart';

/// Provider for [IUniversitiesRepository] backed by [mockDataStoreProvider]
final universitiesRepositoryProvider = Provider<IUniversitiesRepository>((ref) {
  final store = ref.watch(mockDataStoreProvider);
  return UniversitiesRepository(store);
});

/// StateNotifier for Universities catalog, search, multi-filters, shortlisting, and compare tray
class UniversitiesNotifier extends StateNotifier<UniversitiesState> {
  final IUniversitiesRepository _repository;
  final Ref _ref;

  UniversitiesNotifier(this._repository, this._ref)
      : super(const UniversitiesState()) {
    loadUniversities();
  }

  /// Initial and refresh loading of universities and shortlisted IDs
  Future<void> loadUniversities({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, clearErrorMessage: true);
    }
    try {
      final universities = await _repository.getUniversities();
      final shortlistedList = await _repository.getShortlistedIds();

      // Retrieve existing applications from store to track already-applied courses
      final store = _ref.read(mockDataStoreProvider);
      final apps = await store.getApplications();
      final appliedKeys = <String>{};
      for (final app in apps) {
        appliedKeys.add('${app.universityId}-${app.programName}');
      }

      state = state.copyWith(
        isLoading: false,
        allUniversities: universities,
        shortlistedIds: shortlistedList.toSet(),
        appliedCourseKeys: appliedKeys,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load universities: $e',
      );
    }
  }

  /// Change between "Explore" and "Shortlisted" views
  void setTab(UniversitiesTab tab) {
    if (state.currentTab == tab) return;
    state = state.copyWith(currentTab: tab);
  }

  /// Update real-time search query
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Filter by country
  void setCountry(String country) {
    state = state.copyWith(selectedCountry: country);
  }

  /// Filter by degree level
  void setDegreeLevel(String degree) {
    state = state.copyWith(selectedDegree: degree);
  }

  /// Filter by intake season
  void setIntake(String intake) {
    state = state.copyWith(selectedIntake: intake);
  }

  /// Filter by maximum tuition fee
  void setMaxTuition(double? maxTuition) {
    if (maxTuition == null) {
      state = state.copyWith(clearMaxTuition: true);
    } else {
      state = state.copyWith(maxTuition: maxTuition);
    }
  }

  /// Reset all filters to default
  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      selectedCountry: 'All',
      selectedDegree: 'All',
      selectedIntake: 'All',
      clearMaxTuition: true,
    );
  }

  /// Toggle shortlist state with optimistic update and persistence
  Future<void> toggleShortlist(String universityId) async {
    final currentShortlisted = Set<String>.from(state.shortlistedIds);
    final wasShortlisted = currentShortlisted.contains(universityId);

    if (wasShortlisted) {
      currentShortlisted.remove(universityId);
    } else {
      currentShortlisted.add(universityId);
    }

    // Optimistic UI update
    state = state.copyWith(shortlistedIds: currentShortlisted);

    try {
      await _repository.toggleShortlist(universityId);
    } catch (e) {
      // Revert if persistence fails
      final reverted = Set<String>.from(state.shortlistedIds);
      if (wasShortlisted) {
        reverted.add(universityId);
      } else {
        reverted.remove(universityId);
      }
      state = state.copyWith(
        shortlistedIds: reverted,
        errorMessage: 'Failed to update shortlist: $e',
      );
    }
  }

  /// Toggle university in compare tray (max 3 universities)
  bool toggleCompare(String universityId) {
    final currentCompare = List<String>.from(state.compareUniversityIds);
    if (currentCompare.contains(universityId)) {
      currentCompare.remove(universityId);
      state = state.copyWith(compareUniversityIds: currentCompare);
      return true;
    }

    if (currentCompare.length >= 3) {
      state = state.copyWith(
        errorMessage: 'You can compare up to 3 universities at a time.',
      );
      return false;
    }

    currentCompare.add(universityId);
    state = state.copyWith(compareUniversityIds: currentCompare);
    return true;
  }

  /// Remove university from comparison tray
  void removeFromCompare(String universityId) {
    final currentCompare = List<String>.from(state.compareUniversityIds);
    if (currentCompare.remove(universityId)) {
      state = state.copyWith(compareUniversityIds: currentCompare);
    }
  }

  /// Clear all universities from comparison tray
  void clearCompare() {
    state = state.copyWith(compareUniversityIds: const []);
  }

  /// Creates a new application in student pipeline for course
  Future<Application?> applyForCourse({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  }) async {
    try {
      final app = await _repository.createApplication(
        universityId: universityId,
        courseName: courseName,
        degreeLevel: degreeLevel,
        intake: intake,
      );

      final key = '$universityId-$courseName';
      final updatedApplied = Set<String>.from(state.appliedCourseKeys)
        ..add(key);

      state = state.copyWith(
        appliedCourseKeys: updatedApplied,
        lastCreatedApplication: app,
        successMessage: 'Application successfully created for $courseName!',
      );

      return app;
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to submit application: $e',
      );
      return null;
    }
  }

  /// Dismiss error or success messages
  void clearMessages() {
    state = state.copyWith(
      clearErrorMessage: true,
      clearSuccessMessage: true,
    );
  }
}

/// Central StateNotifierProvider for the Universities catalog & shortlist
final universitiesProvider =
    StateNotifierProvider<UniversitiesNotifier, UniversitiesState>((ref) {
  final repository = ref.watch(universitiesRepositoryProvider);
  return UniversitiesNotifier(repository, ref);
});
