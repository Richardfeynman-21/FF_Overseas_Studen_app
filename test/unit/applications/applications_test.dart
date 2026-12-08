import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/features/applications/data/repositories/applications_repository.dart';
import 'package:ff_overseas_student/features/applications/presentation/providers/applications_provider.dart';

void main() {
  group('Applications Pipeline Unit Tests', () {
    late MockDataStore dataStore;
    late ApplicationsRepository repository;
    late ApplicationsNotifier notifier;

    setUp(() async {
      dataStore = MockDataStore(
        prefs: null,
        config: const MockLatencyConfig.zero(),
      );
      repository = ApplicationsRepository(dataStore: dataStore);
      notifier = ApplicationsNotifier(repository: repository);
      await notifier.loadApplications();
    });

    test('Loads 3 default applications with Toronto CS selected initially', () {
      expect(notifier.state.applications.length, 3);
      expect(notifier.state.selectedApplicationId, 'app-toronto-cs');
      expect(notifier.state.selectedApplication?.universityName,
          'University of Toronto');
      expect(notifier.state.selectedApplication?.stages.length, 7);
      expect(notifier.state.totalApplications, 3);
    });

    test('Switches active application between Toronto CS, UBC DS, McGill AI',
        () {
      notifier.selectApplication('app-ubc-ds');
      expect(notifier.state.selectedApplicationId, 'app-ubc-ds');
      expect(notifier.state.selectedApplication?.universityName,
          'University of British Columbia');

      notifier.selectApplication('app-mcgill-ai');
      expect(notifier.state.selectedApplicationId, 'app-mcgill-ai');
      expect(notifier.state.selectedApplication?.universityName,
          'McGill University');
    });

    test('Calculates overall progress percentage based on completed stages',
        () {
      final app = notifier.state.selectedApplication!;
      final completed = app.stages.where((s) => s.status == 'completed').length;
      final expectedProgress = (completed / 7) * 100.0;
      expect(notifier.state.overallProgress, closeTo(expectedProgress, 0.1));
    });

    test('Toggles subtask and updates stage status in MockDataStore', () async {
      final app = notifier.state.selectedApplication!;
      final stage5 = app.stages.firstWhere((s) => s.id == 5);
      expect(stage5.status, 'current');

      // Complete all remaining tasks in Stage 5
      await notifier.toggleStageTask(
        applicationId: app.id,
        stageId: 5,
        taskId: 'stg5-t2',
        completed: true,
      );
      await notifier.toggleStageTask(
        applicationId: app.id,
        stageId: 5,
        taskId: 'stg5-t3',
        completed: true,
      );

      final updatedApp = notifier.state.selectedApplication!;
      final updatedStage5 = updatedApp.stages.firstWhere((s) => s.id == 5);
      expect(updatedStage5.status, 'completed');
      expect(updatedStage5.tasks.every((t) => t.isCompleted), isTrue);
      expect(updatedStage5.completionDate, isNotEmpty);
    });

    test('Creates new application and selects it as active in state', () async {
      final newApp = await notifier.createApplication(
        universityId: 'uni-oxford',
        courseName: 'MSc Advanced Computer Science',
        degreeLevel: 'Master',
        intake: 'Fall 2026',
      );

      expect(notifier.state.applications.length, 4);
      expect(notifier.state.selectedApplicationId, newApp.id);
      expect(notifier.state.selectedApplication?.universityName,
          'University of Oxford');
      expect(notifier.state.selectedApplication?.programName,
          'MSc Advanced Computer Science');
      expect(notifier.state.selectedApplication?.stages.length, 7);
    });
  });
}
