import '../../../../core/models/models.dart';
import '../../domain/repositories/i_dashboard_repository.dart';

/// State representation for the Student Dashboard
class DashboardState {
  final bool isLoading;
  final String? errorMessage;
  final DashboardData? data;
  final String selectedApplicationId;
  final bool isCallbackSubmitting;
  final String? callbackSuccessMessage;

  const DashboardState({
    this.isLoading = false,
    this.errorMessage,
    this.data,
    this.selectedApplicationId = '',
    this.isCallbackSubmitting = false,
    this.callbackSuccessMessage,
  });

  Application? get selectedApplication {
    if (data == null) return null;
    for (final app in data!.applications) {
      if (app.id == selectedApplicationId) return app;
    }
    return data!.applications.isNotEmpty ? data!.applications.first : null;
  }

  DashboardState copyWith({
    bool? isLoading,
    String? errorMessage,
    DashboardData? data,
    String? selectedApplicationId,
    bool? isCallbackSubmitting,
    String? callbackSuccessMessage,
    bool clearErrorMessage = false,
    bool clearCallbackMessage = false,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      data: data ?? this.data,
      selectedApplicationId:
          selectedApplicationId ?? this.selectedApplicationId,
      isCallbackSubmitting: isCallbackSubmitting ?? this.isCallbackSubmitting,
      callbackSuccessMessage: clearCallbackMessage
          ? null
          : (callbackSuccessMessage ?? this.callbackSuccessMessage),
    );
  }
}
