import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ff_overseas_student/core/models/models.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store_provider.dart';
import 'package:ff_overseas_student/features/universities/data/repositories/universities_repository.dart';
import 'package:ff_overseas_student/features/universities/presentation/providers/universities_provider.dart';
import 'package:ff_overseas_student/features/universities/presentation/providers/universities_state.dart';

void main() {
  group('Universities Feature Unit Tests', () {
    late MockDataStore dataStore;
    late UniversitiesRepository repository;
    late ProviderContainer container;

    setUp(() async {
      dataStore = MockDataStore(
        prefs: null,
        config: const MockLatencyConfig.zero(),
      );
      repository = UniversitiesRepository(dataStore);

      container = ProviderContainer(
        overrides: [
          mockDataStoreProvider.overrideWithValue(dataStore),
          universitiesRepositoryProvider.overrideWithValue(repository),
        ],
      );

      // Pre-warm and await initial loading
      await container.read(universitiesProvider.notifier).loadUniversities();
    });

    tearDown(() {
      container.dispose();
    });

    test('Loads all 17 seeded universities with initial shortlist', () {
      final state = container.read(universitiesProvider);
      expect(state.allUniversities.length, 17);
      expect(state.filteredUniversities.length, 17);
      expect(state.shortlistedCount, greaterThan(0));
      expect(state.currentTab, UniversitiesTab.explore);
      expect(state.compareUniversityIds, isEmpty);
    });

    test('Switches between Explore and Shortlisted tabs', () {
      final notifier = container.read(universitiesProvider.notifier);

      notifier.setTab(UniversitiesTab.shortlisted);
      var state = container.read(universitiesProvider);
      expect(state.currentTab, UniversitiesTab.shortlisted);
      expect(state.filteredUniversities.length, state.shortlistedCount);

      notifier.setTab(UniversitiesTab.explore);
      state = container.read(universitiesProvider);
      expect(state.currentTab, UniversitiesTab.explore);
      expect(state.filteredUniversities.length, 17);
    });

    test('Filters universities by country', () {
      final notifier = container.read(universitiesProvider.notifier);

      // USA
      notifier.setCountry('USA');
      var state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 4);
      expect(
          state.filteredUniversities.every((u) => u.country == 'USA'), isTrue);

      // UK
      notifier.setCountry('UK');
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 4);
      expect(
          state.filteredUniversities.every((u) => u.country == 'UK'), isTrue);

      // Germany
      notifier.setCountry('Germany');
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 2);

      // Reset
      notifier.setCountry('All');
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 17);
    });

    test('Searches across university names, locations, and programs', () {
      final notifier = container.read(universitiesProvider.notifier);

      // University Name
      notifier.setSearchQuery('Stanford');
      var state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 1);
      expect(state.filteredUniversities.first.id, 'uni-stanford');

      // City / Location
      notifier.setSearchQuery('Melbourne');
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 1);
      expect(state.filteredUniversities.first.country, 'Australia');

      // Program Name
      notifier.setSearchQuery('Artificial Intelligence');
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.isNotEmpty, isTrue);

      // Clear search
      notifier.setSearchQuery('');
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.length, 17);
    });

    test('Filters by degree level and max tuition range', () {
      final notifier = container.read(universitiesProvider.notifier);

      // Degree filter
      notifier.setDegreeLevel('Master');
      var state = container.read(universitiesProvider);
      expect(state.filteredUniversities.isNotEmpty, isTrue);

      // Tuition budget filter
      notifier.setMaxTuition(40000);
      state = container.read(universitiesProvider);
      expect(state.filteredUniversities.every((u) => u.minTuition <= 40000),
          isTrue);

      // Clear all filters
      notifier.clearFilters();
      state = container.read(universitiesProvider);
      expect(state.selectedCountry, 'All');
      expect(state.selectedDegree, 'All');
      expect(state.maxTuition, isNull);
      expect(state.filteredUniversities.length, 17);
    });

    test('Toggles shortlist state with optimistic update and persistence',
        () async {
      final notifier = container.read(universitiesProvider.notifier);
      final uniId = 'uni-oxford';

      final wasShortlisted =
          container.read(universitiesProvider).isShortlisted(uniId);
      await notifier.toggleShortlist(uniId);

      var state = container.read(universitiesProvider);
      expect(state.isShortlisted(uniId), !wasShortlisted);

      // Verify write-through persistence in dataStore
      final storeShortlisted = await dataStore.isShortlisted(uniId);
      expect(storeShortlisted, !wasShortlisted);

      // Toggle back
      await notifier.toggleShortlist(uniId);
      state = container.read(universitiesProvider);
      expect(state.isShortlisted(uniId), wasShortlisted);
    });

    test('Manages comparison tray with strict maximum of 3 universities', () {
      final notifier = container.read(universitiesProvider.notifier);

      expect(notifier.toggleCompare('uni-mit'), isTrue);
      expect(notifier.toggleCompare('uni-stanford'), isTrue);
      expect(notifier.toggleCompare('uni-harvard'), isTrue);

      var state = container.read(universitiesProvider);
      expect(state.compareUniversityIds.length, 3);
      expect(state.comparisonUniversities.length, 3);
      expect(state.isComparing('uni-mit'), isTrue);

      // Attempting 4th university must be rejected with message
      final addedFourth = notifier.toggleCompare('uni-oxford');
      expect(addedFourth, isFalse);
      state = container.read(universitiesProvider);
      expect(state.compareUniversityIds.length, 3);
      expect(state.errorMessage, contains('up to 3'));

      // Remove single university
      notifier.removeFromCompare('uni-mit');
      state = container.read(universitiesProvider);
      expect(state.compareUniversityIds.length, 2);
      expect(state.isComparing('uni-mit'), isFalse);

      // Clear all
      notifier.clearCompare();
      state = container.read(universitiesProvider);
      expect(state.compareUniversityIds, isEmpty);
    });

    test('Submits direct course application and updates pipeline state',
        () async {
      final notifier = container.read(universitiesProvider.notifier);

      final app = await notifier.applyForCourse(
        universityId: 'uni-stanford',
        courseName: 'MS Computer Science (AI Track)',
        degreeLevel: 'Master',
        intake: 'Fall 2026',
      );

      expect(app, isNotNull);
      expect(app!.universityName, 'Stanford University');
      expect(app.programName, 'MS Computer Science (AI Track)');
      expect(app.stages.length, 7);

      final state = container.read(universitiesProvider);
      expect(
        state.isCourseApplied('uni-stanford', 'MS Computer Science (AI Track)'),
        isTrue,
      );
      expect(state.successMessage, contains('successfully created'));

      // Confirm in underlying dataStore
      final appsInStore = await dataStore.getApplications();
      expect(
        appsInStore.any((a) =>
            a.universityId == 'uni-stanford' &&
            a.programName == 'MS Computer Science (AI Track)'),
        isTrue,
      );
    });
  });
}
