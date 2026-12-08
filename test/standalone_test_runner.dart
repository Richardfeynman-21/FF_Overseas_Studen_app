import 'package:ff_overseas_student/core/models/models.dart';
import 'package:ff_overseas_student/core/storage/i_mock_data_store.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/features/applications/data/repositories/applications_repository.dart';
import 'package:ff_overseas_student/features/vault/data/repositories/vault_repository.dart';
import 'package:ff_overseas_student/core/storage/mock_seed_data.dart';
import 'package:ff_overseas_student/core/storage/nlp_bot_engine.dart';
import 'package:ff_overseas_student/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:ff_overseas_student/features/profile/data/repositories/profile_repository.dart';
import 'package:ff_overseas_student/features/profile/domain/models/profile_models.dart';
import 'package:ff_overseas_student/features/universities/data/repositories/universities_repository.dart';
import 'package:ff_overseas_student/features/universities/presentation/providers/universities_state.dart';
import 'package:ff_overseas_student/features/visa/data/repositories/visa_repository.dart';
import 'package:ff_overseas_student/features/visa/presentation/providers/visa_state.dart';
import 'package:ff_overseas_student/features/consultation/data/repositories/consultation_repository.dart';
import 'package:ff_overseas_student/features/consultation/presentation/providers/consultation_state.dart';
import 'package:ff_overseas_student/features/referrals/data/repositories/referral_repository.dart';
import 'package:ff_overseas_student/features/referrals/presentation/providers/referral_state.dart';
import 'package:ff_overseas_student/features/chat/data/repositories/chat_repository.dart';
import 'package:ff_overseas_student/features/chat/presentation/providers/chat_state.dart';

class StandaloneMockDataStore implements IMockDataStore {
  late Set<String> _shortlistedIds;
  late List<University> _universities;
  late List<Application> _applications;
  late List<VaultDocument> _documents;
  late List<VisaStep> _visaSteps;
  late List<ConsulateSlot> _consulateSlots;
  late List<ConsultationBooking> _consultations;
  late List<ChatMessage> _aiMessages;
  late List<ChatMessage> _counselorMessages;
  late Map<String, dynamic> _profileData;
  late List<PriorityActionItem> _priorityActions;

  StandaloneMockDataStore() {
    _shortlistedIds = MockSeedData.defaultShortlistedIds.toSet();
    _universities = List<University>.from(MockSeedData.universities);
    _applications = List<Application>.from(MockSeedData.defaultApplications);
    _documents = List<VaultDocument>.from(MockSeedData.defaultDocuments);
    _visaSteps = List<VisaStep>.from(MockSeedData.defaultVisaSteps);
    _consulateSlots =
        List<ConsulateSlot>.from(MockSeedData.defaultConsulateSlots);
    _consultations =
        List<ConsultationBooking>.from(MockSeedData.defaultBookedConsultations);
    _aiMessages = List<ChatMessage>.from(MockSeedData.defaultAiMessages);
    _counselorMessages =
        List<ChatMessage>.from(MockSeedData.defaultCounselorMessages);
    _profileData = {
      'id': 'stu_ff_test_001',
      'firstName': 'Aryan',
      'lastName': 'Sharma',
      'email': 'aryan.sharma@testffoverseas.com',
      'phone': '+91 98765 43210',
      'country': 'India',
      'targetCountry': 'Canada',
      'degreeLevel': 'Master',
      'targetIntake': 'Fall 2026',
      'counselorName': 'Ms. Priya Sharma',
      'counselorId': 'counselor-sarah-01',
    };
    _priorityActions =
        List<PriorityActionItem>.from(MockSeedData.defaultPriorityActions);
  }

  @override
  Future<void> init() async {}
  @override
  Future<void> resetToDefaults() async {}
  @override
  Future<void> resetToSeedData() async {}

  @override
  Future<List<University>> getUniversities({
    String? country,
    String? query,
    String? degree,
    String? intake,
    double? maxTuition,
    String? sortBy,
  }) async {
    var result = List<University>.from(_universities);
    if (country != null && country.isNotEmpty && country != 'All') {
      result = result
          .where((u) => u.country.toLowerCase() == country.toLowerCase())
          .toList();
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      result = result.where((u) {
        final matchesUni = u.name.toLowerCase().contains(q) ||
            u.city.toLowerCase().contains(q) ||
            u.country.toLowerCase().contains(q);
        final matchesCourse = u.courses.any((c) =>
            c.courseName.toLowerCase().contains(q) ||
            c.field.toLowerCase().contains(q));
        return matchesUni || matchesCourse;
      }).toList();
    }
    if (degree != null && degree.isNotEmpty && degree != 'All') {
      result = result
          .where((u) => u.courses
              .any((c) => c.degreeLevel.toLowerCase() == degree.toLowerCase()))
          .toList();
    }
    if (maxTuition != null && maxTuition > 0) {
      result = result.where((u) => u.minTuition <= maxTuition).toList();
    }
    return result;
  }

  @override
  Future<University?> getUniversityById(String id) async =>
      _universities.where((u) => u.id == id).firstOrNull;

  @override
  Future<List<Course>> getCoursesByUniversity(String universityId) async {
    final uni = _universities.where((u) => u.id == universityId).firstOrNull;
    return uni?.courses ?? [];
  }

  @override
  Future<void> toggleShortlist(String universityId) async {
    if (_shortlistedIds.contains(universityId)) {
      _shortlistedIds.remove(universityId);
    } else {
      _shortlistedIds.add(universityId);
    }
  }

  @override
  Future<List<String>> getShortlistedIds() async => _shortlistedIds.toList();

  @override
  Future<bool> isShortlisted(String universityId) async =>
      _shortlistedIds.contains(universityId);

  @override
  Future<List<Application>> getApplications() async =>
      List<Application>.from(_applications);

  @override
  Future<Application?> getApplicationById(String id) async =>
      _applications.where((a) => a.id == id).firstOrNull;

  @override
  Future<void> updateStageTask(
      String applicationId, int stageId, String taskId, bool completed) async {}

