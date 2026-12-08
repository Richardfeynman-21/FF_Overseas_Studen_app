import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../data/repositories/consultation_repository.dart';
import 'consultation_state.dart';

/// Provider for [ConsultationNotifier].
final consultationProvider =
    StateNotifierProvider<ConsultationNotifier, ConsultationState>((ref) {
  final repository = ref.watch(consultationRepositoryProvider);
  return ConsultationNotifier(repository: repository)..loadInitialData();
});

/// StateNotifier managing consultation calendar slots and booking workflows.
class ConsultationNotifier extends StateNotifier<ConsultationState> {
  final ConsultationRepository _repository;

  ConsultationNotifier({required ConsultationRepository repository})
      : _repository = repository,
        super(ConsultationState());

  /// Loads initial available slots and prior bookings.
  Future<void> loadInitialData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final slots = await _repository.getAvailableSlots(state.selectedDate);
      final bookings = await _repository.getBookedConsultations();
      state = state.copyWith(
        isLoading: false,
        availableSlots: slots,
        bookedConsultations: bookings,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load consultation data: $e',
      );
    }
  }

  /// Changes the active calendar date and refreshes available slots.
  Future<void> selectDate(DateTime date) async {
    state = state.copyWith(
      selectedDate: date,
      selectedSlotTime: null,
      isLoading: true,
      errorMessage: null,
    );
    try {
      final slots = await _repository.getAvailableSlots(date);
      state = state.copyWith(
        isLoading: false,
        availableSlots: slots,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load slots for selected date: $e',
      );
    }
  }

  /// Selects a time slot for booking.
  void selectSlot(String slotTime) {
    state = state.copyWith(selectedSlotTime: slotTime);
  }

  /// Sets the consultation discussion topic.
  void setTopic(String topic) {
    state = state.copyWith(selectedTopic: topic);
  }

  /// Confirms and commits the booking to MockDataStore.
  Future<ConsultationBooking?> bookAppointment() async {
    if (state.selectedSlotTime == null) {
      state =
          state.copyWith(errorMessage: 'Please select an available time slot.');
      return null;
    }

    state = state.copyWith(isBooking: true, errorMessage: null);
    try {
      final booking = await _repository.bookConsultation(
        date: state.selectedDate,
        slotTime: state.selectedSlotTime!,
        counselorId: 'counselor-sarah-01',
        topic: state.selectedTopic,
      );

      // Refresh slots and bookings list
      final updatedSlots =
          await _repository.getAvailableSlots(state.selectedDate);
      final updatedBookings = await _repository.getBookedConsultations();

      state = state.copyWith(
        isBooking: false,
        availableSlots: updatedSlots,
        bookedConsultations: updatedBookings,
        lastBooking: booking,
        selectedSlotTime: null,
      );
      return booking;
    } catch (e) {
      state = state.copyWith(
        isBooking: false,
        errorMessage: 'Failed to complete booking: $e',
      );
      return null;
    }
  }

  void clearLastBooking() {
    state = state.copyWith(lastBooking: null);
  }
}
