import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../../../core/storage/mock_data_store_provider.dart';

/// Provider for [ConsultationRepository].
final consultationRepositoryProvider = Provider<ConsultationRepository>((ref) {
  final dataStore = ref.watch(mockDataStoreProvider);
  return ConsultationRepository(dataStore: dataStore);
});

/// Repository handling all consultation scheduling and booking operations.
class ConsultationRepository {
  final IMockDataStore _dataStore;

  const ConsultationRepository({required IMockDataStore dataStore})
      : _dataStore = dataStore;

  /// Fetches available slots for a given date.
  Future<List<ConsultationSlot>> getAvailableSlots(DateTime date) async {
    return await _dataStore.getAvailableSlots(date);
  }

  /// Fetches all booked consultations.
  Future<List<ConsultationBooking>> getBookedConsultations() async {
    return await _dataStore.getBookedConsultations();
  }

  /// Books a consultation slot and persists to MockDataStore.
  Future<ConsultationBooking> bookConsultation({
    required DateTime date,
    required String slotTime,
    required String counselorId,
    String? topic,
  }) async {
    return await _dataStore.bookConsultation(
      date: date,
      slotTime: slotTime,
      counselorId: counselorId,
      topic: topic,
    );
  }
}
