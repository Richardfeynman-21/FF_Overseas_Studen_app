import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../data/repositories/applications_repository.dart';
import 'applications_state.dart';

/// Provider for [ApplicationsNotifier].
final applicationsProvider =
    StateNotifierProvider<ApplicationsNotifier, ApplicationsState>((ref) {
  final repository = ref.watch(applicationsRepositoryProvider);
  return ApplicationsNotifier(repository: repository)..loadApplications();
});

/// Convenience provider for the currently selected active application.
final selectedApplicationProvider = Provider<Application?>((ref) {
  return ref.watch(applicationsProvider).selectedApplication;
});

/// StateNotifier managing the applications pipeline lifecycle and interactive tasks.
class ApplicationsNotifier extends StateNotifier<ApplicationsState> {
  final ApplicationsRepository _repository;

  ApplicationsNotifier({required ApplicationsRepository repository})
      : _repository = repository,
        super(const ApplicationsState());

  /// Loads all applications from repository and defaults active selection to the first.
  Future<void> loadApplications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final apps = await _repository.getApplications();
      final unis = await _repository.getAvailableUniversities();

      String? selectedId = state.selectedApplicationId;
      if (selectedId == null || !apps.any((a) => a.id == selectedId)) {
        selectedId = apps.isNotEmpty ? apps.first.id : null;
      }

      state = state.copyWith(
        isLoading: false,
        applications: apps,
        selectedApplicationId: selectedId,
        availableUniversities: unis,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load applications: $e',
      );
    }
  }

  /// Selects an active application by ID.
  void selectApplication(String id) {
    if (state.selectedApplicationId == id) return;
    state = state.copyWith(selectedApplicationId: id);
  }

  /// Toggles a checklist sub-task within a stage, updating the task and stage status in MockDataStore.
  Future<void> toggleStageTask({
    required String applicationId,
    required int stageId,
    required String taskId,
    required bool completed,
  }) async {
    try {
      // Optimistic in-memory update for instant responsiveness
      final updatedApps = state.applications.map((app) {
        if (app.id != applicationId) return app;

        final updatedStages = app.stages.map((stage) {
          if (stage.id != stageId) return stage;

          final updatedTasks = stage.tasks.map((task) {
            if (task.id == taskId) {
              return task.copyWith(isCompleted: completed);
            }
            return task;
          }).toList();

          final allCompleted = updatedTasks.isNotEmpty &&
              updatedTasks.every((t) => t.isCompleted);
          final anyCompleted = updatedTasks.any((t) => t.isCompleted);

          String newStatus = stage.status;
          if (allCompleted) {
            newStatus = 'completed';
          } else if (anyCompleted) {
            newStatus = 'current';
          }

          return stage.copyWith(
            tasks: updatedTasks,
            status: newStatus,
          );
        }).toList();

        return app.copyWith(stages: updatedStages);
      }).toList();

      state = state.copyWith(applications: updatedApps);

      // Persist to underlying MockDataStore via repository
      await _repository.updateStageTask(
        applicationId: applicationId,
        stageId: stageId,
        taskId: taskId,
        completed: completed,
      );

      // Re-fetch to guarantee persisted state consistency
      final refreshed = await _repository.getApplications();
      state = state.copyWith(applications: refreshed);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to update task: $e',
      );
    }
  }

  /// Creates a new application and sets it as the active application.
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final newApp = await _repository.createApplication(
        universityId: universityId,
        courseName: courseName,
        degreeLevel: degreeLevel,
        intake: intake,
      );

      final updatedList = List<Application>.from(state.applications)
        ..add(newApp);

      state = state.copyWith(
        isSubmitting: false,
        applications: updatedList,
        selectedApplicationId: newApp.id,
      );
      return newApp;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to create application: $e',
      );
      rethrow;
    }
  }
}
