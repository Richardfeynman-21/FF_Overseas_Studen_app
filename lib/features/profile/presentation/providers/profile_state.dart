import '../../domain/models/profile_models.dart';

/// State representation for Student Profile flow
class ProfileState {
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;
  final int activeTabIndex;
  final StudentProfileData profileData;

  const ProfileState({
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
    this.activeTabIndex = 0,
    required this.profileData,
  });

  factory ProfileState.initial() => ProfileState(
        isLoading: true,
        profileData: StudentProfileData.defaultProfile,
      );

  ProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
    int? activeTabIndex,
    StudentProfileData? profileData,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
    bool clearMessages = false,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage:
          (clearErrorMessage || clearMessages) ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          (clearSuccessMessage || clearMessages) ? null : (successMessage ?? this.successMessage),
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
      profileData: profileData ?? this.profileData,
    );
  }
}