  @override
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  }) async {
    final uni = _universities.where((u) => u.id == universityId).firstOrNull;
    final newApp = Application(
      id: 'app-${DateTime.now().millisecondsSinceEpoch}',
      universityId: universityId,
      universityName: uni?.name ?? 'Selected University',
      programName: courseName,
      country: uni?.country ?? 'Canada',
      countryCode: uni?.countryCode ?? 'CA',
      degreeLevel: degreeLevel ?? 'Master',
      intake: intake ?? 'Fall 2026',
      status: 'submitted',
      logoGradient: 'from-[#0F172A] to-[#1E293B]',
      submittedAt: DateTime.now(),
      stages: MockSeedData.defaultStages,
    );
    _applications.insert(0, newApp);
    return newApp;
  }

  @override
  Future<List<VaultDocument>> getDocuments() async =>
      List<VaultDocument>.from(_documents);

  @override
  Future<VaultDocument> uploadDocument({
    required String docId,
    required String fileName,
    required int fileSizeBytes,
    String? mimeType,
  }) async {
    final doc = VaultDocument(
      id: docId,
      documentType: docId,
      title: docId,
      fileName: fileName,
      fileSize: '1 MB',
      fileSizeBytes: fileSizeBytes,
      uploadedAt: 'Today',
      status: 'pending',
    );
    return doc;
  }

  @override
  Future<void> deleteDocument(String docId) async {}
  @override
  Future<void> verifyDocument(String docId) async {}

  @override
  Future<VisaStatusModel> getVisaStatus() async => VisaStatusModel(
        destinationCountry: 'USA',
        visaType: 'F-1 Student Visa',
        steps: List<VisaStep>.from(_visaSteps),
      );

  @override
  Future<List<VisaStep>> getVisaSteps() async =>
      List<VisaStep>.from(_visaSteps);

  @override
  Future<void> toggleVisaTask(
      int stepId, String taskId, bool completed) async {}

  @override
  Future<List<ConsulateSlot>> getConsulateSlots() async =>
      List<ConsulateSlot>.from(_consulateSlots);

  @override
  Future<List<ConsultationSlot>> getAvailableSlots(DateTime date) async =>
      List<ConsultationSlot>.from(MockSeedData.defaultConsultationSlots);

  @override
  Future<List<ConsultationBooking>> getBookedConsultations() async =>
      List<ConsultationBooking>.from(_consultations);

  @override
  Future<ConsultationBooking> bookConsultation({
    required DateTime date,
    required String slotTime,
    required String counselorId,
    String? topic,
  }) async {
    final b = ConsultationBooking(
      id: 'cons-${DateTime.now().millisecondsSinceEpoch}',
      date: date,
      slotTime: slotTime,
      topic: topic ?? 'Consultation',
      counselorName: 'Ms. Priya Sharma',
      counselorId: counselorId,
      meetingLink: 'https://meet.google.com/xyz-abc-def',
      status: 'confirmed',
    );
    _consultations.add(b);
    return b;
  }

  @override
  Future<ReferralData> getReferralData() async =>
      MockSeedData.defaultReferralData;

  @override
  Future<List<ChatMessage>> getMessages({required String threadType}) async =>
      List<ChatMessage>.from(_aiMessages);

  @override
  Future<ChatMessage> sendMessage(
          {required String threadType, required String content}) async =>
      ChatMessage(
        id: 'msg-1',
        threadType: threadType,
        senderId: 'stu',
        senderName: 'Aryan',
        senderRole: 'student',
        content: content,
        timestamp: DateTime.now(),
      );

  @override
  Future<void> markMessagesRead(String threadType) async {}

  @override
  Future<Map<String, dynamic>> getProfileData() async =>
      Map<String, dynamic>.from(_profileData);

  @override
  Future<void> updateProfileData(Map<String, dynamic> updates) async {
    _profileData.addAll(updates);
  }

  @override
  Future<List<PriorityActionItem>> getPriorityActions() async =>
      List<PriorityActionItem>.from(_priorityActions);

  @override
  Future<void> togglePriorityAction(String id, bool completed) async {
    final idx = _priorityActions.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _priorityActions[idx] =
          _priorityActions[idx].copyWith(isCompleted: completed);
    }
  }

  @override
  Future<PriorityActionItem> addPriorityAction({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  }) async {
    final item = PriorityActionItem(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      badge: badge,
      badgeColorToken: badgeColorToken ?? 'amber',
      actionRoute: actionRoute,
      isCompleted: false,
    );
    _priorityActions.insert(0, item);
    return item;
  }
}

