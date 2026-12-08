import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../../../core/storage/mock_data_store_provider.dart';

/// Provider for [ApplicationsRepository].
final applicationsRepositoryProvider = Provider<ApplicationsRepository>((ref) {
  final dataStore = ref.watch(mockDataStoreProvider);
  return ApplicationsRepository(dataStore: dataStore);
});

/// Repository handling all applications pipeline data operations.
class ApplicationsRepository {
  final IMockDataStore _dataStore;

  const ApplicationsRepository({required IMockDataStore dataStore})
      : _dataStore = dataStore;

  /// Fetches all applications for the student.
  Future<List<Application>> getApplications() async {
    return await _dataStore.getApplications();
  }

  /// Fetches a specific application by ID.
  Future<Application?> getApplicationById(String id) async {
    return await _dataStore.getApplicationById(id);
  }

  /// Updates a sub-task within a stage of an application.
  Future<void> updateStageTask({
    required String applicationId,
    required int stageId,
    required String taskId,
    required bool completed,
  }) async {
    await _dataStore.updateStageTask(
      applicationId,
      stageId,
      taskId,
      completed,
    );
  }

  /// Creates a new application.
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  }) async {
    return await _dataStore.createApplication(
      universityId: universityId,
      courseName: courseName,
      degreeLevel: degreeLevel,
      intake: intake,
    );
  }

  /// Fetches available universities for the application creation flow.
  Future<List<University>> getAvailableUniversities() async {
    return await _dataStore.getUniversities();
  }
}
