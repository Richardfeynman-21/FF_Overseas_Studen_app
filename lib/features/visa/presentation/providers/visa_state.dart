import '../../../../core/models/models.dart';

/// Immutable UI state for Visa Processing Center.
class VisaState {
  final VisaStatusModel? visaStatus;
  final List<ConsulateSlot> consulateSlots;
  final bool isLoading;
  final String? errorMessage;
  final String
      selectedCategory; // 'All', 'FAQ', 'Financial', 'Academic', 'Intent'
  final String? successMessage;

  const VisaState({
    this.visaStatus,
    this.consulateSlots = const [],
    this.isLoading = false,
    this.errorMessage,
    this.selectedCategory = 'All',
    this.successMessage,
  });

  List<VisaStep> get steps => visaStatus?.steps ?? const [];

  int get totalTasks {
    int count = 0;
    for (final s in steps) {
      count += s.checklist.length;
    }
    return count;
  }

  int get completedTasks {
    int count = 0;
    for (final s in steps) {
      count += s.checklist.where((c) => c.isCompleted).length;
    }
    return count;
  }

  /// Circular readiness score dynamically computed from completed checklist items.
  double get readinessScore {
    if (totalTasks == 0) return 0.0;
    return (completedTasks / totalTasks) * 100.0;
  }

  /// Whether Step 6 (Interview Day & Stamping) is unlocked.
  bool get isStep6Unlocked {
    if (steps.length < 6) return false;
    return steps.take(5).every((s) => s.status == 'completed');
  }

  /// Returns the currently active visa step.
  VisaStep? get activeStep {
    final active = steps.where((s) => s.status == 'active');
    return active.isNotEmpty
        ? active.first
        : (steps.isNotEmpty ? steps.first : null);
  }

  VisaState copyWith({
    VisaStatusModel? visaStatus,
    List<ConsulateSlot>? consulateSlots,
    bool? isLoading,
    String? errorMessage,
    String? selectedCategory,
    String? successMessage,
  }) {
    return VisaState(
      visaStatus: visaStatus ?? this.visaStatus,
      consulateSlots: consulateSlots ?? this.consulateSlots,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      successMessage: successMessage,
    );
  }
}
