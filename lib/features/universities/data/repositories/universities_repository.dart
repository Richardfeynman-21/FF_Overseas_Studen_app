import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../domain/repositories/i_universities_repository.dart';

/// Concrete implementation of [IUniversitiesRepository] backed by [IMockDataStore].
class UniversitiesRepository implements IUniversitiesRepository {
  final IMockDataStore _store;

  UniversitiesRepository(this._store);

  @override
  Future<List<University>> getUniversities({
    String? country,
    String? query,
    String? degree,
    String? intake,
    double? maxTuition,
    String? sortBy,
  }) {
    return _store.getUniversities(
      country: country,
      query: query,
      degree: degree,
      intake: intake,
      maxTuition: maxTuition,
      sortBy: sortBy,
    );
  }

  @override
  Future<University?> getUniversityById(String id) {
    return _store.getUniversityById(id);
  }

  @override
  Future<List<Course>> getCoursesByUniversity(String universityId) {
    return _store.getCoursesByUniversity(universityId);
  }

  @override
  Future<void> toggleShortlist(String universityId) {
    return _store.toggleShortlist(universityId);
  }

  @override
  Future<List<String>> getShortlistedIds() {
    return _store.getShortlistedIds();
  }

  @override
  Future<bool> isShortlisted(String universityId) {
    return _store.isShortlisted(universityId);
  }

  @override
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  }) {
    return _store.createApplication(
      universityId: universityId,
      courseName: courseName,
      degreeLevel: degreeLevel,
      intake: intake,
    );
  }
}
