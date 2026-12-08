import '../models/models.dart';

/// Abstract contract for offline mock storage and student portal persistence.
abstract class IMockDataStore {
  Future<void> init();
  Future<void> resetToDefaults();
  Future<void> resetToSeedData();

  // Universities
  Future<List<University>> getUniversities({
    String? country,
    String? query,
    String? degree,
    String? intake,
    double? maxTuition,
    String? sortBy,
  });
  Future<University?> getUniversityById(String id);
  Future<List<Course>> getCoursesByUniversity(String universityId);
  Future<void> toggleShortlist(String universityId);
  Future<List<String>> getShortlistedIds();
  Future<bool> isShortlisted(String universityId);

  // Applications
  Future<List<Application>> getApplications();
  Future<Application?> getApplicationById(String id);
  Future<void> updateStageTask(
      String applicationId, int stageId, String taskId, bool completed);
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  });

  // Document Vault
  Future<List<VaultDocument>> getDocuments();
  Future<VaultDocument> uploadDocument({
    required String docId,
    required String fileName,
    required int fileSizeBytes,
    String? mimeType,
  });
  Future<void> deleteDocument(String docId);
  Future<void> verifyDocument(String docId);

  // Visa
  Future<VisaStatusModel> getVisaStatus();
  Future<List<VisaStep>> getVisaSteps();
  Future<void> toggleVisaTask(int stepId, String taskId, bool completed);
  Future<List<ConsulateSlot>> getConsulateSlots();

  // Consultations & Referrals
  Future<List<ConsultationSlot>> getAvailableSlots(DateTime date);
  Future<List<ConsultationBooking>> getBookedConsultations();
  Future<ConsultationBooking> bookConsultation({
    required DateTime date,
    required String slotTime,
    required String counselorId,
    String? topic,
  });
  Future<ReferralData> getReferralData();

  // Chat
  Future<List<ChatMessage>> getMessages({required String threadType});
  Future<ChatMessage> sendMessage(
      {required String threadType, required String content});
  Future<void> markMessagesRead(String threadType);

  // Profile & Priority Actions
  Future<Map<String, dynamic>> getProfileData();
  Future<void> updateProfileData(Map<String, dynamic> updates);
  Future<List<PriorityActionItem>> getPriorityActions();
  Future<void> togglePriorityAction(String id, bool completed);
  Future<PriorityActionItem> addPriorityAction({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  });
}
