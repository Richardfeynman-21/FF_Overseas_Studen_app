import '../../../../core/models/models.dart';

/// Data bundle for Student Dashboard
class DashboardData {
  final String studentName;
  final bool isVerifiedProfile;
  final List<Application> applications;
  final String selectedApplicationId;
  final List<VaultDocument> documents;
  final List<PriorityActionItem> priorityActions;
  final int activeApplicationsCount;
  final int offersCount;
  final int verifiedDocsCount;
  final int totalDocsCount;
  final int visaReadinessPercent;
  final String counselorName;
  final String counselorTitle;
  final String counselorRating;
  final String counselorExperience;
  final String counselorId;

  const DashboardData({
    required this.studentName,
    required this.isVerifiedProfile,
    required this.applications,
    required this.selectedApplicationId,
    required this.documents,
    required this.priorityActions,
    required this.activeApplicationsCount,
    required this.offersCount,
    required this.verifiedDocsCount,
    required this.totalDocsCount,
    required this.visaReadinessPercent,
    required this.counselorName,
    required this.counselorTitle,
    required this.counselorRating,
    required this.counselorExperience,
    required this.counselorId,
  });

  Application? get selectedApplication {
    for (final app in applications) {
      if (app.id == selectedApplicationId) return app;
    }
    return applications.isNotEmpty ? applications.first : null;
  }
}

/// Abstract repository interface for Student Dashboard
abstract class IDashboardRepository {
  Future<DashboardData> getDashboardData({String? selectedAppId});
  Future<void> togglePriorityAction(String actionId, bool completed);
  Future<PriorityActionItem> addPriorityAction({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  });
  Future<void> requestCounselorCallback({
    required String counselorId,
    required String topic,
  });
}
