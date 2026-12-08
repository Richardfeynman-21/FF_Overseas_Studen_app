import '../../../../core/models/models.dart';

/// Immutable state representing the Applications Pipeline view.
class ApplicationsState {
  final bool isLoading;
  final String? errorMessage;
  final List<Application> applications;
  final String? selectedApplicationId;
  final bool isSubmitting;
  final List<University> availableUniversities;

  const ApplicationsState({
    this.isLoading = false,
    this.errorMessage,
    this.applications = const [],
    this.selectedApplicationId,
    this.isSubmitting = false,
    this.availableUniversities = const [],
  });

  /// The currently selected active application, or the first application as fallback.
  Application? get selectedApplication {
    if (applications.isEmpty) return null;
    if (selectedApplicationId != null) {
      final found =
          applications.where((a) => a.id == selectedApplicationId).firstOrNull;
      if (found != null) return found;
    }
    return applications.first;
  }

  /// Overall progress percentage of the selected application (0.0 to 100.0).
  double get overallProgress => selectedApplication?.progressPercentage ?? 0.0;

  /// Total count of applications.
  int get totalApplications => applications.length;

  ApplicationsState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Application>? applications,
    String? selectedApplicationId,
    bool? isSubmitting,
    List<University>? availableUniversities,
  }) {
    return ApplicationsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      applications: applications ?? this.applications,
      selectedApplicationId:
          selectedApplicationId ?? this.selectedApplicationId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      availableUniversities:
          availableUniversities ?? this.availableUniversities,
    );
  }
}
