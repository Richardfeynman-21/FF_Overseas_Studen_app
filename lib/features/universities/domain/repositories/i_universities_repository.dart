import '../../../../core/models/models.dart';

/// Abstract repository interface for Universities and Course Discovery
abstract class IUniversitiesRepository {
  /// Fetches universities with optional search and filter criteria
  Future<List<University>> getUniversities({
    String? country,
    String? query,
    String? degree,
    String? intake,
    double? maxTuition,
    String? sortBy,
  });

  /// Fetches a single university by its ID
  Future<University?> getUniversityById(String id);

  /// Fetches all courses offered by a university
  Future<List<Course>> getCoursesByUniversity(String universityId);

  /// Toggles shortlisting for a university
  Future<void> toggleShortlist(String universityId);

  /// Retrieves all shortlisted university IDs
  Future<List<String>> getShortlistedIds();

  /// Checks if a university is shortlisted
  Future<bool> isShortlisted(String universityId);

  /// Creates a new application in the student pipeline for a course
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  });
}
