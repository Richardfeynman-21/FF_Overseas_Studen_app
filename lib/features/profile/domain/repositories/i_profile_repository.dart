import '../models/profile_models.dart';

/// Abstract repository contract for Student Profile operations
abstract class IProfileRepository {
  Future<StudentProfileData> getProfile();
  Future<void> saveGeneralInfo(GeneralInfoModel generalInfo);
  Future<void> addEducation(EducationItemModel education);
  Future<void> updateEducation(EducationItemModel education);
  Future<void> deleteEducation(String id);
  Future<void> saveTestScores(TestScoresModel testScores);
  Future<void> saveVisaPermits(VisaPermitsModel visaPermits);
  Future<void> saveFullProfile(StudentProfileData profile);
}
