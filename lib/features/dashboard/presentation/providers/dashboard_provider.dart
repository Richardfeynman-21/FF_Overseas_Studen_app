import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/mock_data_store_provider.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../domain/repositories/i_dashboard_repository.dart';
import 'dashboard_state.dart';

/// Provider for the Dashboard Repository wired to mockDataStoreProvider
final dashboardRepositoryProvider = Provider<IDashboardRepository>((ref) {
  final store = ref.watch(mockDataStoreProvider);
  return DashboardRepository(store);
});

/// StateNotifier for Dashboard state management
class DashboardNotifier extends StateNotifier<DashboardState> {
  final IDashboardRepository _repository;

  DashboardNotifier(this._repository) : super(const DashboardState()) {
    loadDashboard();
  }

  Future<void> loadDashboard({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, clearErrorMessage: true);
    }
    try {
      final data = await _repository.getDashboardData(
        selectedAppId: state.selectedApplicationId.isNotEmpty
            ? state.selectedApplicationId
            : null,
      );
      state = state.copyWith(
        isLoading: false,
        data: data,
        selectedApplicationId: data.selectedApplicationId,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load dashboard data: $e',
      );
    }
  }

  void selectApplication(String appId) {
    if (state.selectedApplicationId == appId) return;
    state = state.copyWith(selectedApplicationId: appId);
  }

  Future<void> togglePriorityAction(String actionId, bool completed) async {
    // Optimistic UI update
    if (state.data != null) {
      final updatedActions = state.data!.priorityActions.map((action) {
        if (action.id == actionId) {
          return action.copyWith(isCompleted: completed);
        }
        return action;
      }).toList();

      final updatedData = DashboardData(
        studentName: state.data!.studentName,
        isVerifiedProfile: state.data!.isVerifiedProfile,
        applications: state.data!.applications,
        selectedApplicationId: state.data!.selectedApplicationId,
        documents: state.data!.documents,
        priorityActions: updatedActions,
        activeApplicationsCount: state.data!.activeApplicationsCount,
        offersCount: state.data!.offersCount,
        verifiedDocsCount: state.data!.verifiedDocsCount,
        totalDocsCount: state.data!.totalDocsCount,
        visaReadinessPercent: state.data!.visaReadinessPercent,
        counselorName: state.data!.counselorName,
        counselorTitle: state.data!.counselorTitle,
        counselorRating: state.data!.counselorRating,
        counselorExperience: state.data!.counselorExperience,
        counselorId: state.data!.counselorId,
      );
      state = state.copyWith(data: updatedData);
    }

    try {
      await _repository.togglePriorityAction(actionId, completed);
    } catch (e) {
      // Revert if failed
      await loadDashboard(silent: true);
    }
  }

  Future<void> addPriorityAction({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  }) async {
    try {
      await _repository.addPriorityAction(
        title: title,
        description: description,
        badge: badge,
        badgeColorToken: badgeColorToken,
        actionRoute: actionRoute,
      );
      await loadDashboard(silent: true);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to add action item: $e');
    }
  }

  Future<bool> requestCallback({
    String topic = 'Application & Visa Assistance',
  }) async {
    if (state.data == null) return false;
    state =
        state.copyWith(isCallbackSubmitting: true, clearCallbackMessage: true);
    try {
      await _repository.requestCounselorCallback(
        counselorId: state.data!.counselorId,
        topic: topic,
      );
      state = state.copyWith(
        isCallbackSubmitting: false,
        callbackSuccessMessage:
            'Callback request submitted! ${state.data!.counselorName} will contact you within 2 business hours.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isCallbackSubmitting: false,
        errorMessage: 'Failed to request callback: $e',
      );
      return false;
    }
  }

  void clearCallbackMessage() {
    state = state.copyWith(clearCallbackMessage: true);
  }
}

/// Central StateNotifierProvider for the Student Dashboard
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return DashboardNotifier(repository);
});
