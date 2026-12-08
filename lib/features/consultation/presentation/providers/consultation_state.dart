import '../../../../core/models/models.dart';

/// Immutable UI state for Consultation Booking.
class ConsultationState {
  final DateTime selectedDate;
  final List<ConsultationSlot> availableSlots;
  final String? selectedSlotTime;
  final String selectedTopic;
  final List<ConsultationBooking> bookedConsultations;
  final bool isLoading;
  final bool isBooking;
  final ConsultationBooking? lastBooking;
  final String? errorMessage;

  ConsultationState({
    DateTime? selectedDate,
    this.availableSlots = const [],
    this.selectedSlotTime,
    this.selectedTopic = 'University Shortlisting & SOP Review',
    this.bookedConsultations = const [],
    this.isLoading = false,
    this.isBooking = false,
    this.lastBooking,
    this.errorMessage,
  }) : selectedDate = selectedDate ?? DateTime.now();

  /// Morning slots (e.g. 09:30 AM, 11:00 AM)
  List<ConsultationSlot> get morningSlots =>
      availableSlots.where((s) => s.slotTime.contains('AM')).toList();

  /// Afternoon & Evening slots (e.g. 02:00 PM, 03:30 PM, 05:00 PM)
  List<ConsultationSlot> get afternoonSlots =>
      availableSlots.where((s) => s.slotTime.contains('PM')).toList();

  bool get canBook => selectedSlotTime != null && !isBooking;

  ConsultationState copyWith({
    DateTime? selectedDate,
    List<ConsultationSlot>? availableSlots,
    String? selectedSlotTime,
    String? selectedTopic,
    List<ConsultationBooking>? bookedConsultations,
    bool? isLoading,
    bool? isBooking,
    ConsultationBooking? lastBooking,
    String? errorMessage,
  }) {
    return ConsultationState(
      selectedDate: selectedDate ?? this.selectedDate,
      availableSlots: availableSlots ?? this.availableSlots,
      selectedSlotTime: selectedSlotTime ?? this.selectedSlotTime,
      selectedTopic: selectedTopic ?? this.selectedTopic,
      bookedConsultations: bookedConsultations ?? this.bookedConsultations,
      isLoading: isLoading ?? this.isLoading,
      isBooking: isBooking ?? this.isBooking,
      lastBooking: lastBooking,
      errorMessage: errorMessage,
    );
  }
}