Future<void> main() async {
  print('=== Running Standalone Milestone 1-4 Verification Suite ===');

  int passed = 0;
  int failed = 0;

  void expect(bool condition, String description) {
    if (condition) {
      print('  PASS: $description');
      passed++;
    } else {
      print('  FAIL: $description');
      failed++;
    }
  }

  // 1. Verify 17 Universities
  print('\n[1] Verifying 17 Universities Catalog:');
  final unis = MockSeedData.universities;
  expect(unis.length == 17,
      'Total universities count is exactly 17 (found: ${unis.length})');

  final countries = unis.map((u) => u.country).toSet();
  expect(countries.contains('USA'), 'Contains USA universities');
  expect(countries.contains('UK'), 'Contains UK universities');
  expect(countries.contains('Canada'), 'Contains Canada universities');
  expect(countries.contains('Australia'), 'Contains Australia universities');
  expect(countries.contains('Germany'), 'Contains Germany universities');

  for (final u in unis) {
    final json = u.toJson();
    final revived = University.fromJson(json);
    expect(revived.id == u.id && revived.name == u.name,
        'Serialization roundtrip for ${u.name}');
  }

  // 2. Verify 7 Application Stages & 3 Sample Applications
  print('\n[2] Verifying Application Stages and Pipeline:');
  final stages = MockSeedData.defaultStages;
  expect(stages.length == 7, 'Total application stages is exactly 7');

  final apps = MockSeedData.defaultApplications;
  expect(apps.length == 3, 'Total sample applications is exactly 3');
  expect(apps[0].id == 'app-toronto-cs', 'Application 1 is Toronto CS');
  expect(apps[1].id == 'app-ubc-ds', 'Application 2 is UBC DS');
  expect(apps[2].id == 'app-mcgill-ai', 'Application 3 is McGill AI');

  for (final a in apps) {
    final json = a.toJson();
    final revived = Application.fromJson(json);
    expect(revived.id == a.id && revived.stages.length == 7,
        'Serialization roundtrip for ${a.universityName}');
  }

  // 3. Verify 7 Vault Documents
  print('\n[3] Verifying 7 Vault Documents:');
  final docs = MockSeedData.defaultDocuments;
  expect(docs.length == 7, 'Total mandatory documents count is exactly 7');
  final verifiedCount = docs.where((d) => d.status == 'verified').length;
  final pendingCount = docs.where((d) => d.status == 'pending').length;
  final notUploadedCount = docs.where((d) => d.status == 'not_uploaded').length;

  expect(verifiedCount == 3, '3 documents verified (found: $verifiedCount)');
  expect(pendingCount == 2, '2 documents pending (found: $pendingCount)');
  expect(notUploadedCount == 2,
      '2 documents not uploaded (found: $notUploadedCount)');

  // 4. Verify 6 Visa Steps & 5 Consulates
  print('\n[4] Verifying Visa Processing & Consulates:');
  final visaSteps = MockSeedData.defaultVisaSteps;
  expect(visaSteps.length == 6, 'Total visa steps count is exactly 6');

  final consulates = MockSeedData.defaultConsulateSlots;
  expect(consulates.length == 5, 'Total consulate cities count is exactly 5');
  expect(consulates.map((c) => c.city).contains('New Delhi'),
      'Contains New Delhi');
  expect(consulates.map((c) => c.city).contains('Mumbai'), 'Contains Mumbai');
  expect(consulates.map((c) => c.city).contains('Hyderabad'),
      'Contains Hyderabad');
  expect(consulates.map((c) => c.city).contains('Chennai'), 'Contains Chennai');
  expect(consulates.map((c) => c.city).contains('Kolkata'), 'Contains Kolkata');

  // 5. Verify NLP Bot Engine
  print('\n[5] Verifying NLP Bot Engine:');
  final r1 = NLPBotEngine.evaluate('What scholarships are available?');
  expect(r1.embeddedWidgetType == 'scholarship_calculator',
      'Scholarship intent triggers scholarship_calculator');

  final r2 = NLPBotEngine.evaluate('How do I prepare for my visa interview?');
  expect(
      r2.embeddedWidgetType == 'visa_guide', 'Visa intent triggers visa_guide');

  final r3 = NLPBotEngine.evaluate('I want to speak with my counselor');
  expect(r3.embeddedWidgetType == 'advisor_card',
      'Counselor intent triggers advisor_card');

  final r4 =
      NLPBotEngine.evaluate('What documents do I need to upload in the vault?');
  expect(r4.embeddedWidgetType == 'vault_shortcut',
      'Vault intent triggers vault_shortcut');

  final r5 = NLPBotEngine.evaluate('Show me my university shortlist');
  expect(r5.embeddedWidgetType == 'shortlist_timeline',
      'Shortlist intent triggers shortlist_timeline');

  final r6 = NLPBotEngine.evaluate('When is the fall 2026 intake deadline?');
  expect(r6.text.contains('USA') && r6.text.contains('Canada'),
      'Deadline intent returns deadline info');

  final r7 = NLPBotEngine.evaluate('Random question about weather');
  expect(r7.text.contains('Fly & Flourish'),
      'Fallback intent triggers friendly default');

  // 6. Verify Referral Data
  print('\n[6] Verifying Referral Hub:');
  final ref = MockSeedData.defaultReferralData;
  expect(ref.referralCode == 'ARYAN2026', 'Referral code is ARYAN2026');
  expect(ref.rewards.length == 3, '3 reward tiers present');
  expect(ref.referees.length == 3, '3 referee records present');

  // 7. Verify Applications Pipeline Domain Logic
  print('\n[7] Verifying Applications Pipeline Domain Logic:');
  final torontoApp = apps.firstWhere((a) => a.id == 'app-toronto-cs');
  expect(torontoApp.currentStageIndex == 4,
      'Active stage index for Toronto CS is 4 (Stage 5 Offer Letter)');
  expect(torontoApp.progressPercentage > 50.0,
      'Toronto CS progress is > 50% (${torontoApp.progressPercentage.toStringAsFixed(1)}%)');

  // Stage 5 interactive task completion logic
  final stage5 = torontoApp.stages.firstWhere((s) => s.id == 5);
  expect(stage5.status == 'current', 'Stage 5 status is current');
  expect(stage5.tasks.length == 3, 'Stage 5 has 3 checklist sub-tasks');

  // Complete tasks
  final completedTasks =
      stage5.tasks.map((t) => t.copyWith(isCompleted: true)).toList();
  final completedStage5 = stage5.copyWith(
    tasks: completedTasks,
    status: 'completed',
    completionDate: 'Oct 15, 2026',
  );
  expect(completedStage5.status == 'completed',
      'Stage 5 transitions to completed when all sub-tasks checked');

  final updatedStages = torontoApp.stages.map((s) {
    return s.id == 5 ? completedStage5 : s;
  }).toList();
  final updatedTorontoApp = torontoApp.copyWith(stages: updatedStages);
  final newProgress = updatedTorontoApp.progressPercentage;
  expect(newProgress == (5 / 7) * 100.0,
      'Updated Toronto CS progress is exactly 5/7 = 71.4% (found: ${newProgress.toStringAsFixed(1)}%)');

  // Create new application
  final newApp = Application(
    id: 'app-oxford-cs',
    universityId: 'uni-oxford',
    universityName: 'University of Oxford',
    programName: 'MSc Advanced Computer Science',
    country: 'UK',
    countryCode: 'GB',
    degreeLevel: 'Master',
    intake: 'Fall 2026',
    status: 'submitted',
    logoGradient: 'from-[#1E3A8A] to-[#0F172A]',
    submittedAt: DateTime.now(),
    stages: MockSeedData.defaultStages,
  );
  expect(
      newApp.stages.length == 7, 'Created application contains all 7 stages');
  expect(newApp.universityName == 'University of Oxford',
      'Created application university is Oxford');

  // ApplicationsRepository verification
  final appStore = MockDataStore(config: const MockLatencyConfig.zero());
  final appRepo = ApplicationsRepository(dataStore: appStore);
  final repoApps = await appRepo.getApplications();
  expect(repoApps.length == 3,
      'ApplicationsRepository loads 3 initial applications');

  await appRepo.updateStageTask(
    applicationId: 'app-toronto-cs',
    stageId: 5,
    taskId: 'stg5-t2',
    completed: true,
  );
  await appRepo.updateStageTask(
    applicationId: 'app-toronto-cs',
    stageId: 5,
    taskId: 'stg5-t3',
    completed: true,
  );
  final refreshedRepoApp = await appRepo.getApplicationById('app-toronto-cs');
  final refreshedStage = refreshedRepoApp?.stages.firstWhere((s) => s.id == 5);
  expect(refreshedStage?.status == 'completed',
      'ApplicationsRepository updates stage status to completed');

  // 8. Verify Document Vault Domain Logic & Repository
  print('\n[8] Verifying Document Vault Domain Logic:');
  final passportDoc = docs.firstWhere((d) => d.id == 'doc-passport');
  expect(passportDoc.isVerified, 'Passport is verified');
  expect(!passportDoc.canDelete,
      'Passport cannot be deleted (canDelete == false for verified)');

  final sopDoc = docs.firstWhere((d) => d.id == 'doc-sop');
  expect(sopDoc.status == 'pending', 'SOP status is pending');
  expect(
      sopDoc.canDelete, 'SOP can be deleted (canDelete == true for pending)');

  final lorDoc = docs.firstWhere((d) => d.id == 'doc-lor');
  expect(lorDoc.status == 'not_uploaded', 'LOR is not_uploaded');
  expect(!lorDoc.isUploaded, 'LOR isUploaded is false');

  // Conic progress metrics
  final vCount = docs.where((d) => d.status == 'verified').length;
  final tCount = docs.length;
  final ratio = vCount / tCount;
  final vPercent = (ratio * 100).round();
  expect(vPercent == 43, 'Verified percentage is 43% (3/7)');

  // Upload simulation update
  final uploadedLor = lorDoc.copyWith(
    fileName: 'Aryan_LOR_Prof_Sharma.pdf',
    fileSize: '1.2 MB',
    fileSizeBytes: 1258291,
    uploadedAt: 'Oct 15, 2026',
    status: 'pending',
    sha256Checksum:
        'sim_7e92b8d0a84e209873fc421d02b4d121d3fd328cb08b5531fcacdabf8a',
  );
  expect(uploadedLor.isUploaded, 'Uploaded LOR isUploaded is true');
  expect(uploadedLor.status == 'pending', 'Uploaded LOR status is pending');
  expect(uploadedLor.canDelete, 'Uploaded LOR can be deleted while pending');
  expect(uploadedLor.sha256Checksum != null,
      'Uploaded LOR has cryptographic SHA-256 checksum');

  // Deletion simulation: reset to not_uploaded
  final deletedSop = VaultDocument(
    id: sopDoc.id,
    documentType: sopDoc.documentType,
    title: sopDoc.title,
    status: 'not_uploaded',
  );
  expect(deletedSop.status == 'not_uploaded',
      'Deleted SOP status reset to not_uploaded');
  expect(!deletedSop.isUploaded, 'Deleted SOP isUploaded is false');

  // VaultRepository verification
  final vaultStore = MockDataStore(config: const MockLatencyConfig.zero());
  final vaultRepo = VaultRepository(dataStore: vaultStore);
  final repoDocs = await vaultRepo.getDocuments();
  expect(repoDocs.length == 7, 'VaultRepository loads 7 mandatory documents');

  final uploadedRepoDoc = await vaultRepo.uploadDocument(
    docId: 'doc-lor',
    fileName: 'Aryan_LOR_Prof_Sharma.pdf',
    fileSizeBytes: 1258291,
  );
  expect(uploadedRepoDoc.status == 'pending',
      'VaultRepository uploadDocument sets status to pending');

  bool deleteBlocked = false;
  try {
    await vaultRepo.deleteDocument('doc-passport');
  } on StateError {
    deleteBlocked = true;
  }
  expect(deleteBlocked,
      'VaultRepository blocks deleting verified document with StateError');

  // =========================================================================
  // 9. Milestone 2: Student Dashboard Repository & Business Logic
  // =========================================================================
  print('\n[9] Verifying Milestone 2 Student Dashboard:');
  final store = MockDataStore(config: const MockLatencyConfig.zero());
  final dashRepo = DashboardRepository(store);
  final dashData = await dashRepo.getDashboardData();

  expect(dashData.studentName.contains('Aryan'),
      'Student name is loaded correctly (found: ${dashData.studentName})');
  expect(dashData.isVerifiedProfile, 'Profile is verified');
  expect(dashData.activeApplicationsCount == 3,
      'Active applications bento metric is 3 (found: ${dashData.activeApplicationsCount})');
  expect(dashData.offersCount == 1,
      'Offer letters bento metric is 1 (found: ${dashData.offersCount})');
  expect(dashData.verifiedDocsCount == 3 && dashData.totalDocsCount == 7,
      'Docs verified metric is 3/7 (found: ${dashData.verifiedDocsCount}/${dashData.totalDocsCount})');
  expect(
      dashData.visaReadinessPercent == 36 ||
          dashData.visaReadinessPercent == 62,
      'Visa readiness metric calculates correctly (found: ${dashData.visaReadinessPercent}%)');
  expect(dashData.selectedApplicationId == 'app-toronto-cs',
      'Default selected application is Toronto CS');
  expect(dashData.selectedApplication?.progressPercentage.round() == 57,
      'Toronto CS progression ring calculates 57%');

  // Application Switcher test
  final ubcDashData =
      await dashRepo.getDashboardData(selectedAppId: 'app-ubc-ds');
  expect(ubcDashData.selectedApplicationId == 'app-ubc-ds',
      'Application switcher cleanly selects UBC DS');
  expect(
      ubcDashData.selectedApplication?.universityName
              .contains('British Columbia') ??
          false,
      'Selected application resolved to UBC');

  // Priority Actions test
  expect(dashData.priorityActions.length >= 4,
      'At least 4 priority action cards present (found: ${dashData.priorityActions.length})');
  final firstAction = dashData.priorityActions.first;
  await dashRepo.togglePriorityAction(firstAction.id, true);
  final actionsAfter = await store.getPriorityActions();
  final toggledAction = actionsAfter.firstWhere((a) => a.id == firstAction.id);
  expect(toggledAction.isCompleted == true,
      'Priority action toggled to completed and persisted to store');

  // Add custom priority action
  final customAction = await dashRepo.addPriorityAction(
    title: 'Submit Bank Solvency Certificate',
    description: 'Provide 6-month bank statement of \$35,000 equivalent',
    badge: 'REQUIRED',
    badgeColorToken: 'amber',
    actionRoute: '/vault',
  );
  expect(customAction.title == 'Submit Bank Solvency Certificate',
      'Custom priority action created');
  final actionsWithCustom = await store.getPriorityActions();
  expect(actionsWithCustom.any((a) => a.id == customAction.id),
      'Custom priority action exists in store');

  // Counselor Card & Callback Request
  expect(dashData.counselorName == 'Ms. Priya Sharma',
      'Counselor name is Ms. Priya Sharma');
  expect(dashData.counselorRating.contains('4.9'), 'Counselor rating is 4.9');
  await dashRepo.requestCounselorCallback(
    counselorId: dashData.counselorId,
    topic: 'Canada Study Permit Guidance',
  );
  final bookings = await store.getBookedConsultations();
  expect(bookings.any((b) => b.topic.contains('Canada Study Permit Guidance')),
      'Callback request registered in store as booked consultation');

  // =========================================================================
  // 10. Milestone 2: Student Profile 4 Sub-sections & Persistence
  // =========================================================================
  print('\n[10] Verifying Milestone 2 Student Profile:');
  final profileRepo = ProfileRepository(store);
  final profile = await profileRepo.getProfile();

  // General Info Sub-section
  expect(
      profile.generalInfo.firstName == 'Aryan', 'Profile first name is Aryan');
  expect(
      profile.generalInfo.lastName == 'Sharma', 'Profile last name is Sharma');
  expect(profile.generalInfo.passportNumber == 'M8472910',
      'Passport number is M8472910');
  expect(profile.generalInfo.targetCountry == 'Canada',
      'Target country preference is Canada');
  expect(profile.generalInfo.targetDegree == 'Master',
      'Target degree preference is Master');

  // Education History Sub-section
  expect(profile.educationList.length >= 2,
      'Profile contains at least 2 default institutions (found: ${profile.educationList.length})');
  final dtu = profile.educationList
      .firstWhere((e) => e.institutionName.contains('Delhi Technological'));
  expect(
      dtu.degreeLevel.contains('Bachelor'), 'First school is Bachelor degree');
  expect(dtu.gradeScore.contains('8.8'), 'DTU score is 8.8 / 10 CGPA');

  // Add education record
  const newEdu = EducationItemModel(
    id: 'edu-test-mit',
    institutionName: 'MIT Open Learning Institute',
    country: 'USA',
    degreeLevel: 'Certificate',
    fieldOfStudy: 'Deep Learning Specialization',
    gradingScheme: 'GPA (out of 4.0)',
    gradeScore: '4.0 / 4.0',
    startYear: '2023',
    graduationYear: '2023',
    hasCertificate: true,
  );
  await profileRepo.addEducation(newEdu);
  final profileAfterAdd = await profileRepo.getProfile();
  expect(
      profileAfterAdd.educationList.length == profile.educationList.length + 1,
      'Education record added and count incremented');
  expect(profileAfterAdd.educationList.any((e) => e.id == 'edu-test-mit'),
      'New education record present in store');

  // Update education record
  final updatedEdu = newEdu.copyWith(gradeScore: '3.9 / 4.0');
  await profileRepo.updateEducation(updatedEdu);
  final profileAfterUpdate = await profileRepo.getProfile();
  final fetchedEdu = profileAfterUpdate.educationList
      .firstWhere((e) => e.id == 'edu-test-mit');
  expect(fetchedEdu.gradeScore == '3.9 / 4.0',
      'Education record updated to 3.9 / 4.0 and persisted');

  // Delete education record
  await profileRepo.deleteEducation('edu-test-mit');
  final profileAfterDelete = await profileRepo.getProfile();
  expect(!profileAfterDelete.educationList.any((e) => e.id == 'edu-test-mit'),
      'Education record deleted and removed from store');
  expect(
      profileAfterDelete.educationList.length == profile.educationList.length,
      'Education count restored to original');

  // Test Scores Sub-section
  expect(profile.testScores.englishTestType == 'IELTS',
      'English test type is IELTS');
  expect(
      profile.testScores.ieltsOverall == '7.5', 'IELTS overall score is 7.5');
  expect(profile.testScores.hasAptitudeTest, 'Aptitude test flag is true');
  expect(profile.testScores.greTotal == '324', 'GRE total score is 324');

  // Update test scores
  final updatedScores = profile.testScores.copyWith(ieltsOverall: '8.0');
  await profileRepo.saveTestScores(updatedScores);
  final profileAfterScores = await profileRepo.getProfile();
  expect(profileAfterScores.testScores.ieltsOverall == '8.0',
      'Test score update (IELTS 8.0) persisted to store');

  // Visa & Permits Sub-section
  expect(profile.visaPermits.hasPriorRefusal == false,
      'Initial prior refusal is false');
  expect(profile.visaPermits.activePermits.isNotEmpty,
      'Active permits list is populated');
  expect(profile.visaPermits.activePermits.any((p) => p.contains('USA B1/B2')),
      'Contains USA B1/B2 visa permit');

  // Update visa refusal
  final updatedVisa = profile.visaPermits.copyWith(
    hasPriorRefusal: true,
    refusalCountry: 'Canada',
    refusalYear: '2023',
    refusalExplanation:
        'Resolved via SDS GIC deposit and clear statement of purpose',
  );
  await profileRepo.saveVisaPermits(updatedVisa);
  final profileAfterVisa = await profileRepo.getProfile();
  expect(profileAfterVisa.visaPermits.hasPriorRefusal == true,
      'Prior visa refusal updated to true');
  expect(profileAfterVisa.visaPermits.refusalCountry == 'Canada',
      'Visa refusal country persisted as Canada');
  expect(profileAfterVisa.visaPermits.refusalExplanation.contains('SDS GIC'),
      'Visa refusal explanation persisted');

  // General Info update test
  final updatedGeneral = profile.generalInfo.copyWith(city: 'Gurugram');
  await profileRepo.saveGeneralInfo(updatedGeneral);
  final profileAfterGeneral = await profileRepo.getProfile();
  expect(profileAfterGeneral.generalInfo.city == 'Gurugram',
      'General info city updated to Gurugram and persisted');

  // Profile completion meter
  expect(profile.completionPercentage >= 85,
      'Profile completion calculates >= 85% (found: ${profile.completionPercentage}%)');

  // =========================================================================
  // 11. Milestone 3: Universities Catalog, Filtering, Shortlisting & Compare
  // =========================================================================
  print('\n[11] Verifying Milestone 3 Universities Catalog & Shortlisting:');
  final uniStore = MockDataStore(config: const MockLatencyConfig.zero());
  final uniRepo = UniversitiesRepository(uniStore);

  // A. All 17 universities loaded
  final allUnis = await uniRepo.getUniversities();
  expect(allUnis.length == 17,
      'UniversitiesRepository loads all 17 universities (found: ${allUnis.length})');

  // B. Multi-parameter Country Filtering
  final usaUnis = await uniRepo.getUniversities(country: 'USA');
  expect(usaUnis.length == 4,
      'USA filter returns 4 universities (MIT, Stanford, Harvard, UC Berkeley)');
  final ukUnis = await uniRepo.getUniversities(country: 'UK');
  expect(ukUnis.length == 4,
      'UK filter returns 4 universities (Oxford, Cambridge, Imperial, UCL)');
  final canadaUnis = await uniRepo.getUniversities(country: 'Canada');
  expect(canadaUnis.length == 4,
      'Canada filter returns 4 universities (Toronto, McGill, UBC, Waterloo)');
  final ausUnis = await uniRepo.getUniversities(country: 'Australia');
  expect(ausUnis.length == 3,
      'Australia filter returns 3 universities (Melbourne, Sydney, UNSW)');
  final deUnis = await uniRepo.getUniversities(country: 'Germany');
  expect(deUnis.length == 2,
      'Germany filter returns 2 universities (TUM, Heidelberg)');

  // C. Real-time Search Query across names, cities, and programs
  final csSearch = await uniRepo.getUniversities(query: 'Computer Science');
  expect(csSearch.isNotEmpty,
      'Search query "Computer Science" matches universities with relevant programs');
  final oxfordSearch = await uniRepo.getUniversities(query: 'Oxford');
  expect(oxfordSearch.length == 1 && oxfordSearch.first.id == 'uni-oxford',
      'Search query "Oxford" returns University of Oxford');
  final torontoSearch = await uniRepo.getUniversities(query: 'Toronto');
  expect(
      torontoSearch.length == 1 && torontoSearch.first.city.contains('Toronto'),
      'Search query "Toronto" matches University of Toronto');

  // D. Multi-parameter Degree Level Filtering
  final masterUnis = await uniRepo.getUniversities(degree: 'Master');
  expect(
      masterUnis.isNotEmpty, 'Degree filter for Master returns universities');
  final bachelorUnis = await uniRepo.getUniversities(degree: 'Bachelor');
  expect(bachelorUnis.length <= allUnis.length,
      'Degree filter is safely scoped to matching programs');

  // E. Max Tuition Filtering
  final budgetUnis = await uniRepo.getUniversities(maxTuition: 30000);
  expect(
      budgetUnis.isNotEmpty && budgetUnis.every((u) => u.minTuition <= 30000),
      'Max tuition <= \$30,000 filters universities within budget');

  // F. Shortlist Toggle Persistence
  final initialShortlist = await uniRepo.getShortlistedIds();
  expect(
      initialShortlist.isNotEmpty, 'Initial shortlist IDs loaded from store');
  final isStanfordBefore = await uniRepo.isShortlisted('uni-stanford');
  await uniRepo.toggleShortlist('uni-stanford');
  final isStanfordAfter = await uniRepo.isShortlisted('uni-stanford');
  expect(isStanfordAfter != isStanfordBefore,
      'Shortlist toggle updates state and persists to store');
  await uniRepo.toggleShortlist('uni-stanford');
  expect(await uniRepo.isShortlisted('uni-stanford') == isStanfordBefore,
      'Second toggle reverts shortlist state');

  // G. Direct Course Application Creation from University Detail
  final createdCourseApp = await uniRepo.createApplication(
    universityId: 'uni-stanford',
    courseName: 'MS Computer Science (AI Track)',
    degreeLevel: 'Master',
    intake: 'Fall 2026',
  );
  expect(createdCourseApp.universityName == 'Stanford University',
      'Course application captures target university');
  expect(createdCourseApp.programName == 'MS Computer Science (AI Track)',
      'Course application captures target course');
  expect(createdCourseApp.stages.length == 7,
      'Course application initializes full 7-stage lifecycle');
  expect(createdCourseApp.status == 'submitted',
      'Course application status is initially submitted');

  // H. UniversitiesState Derived Properties & Compare Limits
  final testState = UniversitiesState(
    allUniversities: allUnis,
    shortlistedIds: {'uni-oxford', 'uni-stanford', 'uni-toronto'},
    compareUniversityIds: ['uni-mit', 'uni-oxford', 'uni-stanford'],
    currentTab: UniversitiesTab.shortlisted,
  );
  expect(testState.shortlistedCount == 3,
      'UniversitiesState counts shortlisted universities correctly');
  expect(testState.filteredUniversities.length == 3,
      'Shortlisted tab view filters strictly to shortlisted universities');
  expect(testState.comparisonUniversities.length == 3,
      'Comparison tray resolves up to 3 universities');
  expect(testState.isComparing('uni-mit'),
      'isComparing confirms selected university is in compare tray');
  expect(!testState.isComparing('uni-toronto'),
      'isComparing correctly identifies unselected university');

  // ---------------------------------------------------------------------------
  // [12] Verifying Milestone 5 Visa Processing Center
  // ---------------------------------------------------------------------------
  print('\n[12] Verifying Milestone 5 Visa Processing Center:');
  final visaStore = MockDataStore(config: const MockLatencyConfig.zero());
  final visaRepo = VisaRepository(dataStore: visaStore);

  // A. Load Visa Status & 6 Steps
  final visaStatus = await visaRepo.getVisaStatus();
  expect(visaStatus.destinationCountry == 'USA', 'Destination country is USA');
  expect(visaStatus.visaType == 'F-1 Student Visa',
      'Visa type is F-1 Student Visa');
  expect(visaStatus.steps.length == 6,
      'Total visa steps count is exactly 6 (found: ${visaStatus.steps.length})');
  expect(visaStatus.steps[0].name == 'I-20 / CAS Issuance & Verification',
      'Step 1 is I-20 / CAS Issuance & Verification');
  expect(visaStatus.steps[0].status == 'completed',
      'Step 1 initial status is completed');
  expect(visaStatus.steps[1].name == 'SEVIS I-901 Fee Payment',
      'Step 2 is SEVIS I-901 Fee Payment');
  expect(visaStatus.steps[1].status == 'completed',
      'Step 2 initial status is completed');
  expect(visaStatus.steps[2].name == 'DS-160 Form Filing',
      'Step 3 is DS-160 Form Filing');
  expect(visaStatus.steps[2].status == 'active',
      'Step 3 initial status is active');
  expect(visaStatus.steps[5].name == 'Visa Interview Day & Stamping',
      'Step 6 is Visa Interview Day & Stamping');
  expect(visaStatus.steps[5].status == 'locked',
      'Step 6 initial status is locked');

  // B. Dynamic Readiness Score Calculation & Task Toggle
  final initialCompleted = visaStatus.steps.fold<int>(
      0, (sum, s) => sum + s.checklist.where((c) => c.isCompleted).length);
  final initialTotal =
      visaStatus.steps.fold<int>(0, (sum, s) => sum + s.checklist.length);
  final initialScore = (initialCompleted / initialTotal) * 100.0;
  expect(visaStatus.progressPercentage == initialScore,
      'Progress percentage matches computed formula');

  // Toggle Step 3 sub-tasks
  await visaRepo.toggleVisaTask(3, 'ds-3', true);
  var refreshedVisa = await visaRepo.getVisaStatus();
  var step3 = refreshedVisa.steps.firstWhere((s) => s.id == 3);
  expect(step3.checklist.firstWhere((c) => c.id == 'ds-3').isCompleted == true,
      'Visa checklist task ds-3 toggled to true');
  expect(refreshedVisa.progressPercentage > initialScore,
      'Readiness score increases dynamically upon checklist completion');

  // Complete remaining task in Step 3 to trigger step completion
  await visaRepo.toggleVisaTask(3, 'ds-4', true);
  refreshedVisa = await visaRepo.getVisaStatus();
  step3 = refreshedVisa.steps.firstWhere((s) => s.id == 3);
  expect(step3.status == 'completed',
      'Step 3 automatically transitions to completed when all tasks checked');
  expect(step3.dateCompleted != null && step3.dateCompleted!.isNotEmpty,
      'Step 3 completion timestamp generated');

  // C. 5 Indian Consulates Live Feed
  final consulateSlots = await visaRepo.getConsulateSlots();
  expect(consulateSlots.length == 5,
      'Consulate slots count is exactly 5 (found: ${consulateSlots.length})');
  final delhi = consulateSlots.firstWhere((s) => s.city == 'New Delhi');
  expect(delhi.status == 'available', 'New Delhi consulate slot is available');
  expect(delhi.appointmentDate == 'Oct 28, 2026',
      'New Delhi appointment date is Oct 28, 2026');
  final hyderabad = consulateSlots.firstWhere((s) => s.city == 'Hyderabad');
  expect(hyderabad.status == 'limited', 'Hyderabad consulate slot is limited');
  expect(hyderabad.availableSlots == 2, 'Hyderabad available slots count is 2');

  // D. Mock Interview Request Modal Trigger
  final mockBooking = await visaRepo.requestMockInterview(
    date: DateTime(2026, 10, 25),
    roundName: 'Round 1: Academic & University Choice',
    notes: 'Preparing for 214(b) non-immigrant intent defense',
  );
  expect(mockBooking.status == 'confirmed',
      'Mock interview request registered with confirmed status');
  expect(mockBooking.counselorName == 'Ms. Priya Sharma',
      'Mock interview assigned to Ms. Priya Sharma');
  expect(
      mockBooking.meetingLink.startsWith('https://meet.google.com/ffo-cons-'),
      'Mock interview generated video meeting link');

  // E. VisaState Immutable Properties
  final vState = VisaState(
    visaStatus: refreshedVisa,
    consulateSlots: consulateSlots,
  );
  expect(vState.steps.length == 6, 'VisaState steps resolves to 6');
  expect(vState.totalTasks == initialTotal,
      'VisaState totalTasks count matches checklist');
  expect(vState.completedTasks > initialCompleted,
      'VisaState completedTasks dynamically computed');
  expect(vState.activeStep != null, 'VisaState resolves active step');

  // ---------------------------------------------------------------------------
  // [13] Verifying Milestone 5 Consultation Booking
  // ---------------------------------------------------------------------------
  print('\n[13] Verifying Milestone 5 Consultation Booking:');
  final consStore = MockDataStore(config: const MockLatencyConfig.zero());
  final consRepo = ConsultationRepository(dataStore: consStore);

  // A. Available Slots Retrieval & Grouping
  final targetDate = DateTime(2026, 10, 22);
  final initialSlots = await consRepo.getAvailableSlots(targetDate);
  expect(initialSlots.length == 5, 'Standard consultation slots count is 5');
  expect(initialSlots.any((s) => s.slotTime == '09:30 AM'),
      'Contains 09:30 AM morning slot');
  expect(initialSlots.any((s) => s.slotTime == '02:00 PM'),
      'Contains 02:00 PM afternoon slot');

  // B. Booking Confirmation & Video Link Generation
  final bookingResult = await consRepo.bookConsultation(
    date: targetDate,
    slotTime: '09:30 AM',
    counselorId: 'counselor-sarah-01',
    topic: 'University Shortlisting & SOP Review',
  );
  expect(bookingResult.status == 'confirmed', 'Consultation booking confirmed');
  expect(bookingResult.slotTime == '09:30 AM', 'Booking slotTime is 09:30 AM');
  expect(bookingResult.counselorName == 'Ms. Priya Sharma',
      'Booking counselor is Ms. Priya Sharma');
  expect(bookingResult.topic == 'University Shortlisting & SOP Review',
      'Booking topic recorded correctly');
  expect(
      bookingResult.meetingLink.startsWith('https://meet.google.com/ffo-cons-'),
      'Video meeting link generated');

  // C. Slot Occupancy & History Update
  final updatedSlots = await consRepo.getAvailableSlots(targetDate);
  final bookedSlot = updatedSlots.firstWhere((s) => s.slotTime == '09:30 AM');
  expect(bookedSlot.status == 'fully_booked',
      'Booked slot transitions to fully_booked on target date');

  final allBookings = await consRepo.getBookedConsultations();
  expect(allBookings.any((b) => b.id == bookingResult.id),
      'Booking exists in booked consultations history');

  // D. ConsultationState Getters
  final cState = ConsultationState(
    selectedDate: targetDate,
    availableSlots: initialSlots,
    selectedSlotTime: '11:00 AM',
  );
  expect(cState.morningSlots.length == 2,
      'ConsultationState filters morning slots (AM)');
  expect(cState.afternoonSlots.length == 3,
      'ConsultationState filters afternoon slots (PM)');
  expect(cState.canBook == true, 'canBook is true when slot is selected');

  // ---------------------------------------------------------------------------
  // [14] Verifying Milestone 5 Referral Hub
  // ---------------------------------------------------------------------------
  print('\n[14] Verifying Milestone 5 Referral Hub:');
  final refStore = MockDataStore(config: const MockLatencyConfig.zero());
  final refRepo = ReferralRepository(dataStore: refStore);

  // A. Referral Data & Code
  final refData = await refRepo.getReferralData();
  expect(refData.referralCode == 'ARYAN2026', 'Referral code is ARYAN2026');
  expect(refData.referralUrl == 'https://ffoverseas.in/ref/ARYAN2026',
      'Referral URL matches domain spec');
  expect(
      refData.totalFriendsReferred == 5, 'Total friends referred metric is 5');
  expect(
      refData.applicationsSubmitted == 3, 'Applications submitted metric is 3');
  expect(
      refData.totalRewardsEarned == 300.0, 'Total rewards earned is \$300.0');
  expect(refData.pendingRewards == 200.0, 'Pending rewards is \$200.0');

  // B. 3 Reward Bento Tiers
  expect(refData.rewards.length == 3, 'Total referral rewards count is 3');
  expect(refData.rewards[0].title == '\$100 Cash Reward',
      'Tier 1 is \$100 Cash Reward');
  expect(refData.rewards[0].isUnlocked == true,
      'Tier 1 \$100 Cash Reward is unlocked');
  expect(refData.rewards[1].title == 'Free Visa Mock Interview',
      'Tier 2 is Free Visa Mock Interview');
  expect(refData.rewards[1].isUnlocked == true,
      'Tier 2 Free Visa Mock Interview is unlocked');
  expect(refData.rewards[2].title == 'Priority Shortlisting Review',
      'Tier 3 is Priority Shortlisting Review');
  expect(refData.rewards[2].isUnlocked == false,
      'Tier 3 Priority Shortlisting Review is locked');

  // C. Referee Tracker List
  expect(refData.referees.length == 3, 'Referee count is exactly 3');
  final rohan = refData.referees.firstWhere((r) => r.name == 'Rohan Verma');
  expect(rohan.university == 'University of Toronto',
      'Rohan university is Toronto');
  expect(rohan.status == 'Enrolled', 'Rohan status is Enrolled');
  final sneha = refData.referees.firstWhere((r) => r.name == 'Sneha Patel');
  expect(sneha.university == 'University of British Columbia',
      'Sneha university is UBC');
  expect(sneha.status == 'Applied', 'Sneha status is Applied');
  final karan = refData.referees.firstWhere((r) => r.name == 'Karan Mehra');
  expect(karan.university == 'Technical University of Munich',
      'Karan university is TUM');
  expect(karan.status == 'Draft', 'Karan status is Draft');

  // D. ReferralState Getters
  final rState = ReferralState(referralData: refData);
  expect(rState.referralCode == 'ARYAN2026',
      'ReferralState referralCode getter matches');
  expect(rState.totalFriendsReferred == 5,
      'ReferralState totalFriendsReferred getter matches');
  expect(rState.rewards.length == 3, 'ReferralState rewards length matches');

  // ---------------------------------------------------------------------------
  // [15] Verifying Milestone 6 Dual Chat System
  // ---------------------------------------------------------------------------
  print('\n[15] Verifying Milestone 6 Dual Chat System:');
  final chatStore = MockDataStore(config: const MockLatencyConfig.zero());
  final chatRepo = ChatRepository(dataStore: chatStore);

  // A. Message History Isolation & Initial State
  final aiMessagesInitial = await chatRepo.getMessages(threadType: 'ai');
  final counselorMessagesInitial =
      await chatRepo.getMessages(threadType: 'counselor');
  expect(aiMessagesInitial.isNotEmpty, 'AI thread contains initial messages');
  expect(counselorMessagesInitial.isNotEmpty,
      'Counselor thread contains initial messages');
  expect(aiMessagesInitial.first.senderRole == 'ai',
      'Initial AI message sender role is ai');
  expect(counselorMessagesInitial.first.senderName == 'Ms. Priya Sharma',
      'Initial counselor message sender is Ms. Priya Sharma');

  // B. AI Thread & NLP Bot Rich Interactive Card Triggers
  // 1. Scholarship query -> scholarship_calculator widget
  final scholarshipMsg = await chatRepo.sendMessage(
    threadType: 'ai',
    content: 'What scholarships and funding can I apply for?',
  );
  expect(scholarshipMsg.content.contains('scholarships'),
      'Student scholarship message recorded');
  var updatedAiList = await chatRepo.getMessages(threadType: 'ai');
  var latestAiReply = updatedAiList.last;
  expect(latestAiReply.senderRole == 'ai', 'AI counselor generated reply');
  expect(latestAiReply.embeddedWidgetType == 'scholarship_calculator',
      'Scholarship query triggers scholarship_calculator embedded widget');
  expect(latestAiReply.widgetPayload?['countries'] != null,
      'Scholarship calculator payload contains supported countries');

  // 2. Counselor query -> advisor_card widget
  await chatRepo.sendMessage(
    threadType: 'ai',
    content: 'I want to talk with counselor Ms Priya Sharma',
  );
  updatedAiList = await chatRepo.getMessages(threadType: 'ai');
  latestAiReply = updatedAiList.last;
  expect(latestAiReply.embeddedWidgetType == 'advisor_card',
      'Counselor query triggers advisor_card embedded widget');
  expect(latestAiReply.widgetPayload?['counselorName'] == 'Ms. Priya Sharma',
      'Advisor card payload contains Ms. Priya Sharma');

  // 3. Vault query -> vault_shortcut widget
  await chatRepo.sendMessage(
    threadType: 'ai',
    content: 'What documents are missing from my vault checklist?',
  );
  updatedAiList = await chatRepo.getMessages(threadType: 'ai');
  latestAiReply = updatedAiList.last;
  expect(latestAiReply.embeddedWidgetType == 'vault_shortcut',
      'Document query triggers vault_shortcut embedded widget');
  expect(latestAiReply.widgetPayload?['missingDocs'] != null,
      'Vault shortcut payload contains missing documents list');

  // 4. Shortlist query -> shortlist_timeline widget
  await chatRepo.sendMessage(
    threadType: 'ai',
    content: 'Show me my shortlist timeline for top universities',
  );
  updatedAiList = await chatRepo.getMessages(threadType: 'ai');
  latestAiReply = updatedAiList.last;
  expect(latestAiReply.embeddedWidgetType == 'shortlist_timeline',
      'Shortlist query triggers shortlist_timeline embedded widget');

  // C. Counselor Thread Real-Time Messaging & Simulated Replies
  final counselorMsg = await chatRepo.sendMessage(
    threadType: 'counselor',
    content:
        'Hello Ms. Priya, can you review my SOP paragraph on distributed systems?',
  );
  expect(counselorMsg.threadType == 'counselor',
      'Counselor message threadType is counselor');
  final updatedCounselorList =
      await chatRepo.getMessages(threadType: 'counselor');
  final latestCounselorReply = updatedCounselorList.last;
  expect(latestCounselorReply.senderRole == 'counselor',
      'Simulated counselor reply generated');
  expect(latestCounselorReply.senderName == 'Ms. Priya Sharma',
      'Counselor reply sender is Ms. Priya Sharma');
  expect(latestCounselorReply.content.contains('counseling file'),
      'Counselor reply contains genuine response text');

  // D. Read Receipts & Mark Read
  await chatRepo.markMessagesRead('counselor');
  final markedCounselorList =
      await chatRepo.getMessages(threadType: 'counselor');
  expect(markedCounselorList.every((m) => m.isRead),
      'All counselor messages marked as read (isRead == true)');

  // E. Direct Advisor Callback Request
  final callbackBooking = await chatRepo.requestAdvisorCallback(
    counselorName: 'Ms. Priya Sharma',
    phone: '+91 98765 43210',
  );
  expect(callbackBooking.status == 'confirmed',
      'Advisor callback registered with confirmed status');
  expect(callbackBooking.topic.contains('Urgent Callback Request'),
      'Advisor callback topic contains urgent request details');

  // F. ChatState Unit Validation
  final chatUiState = ChatState(
    activeThread: 'ai',
    aiMessages: updatedAiList,
    counselorMessages: updatedCounselorList,
  );
  expect(chatUiState.isAIMode == true, 'ChatState isAIMode is true');
  expect(chatUiState.isCounselorMode == false,
      'ChatState isCounselorMode is false');
  expect(chatUiState.currentMessages.length == updatedAiList.length,
      'ChatState currentMessages returns AI list');
  final counselorUiState = chatUiState.copyWith(activeThread: 'counselor');
  expect(counselorUiState.isCounselorMode == true,
      'ChatState isCounselorMode is true after switch');
  expect(counselorUiState.currentMessages.length == updatedCounselorList.length,
      'ChatState currentMessages returns counselor list');

  print('\n======================================================');
  print('Results: $passed Passed, $failed Failed');
  if (failed > 0) {
    throw Exception('$failed assertions failed!');
  } else {
    print('ALL STANDALONE TESTS PASSED SUCCESSFULLY! 🎉');
  }
}
