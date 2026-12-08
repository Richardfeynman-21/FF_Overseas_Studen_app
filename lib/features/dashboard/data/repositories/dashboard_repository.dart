import '../../../../core/models/models.dart';
import '../../../../core/storage/i_mock_data_store.dart';

import '../../domain/repositories/i_dashboard_repository.dart';

/// Concrete implementation of [IDashboardRepository] wired to [IMockDataStore].
class DashboardRepository implements IDashboardRepository {
  final IMockDataStore _store;

  DashboardRepository(this._store);

  @override
  Future<DashboardData> getDashboardData({String? selectedAppId}) async {
    final apps = await _store.getApplications();
    final docs = await _store.getDocuments();
    final actions = await _store.getPriorityActions();
    final profile = await _store.getProfileData();
    final visa = await _store.getVisaStatus();

    final studentName =
        profile['firstName'] != null && profile['lastName'] != null
            ? '${profile['firstName']} ${profile['lastName']}'
            : (profile['name'] as String? ?? 'Aryan Sharma');

    final activeAppsCount = apps.where((a) => a.status != 'rejected').length;

    // Offers: applications with status 'offered' or stage 5 ('Offer Letter') completed/active
    final offersCount = apps.where((a) {
      if (a.status == 'offered' || a.status == 'accepted') return true;
      return a.stages.any((s) =>
          s.id == 5 && (s.status == 'completed' || s.status == 'current'));
    }).length;

    final verifiedCount = docs.where((d) => d.status == 'verified').length;
    final totalDocs = docs.isNotEmpty ? docs.length : 7;

    // Calculate visa readiness from checklist items
    int totalVisaTasks = 0;
    int completedVisaTasks = 0;
    for (final step in visa.steps) {
      for (final item in step.checklist) {
        totalVisaTasks++;
        if (item.isCompleted) completedVisaTasks++;
      }
    }
    // Dynamic visa readiness based on checklist completion from the 62% baseline
    final int visaReadiness = totalVisaTasks > 0
        ? (62 + ((completedVisaTasks - 8) * 3)).clamp(0, 100)
        : 62;

    final resolvedSelectedId =
        selectedAppId != null && apps.any((a) => a.id == selectedAppId)
            ? selectedAppId
            : (apps.isNotEmpty ? apps.first.id : '');

    return DashboardData(
      studentName: studentName,
      isVerifiedProfile: true,
      applications: apps,
      selectedApplicationId: resolvedSelectedId,
      documents: docs,
      priorityActions: actions,
      activeApplicationsCount: activeAppsCount,
      offersCount: offersCount,
      verifiedDocsCount: verifiedCount,
      totalDocsCount: totalDocs,
      visaReadinessPercent: visaReadiness,
      counselorName: profile['counselorName'] as String? ?? 'Ms. Priya Sharma',
      counselorTitle: 'Senior Admissions Lead · Canada & USA',
      counselorRating: '★ 4.9',
      counselorExperience: '12 yrs exp · 850+ students placed',
      counselorId: profile['counselorId'] as String? ?? 'counselor-sarah-01',
    );
  }

  @override
  Future<void> togglePriorityAction(String actionId, bool completed) async {
    await _store.togglePriorityAction(actionId, completed);
  }

  @override
  Future<PriorityActionItem> addPriorityAction({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  }) async {
    return await _store.addPriorityAction(
      title: title,
      description: description,
      badge: badge,
      badgeColorToken: badgeColorToken,
      actionRoute: actionRoute,
    );
  }

  @override
  Future<void> requestCounselorCallback({
    required String counselorId,
    required String topic,
  }) async {
    await _store.bookConsultation(
      date: DateTime.now().add(const Duration(hours: 2)),
      slotTime: 'Callback Request',
      counselorId: counselorId,
      topic: 'Urgent Callback: $topic',
    );
  }
}
