import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../../../core/storage/mock_data_store_provider.dart';

/// Provider for [VisaRepository].
final visaRepositoryProvider = Provider<VisaRepository>((ref) {
  final dataStore = ref.watch(mockDataStoreProvider);
  return VisaRepository(dataStore: dataStore);
});

/// Repository handling all Visa Processing Center data operations.
class VisaRepository {
  final IMockDataStore _dataStore;

  const VisaRepository({required IMockDataStore dataStore})
      : _dataStore = dataStore;

  /// Fetches the overall visa status including all 6 steps.
  Future<VisaStatusModel> getVisaStatus() async {
    return await _dataStore.getVisaStatus();
  }

  /// Fetches the 6 visa tracking steps.
  Future<List<VisaStep>> getVisaSteps() async {
    return await _dataStore.getVisaSteps();
  }

  /// Toggles a checklist item inside a visa step and persists state.
  Future<void> toggleVisaTask(int stepId, String taskId, bool completed) async {
    await _dataStore.toggleVisaTask(stepId, taskId, completed);
  }

  /// Fetches live appointment slot availability for the 5 Indian consulates.
  Future<List<ConsulateSlot>> getConsulateSlots() async {
    return await _dataStore.getConsulateSlots();
  }

  /// Submits a request for a mock visa interview session.
  Future<ConsultationBooking> requestMockInterview({
    required DateTime date,
    required String roundName,
    required String notes,
  }) async {
    return await _dataStore.bookConsultation(
      date: date,
      slotTime: '02:00 PM',
      counselorId: 'counselor-sarah-01',
      topic: 'Mock Visa Interview ($roundName): $notes',
    );
  }
}
