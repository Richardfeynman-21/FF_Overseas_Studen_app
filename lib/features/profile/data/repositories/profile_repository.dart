import '../../../../core/storage/i_mock_data_store.dart';

import '../../domain/models/profile_models.dart';
import '../../domain/repositories/i_profile_repository.dart';

/// Concrete implementation of [IProfileRepository] wired to [IMockDataStore].
class ProfileRepository implements IProfileRepository {
  final IMockDataStore _store;

  ProfileRepository(this._store);

  @override
  Future<StudentProfileData> getProfile() async {
    final rawData = await _store.getProfileData();

    // If already saved with rich structured JSON
    if (rawData.containsKey('generalInfo') ||
        rawData.containsKey('educationList')) {
      return StudentProfileData.fromJson(rawData);
    }

    // Otherwise merge default rich data with any flat key/values present
    final defaultData = StudentProfileData.defaultProfile;
    final mergedGeneral = defaultData.generalInfo.copyWith(
      firstName: rawData['firstName'] as String?,
      lastName: rawData['lastName'] as String?,
      email: rawData['email'] as String?,
      phone: rawData['phone'] as String?,
      country: rawData['country'] as String?,
      targetCountry: rawData['targetCountry'] as String?,
      targetDegree: rawData['degreeLevel'] as String? ??
          rawData['targetDegree'] as String?,
      targetIntake: rawData['targetIntake'] as String?,
    );

    final merged = defaultData.copyWith(
      id: rawData['id'] as String? ?? defaultData.id,
      generalInfo: mergedGeneral,
    );

    // Save initial rich structure back to store
    await _store.updateProfileData(merged.toJson());
    return merged;
  }

  @override
  Future<void> saveGeneralInfo(GeneralInfoModel generalInfo) async {
    final current = await getProfile();
    final updated = current.copyWith(generalInfo: generalInfo);
    await saveFullProfile(updated);
  }

  @override
  Future<void> addEducation(EducationItemModel education) async {
    final current = await getProfile();
    final updatedList = List<EducationItemModel>.from(current.educationList)
      ..add(education);
    final updated = current.copyWith(educationList: updatedList);
    await saveFullProfile(updated);
  }

  @override
  Future<void> updateEducation(EducationItemModel education) async {
    final current = await getProfile();
    final updatedList = current.educationList.map((item) {
      return item.id == education.id ? education : item;
    }).toList();
    final updated = current.copyWith(educationList: updatedList);
    await saveFullProfile(updated);
  }

  @override
  Future<void> deleteEducation(String id) async {
    final current = await getProfile();
    final updatedList =
        current.educationList.where((item) => item.id != id).toList();
    final updated = current.copyWith(educationList: updatedList);
    await saveFullProfile(updated);
  }

  @override
  Future<void> saveTestScores(TestScoresModel testScores) async {
    final current = await getProfile();
    final updated = current.copyWith(testScores: testScores);
    await saveFullProfile(updated);
  }

  @override
  Future<void> saveVisaPermits(VisaPermitsModel visaPermits) async {
    final current = await getProfile();
    final updated = current.copyWith(visaPermits: visaPermits);
    await saveFullProfile(updated);
  }

  @override
  Future<void> saveFullProfile(StudentProfileData profile) async {
    await _store.updateProfileData(profile.toJson());
  }
}
