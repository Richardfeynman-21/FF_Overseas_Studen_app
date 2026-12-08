import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/visa_repository.dart';
import 'visa_state.dart';

/// Provider for [VisaNotifier].
final visaProvider = StateNotifierProvider<VisaNotifier, VisaState>((ref) {
  final repository = ref.watch(visaRepositoryProvider);
  return VisaNotifier(repository: repository)..loadVisaData();
});

/// StateNotifier managing Visa Processing Center operations.
class VisaNotifier extends StateNotifier<VisaState> {
  final VisaRepository _repository;

  VisaNotifier({required VisaRepository repository})
      : _repository = repository,
        super(const VisaState());

  /// Loads overall visa status and consulate slots from repository.
  Future<void> loadVisaData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final status = await _repository.getVisaStatus();
      final slots = await _repository.getConsulateSlots();
      state = state.copyWith(
        isLoading: false,
        visaStatus: status,
        consulateSlots: slots,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load visa data: $e',
      );
    }
  }

  /// Toggles a checklist sub-task and re-hydrates state from MockDataStore.
  Future<void> toggleTask({
    required int stepId,
    required String taskId,
    required bool isCompleted,
  }) async {
    try {
      await _repository.toggleVisaTask(stepId, taskId, isCompleted);
      final updatedStatus = await _repository.getVisaStatus();
      state = state.copyWith(visaStatus: updatedStatus);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update task: $e');
    }
  }

  /// Updates the active category filter for visa interview prep resources.
  void setCategoryFilter(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  /// Requests a mock interview with the counselor.
  Future<bool> requestMockInterview({
    required DateTime date,
    required String roundName,
    required String notes,
  }) async {
    try {
      await _repository.requestMockInterview(
        date: date,
        roundName: roundName,
        notes: notes,
      );
      state = state.copyWith(
        successMessage:
            'Mock Interview ($roundName) booked successfully for ${_formatDate(date)}!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to book mock interview: $e');
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}
