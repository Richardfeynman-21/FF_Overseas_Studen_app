import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/mock_data_store_provider.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/profile_models.dart';
import '../../domain/repositories/i_profile_repository.dart';
import 'profile_state.dart';

/// Central provider for the Profile Repository wired to MockDataStore
final profileRepositoryProvider = Provider<IProfileRepository>((ref) {
  final store = ref.watch(mockDataStoreProvider);
  return ProfileRepository(store);
});

/// StateNotifier for Profile feature and 4-tab workflow
class ProfileNotifier extends StateNotifier<ProfileState> {
  final IProfileRepository _repository;

  ProfileNotifier(this._repository) : super(ProfileState.initial()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, clearErrorMessage: true);
    try {
      final profile = await _repository.getProfile();
      state = state.copyWith(
        isLoading: false,
        profileData: profile,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load profile data: $e',
      );
    }
  }

  void setActiveTab(int index) {
    if (state.activeTabIndex == index) return;
    state = state.copyWith(activeTabIndex: index);
  }

  Future<bool> updateGeneralInfo(GeneralInfoModel generalInfo) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updated = state.profileData.copyWith(generalInfo: generalInfo);
      await _repository.saveFullProfile(updated);
      state = state.copyWith(
        isSaving: false,
        profileData: updated,
        successMessage: 'General information saved successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save general information: $e',
      );
      return false;
    }
  }

  Future<bool> addEducation(EducationItemModel item) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updatedList =
          List<EducationItemModel>.from(state.profileData.educationList)
            ..add(item);
      final updated = state.profileData.copyWith(educationList: updatedList);
      await _repository.saveFullProfile(updated);
      state = state.copyWith(
        isSaving: false,
        profileData: updated,
        successMessage: 'Education history added successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to add education: $e',
      );
      return false;
    }
  }

  Future<bool> updateEducation(EducationItemModel item) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updatedList = state.profileData.educationList.map((e) {
        return e.id == item.id ? item : e;
      }).toList();
      final updated = state.profileData.copyWith(educationList: updatedList);
      await _repository.saveFullProfile(updated);
      state = state.copyWith(
        isSaving: false,
        profileData: updated,
        successMessage: 'Education record updated.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to update education: $e',
      );
      return false;
    }
  }

  Future<bool> deleteEducation(String id) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updatedList =
          state.profileData.educationList.where((e) => e.id != id).toList();
      final updated = state.profileData.copyWith(educationList: updatedList);
      await _repository.saveFullProfile(updated);
      state = state.copyWith(
        isSaving: false,
        profileData: updated,
        successMessage: 'Education record removed.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to remove education: $e',
      );
      return false;
    }
  }

  Future<bool> updateTestScores(TestScoresModel testScores) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updated = state.profileData.copyWith(testScores: testScores);
      await _repository.saveFullProfile(updated);
      state = state.copyWith(
        isSaving: false,
        profileData: updated,
        successMessage: 'Test scores saved successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save test scores: $e',
      );
      return false;
    }
  }

  Future<bool> updateVisaPermits(VisaPermitsModel visaPermits) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updated = state.profileData.copyWith(visaPermits: visaPermits);
      await _repository.saveFullProfile(updated);
      state = state.copyWith(
        isSaving: false,
        profileData: updated,
        successMessage: 'Visa & permit details saved.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save visa & permit details: $e',
      );
      return false;
    }
  }

  void saveAndContinue() {
    if (state.activeTabIndex < 3) {
      setActiveTab(state.activeTabIndex + 1);
    }
  }

  void clearMessages() {
    state = state.copyWith(
      clearErrorMessage: true,
      clearSuccessMessage: true,
    );
  }
}

/// Central StateNotifierProvider for Student Profile
final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return ProfileNotifier(repository);
});
