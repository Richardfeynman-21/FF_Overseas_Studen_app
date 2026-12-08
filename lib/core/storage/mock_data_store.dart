import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'mock_seed_data.dart';
import 'nlp_bot_engine.dart';
import 'i_mock_data_store.dart';
export 'i_mock_data_store.dart';

/// Configuration for simulated network latency across MockDataStore operations.
class MockLatencyConfig {
  final Duration baseDuration;
  final Duration jitter;
  final bool isEnabled;

  const MockLatencyConfig({
    this.baseDuration = const Duration(milliseconds: 250),
    this.jitter = const Duration(milliseconds: 50),
    this.isEnabled = true,
  });

  /// Zero latency preset for automated testing suites.
  const MockLatencyConfig.zero()
      : baseDuration = Duration.zero,
        jitter = Duration.zero,
        isEnabled = false;
}

/// Standalone, in-memory + SharedPreferences write-through implementation of [IMockDataStore].
class MockDataStore implements IMockDataStore {
  final SharedPreferences? _prefs;
  final MockLatencyConfig config;

  // Storage Key Namespaces
  static const String keyShortlistedIds = 'ff_mock_store_shortlisted_ids';
  static const String keyApplications = 'ff_mock_store_applications';
  static const String keyDocuments = 'ff_mock_store_documents';
  static const String keyVisaSteps = 'ff_mock_store_visa_steps';
  static const String keyConsultations = 'ff_mock_store_consultations';
  static const String keyChatAi = 'ff_mock_store_chat_ai';
  static const String keyChatCounselor = 'ff_mock_store_chat_counselor';
  static const String keyProfile = 'ff_mock_store_profile';
  static const String keyPriorityActions = 'ff_mock_store_priority_actions';

  // In-Memory Cached State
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

  MockDataStore({
    SharedPreferences? prefs,
    this.config = const MockLatencyConfig(),
  }) : _prefs = prefs {
    _hydrateState();
  }

  void _hydrateState() {
    _universities = List<University>.from(MockSeedData.universities);
    _consulateSlots =
        List<ConsulateSlot>.from(MockSeedData.defaultConsulateSlots);

    if (_prefs == null) {
      _loadDefaultsInMemory();
      return;
    }

    // 1. Shortlists
    final savedShortlists = _prefs.getStringList(keyShortlistedIds);
    if (savedShortlists != null) {
      _shortlistedIds = savedShortlists.toSet();
    } else {
      _shortlistedIds = MockSeedData.defaultShortlistedIds.toSet();
    }

    // 2. Applications
    final rawApps = _prefs.getString(keyApplications);
    if (rawApps != null && rawApps.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawApps) as List<dynamic>;
        _applications = list
            .map((e) => Application.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('[MockDataStore] Failed to decode applications cache: $e');
        _applications =
            List<Application>.from(MockSeedData.defaultApplications);
      }
    } else {
      _applications = List<Application>.from(MockSeedData.defaultApplications);
    }

    // 3. Vault Documents
    final rawDocs = _prefs.getString(keyDocuments);
    if (rawDocs != null && rawDocs.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawDocs) as List<dynamic>;
        _documents = list
            .map((e) => VaultDocument.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('[MockDataStore] Failed to decode documents cache: $e');
        _documents = List<VaultDocument>.from(MockSeedData.defaultDocuments);
      }
    } else {
      _documents = List<VaultDocument>.from(MockSeedData.defaultDocuments);
    }

    // 4. Visa Steps
    final rawVisa = _prefs.getString(keyVisaSteps);
    if (rawVisa != null && rawVisa.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawVisa) as List<dynamic>;
        _visaSteps = list
            .map((e) => VisaStep.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('[MockDataStore] Failed to decode visa steps cache: $e');
        _visaSteps = List<VisaStep>.from(MockSeedData.defaultVisaSteps);
      }
    } else {
      _visaSteps = List<VisaStep>.from(MockSeedData.defaultVisaSteps);
    }

    // 5. Booked Consultations
    final rawCons = _prefs.getString(keyConsultations);
    if (rawCons != null && rawCons.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawCons) as List<dynamic>;
        _consultations = list
            .map((e) => ConsultationBooking.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('[MockDataStore] Failed to decode consultations cache: $e');
        _consultations = List<ConsultationBooking>.from(
            MockSeedData.defaultBookedConsultations);
      }
    } else {
      _consultations = List<ConsultationBooking>.from(
          MockSeedData.defaultBookedConsultations);
    }

    // 6. AI Chat
    final rawAi = _prefs.getString(keyChatAi);
    if (rawAi != null && rawAi.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawAi) as List<dynamic>;
        _aiMessages = list
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        _aiMessages = List<ChatMessage>.from(MockSeedData.defaultAiMessages);
      }
    } else {
      _aiMessages = List<ChatMessage>.from(MockSeedData.defaultAiMessages);
    }

    // 7. Counselor Chat
    final rawCounselor = _prefs.getString(keyChatCounselor);
    if (rawCounselor != null && rawCounselor.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawCounselor) as List<dynamic>;
        _counselorMessages = list
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        _counselorMessages =
            List<ChatMessage>.from(MockSeedData.defaultCounselorMessages);
      }
    } else {
      _counselorMessages =
          List<ChatMessage>.from(MockSeedData.defaultCounselorMessages);
    }

    // 8. Profile
    final rawProfile = _prefs.getString(keyProfile);
    if (rawProfile != null && rawProfile.isNotEmpty) {
      try {
        _profileData = jsonDecode(rawProfile) as Map<String, dynamic>;
      } catch (e) {
        _profileData = _defaultProfile();
      }
    } else {
      _profileData = _defaultProfile();
    }

    // 9. Priority Actions
    final rawActions = _prefs.getString(keyPriorityActions);
    if (rawActions != null && rawActions.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(rawActions) as List<dynamic>;
        _priorityActions = list
            .map((e) => PriorityActionItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        _priorityActions =
            List<PriorityActionItem>.from(MockSeedData.defaultPriorityActions);
      }
    } else {
      _priorityActions =
          List<PriorityActionItem>.from(MockSeedData.defaultPriorityActions);
    }
  }

  void _loadDefaultsInMemory() {
    _shortlistedIds = MockSeedData.defaultShortlistedIds.toSet();
    _applications = List<Application>.from(MockSeedData.defaultApplications);
    _documents = List<VaultDocument>.from(MockSeedData.defaultDocuments);
    _visaSteps = List<VisaStep>.from(MockSeedData.defaultVisaSteps);
    _consultations =
        List<ConsultationBooking>.from(MockSeedData.defaultBookedConsultations);
    _aiMessages = List<ChatMessage>.from(MockSeedData.defaultAiMessages);
    _counselorMessages =
        List<ChatMessage>.from(MockSeedData.defaultCounselorMessages);
    _profileData = _defaultProfile();
    _priorityActions =
        List<PriorityActionItem>.from(MockSeedData.defaultPriorityActions);
  }

  Map<String, dynamic> _defaultProfile() => {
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

  /// Simulated latency wrapper
  Future<T> _withLatency<T>(FutureOr<T> Function() operation) async {
    if (config.isEnabled && config.baseDuration > Duration.zero) {
      final jitterMillis = config.jitter.inMilliseconds;
      final randomOffset = jitterMillis > 0
          ? (Random().nextInt(jitterMillis * 2) - jitterMillis)
          : 0;
      final effectiveMillis =
          max(20, config.baseDuration.inMilliseconds + randomOffset);
      await Future<void>.delayed(Duration(milliseconds: effectiveMillis));
    }
    return await operation();
  }

  // ---------------------------------------------------------------------------
  // Lifecycle & Demo Utilities
  // ---------------------------------------------------------------------------
  @override
  Future<void> init() async {
    _hydrateState();
  }

  @override
  Future<void> resetToDefaults() async {
    _loadDefaultsInMemory();
    if (_prefs != null) {
      await _prefs.remove(keyShortlistedIds);
      await _prefs.remove(keyApplications);
      await _prefs.remove(keyDocuments);
      await _prefs.remove(keyVisaSteps);
      await _prefs.remove(keyConsultations);
      await _prefs.remove(keyChatAi);
      await _prefs.remove(keyChatCounselor);
      await _prefs.remove(keyProfile);
      await _prefs.remove(keyPriorityActions);
    }
  }

  @override
  Future<void> resetToSeedData() => resetToDefaults();

  // ---------------------------------------------------------------------------
  // Universities & Shortlisting
  // ---------------------------------------------------------------------------
  @override
  Future<List<University>> getUniversities({
    String? country,
    String? query,
    String? degree,
    String? intake,
    double? maxTuition,
    String? sortBy,
  }) =>
      _withLatency(() {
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
              .where((u) => u.courses.any(
                  (c) => c.degreeLevel.toLowerCase() == degree.toLowerCase()))
              .toList();
        }

        if (maxTuition != null && maxTuition > 0) {
          result = result.where((u) => u.minTuition <= maxTuition).toList();
        }

        if (sortBy != null) {
          switch (sortBy) {
            case 'ranking':
              result
                  .sort((a, b) => a.rankingNumeric.compareTo(b.rankingNumeric));
              break;
            case 'tuition_asc':
              result.sort((a, b) => a.minTuition.compareTo(b.minTuition));
              break;
            case 'tuition_desc':
              result.sort((a, b) => b.minTuition.compareTo(a.minTuition));
              break;
            case 'name':
              result.sort((a, b) => a.name.compareTo(b.name));
              break;
          }
        }

        return result;
      });

  @override
  Future<University?> getUniversityById(String id) => _withLatency(() {
        try {
          return _universities.firstWhere((u) => u.id == id);
        } catch (_) {
          return null;
        }
      });

  @override
  Future<List<Course>> getCoursesByUniversity(String universityId) =>
      _withLatency(() {
        final uni =
            _universities.where((u) => u.id == universityId).firstOrNull;
        return uni?.courses ?? [];
      });

  @override
  Future<void> toggleShortlist(String universityId) => _withLatency(() async {
        if (_shortlistedIds.contains(universityId)) {
          _shortlistedIds.remove(universityId);
        } else {
          _shortlistedIds.add(universityId);
        }
        if (_prefs != null) {
          await _prefs.setStringList(
              keyShortlistedIds, _shortlistedIds.toList());
        }
      });

  @override
  Future<List<String>> getShortlistedIds() => _withLatency(() {
        return _shortlistedIds.toList();
      });

  @override
  Future<bool> isShortlisted(String universityId) => _withLatency(() {
        return _shortlistedIds.contains(universityId);
      });

  // ---------------------------------------------------------------------------
  // Applications Pipeline
  // ---------------------------------------------------------------------------
  @override
  Future<List<Application>> getApplications() => _withLatency(() {
        return List<Application>.from(_applications);
      });

  @override
  Future<Application?> getApplicationById(String id) => _withLatency(() {
        return _applications.where((a) => a.id == id).firstOrNull;
      });

  @override
  Future<void> updateStageTask(
    String applicationId,
    int stageId,
    String taskId,
    bool completed,
  ) =>
      _withLatency(() async {
        final appIndex = _applications.indexWhere((a) => a.id == applicationId);
        if (appIndex == -1) return;

        final app = _applications[appIndex];
        final updatedStages = app.stages.map((stage) {
          if (stage.id != stageId) return stage;

          final updatedTasks = stage.tasks.map((task) {
            if (task.id == taskId) {
              return task.copyWith(isCompleted: completed);
            }
            return task;
          }).toList();

          // Check if all tasks in stage are completed
          final allCompleted = updatedTasks.isNotEmpty &&
              updatedTasks.every((t) => t.isCompleted);
          final anyCompleted = updatedTasks.any((t) => t.isCompleted);

          String newStatus = stage.status;
          String completionDate = stage.completionDate;

          if (allCompleted) {
            newStatus = 'completed';
            if (completionDate.isEmpty) {
              final now = DateTime.now();
              completionDate =
                  '${_monthName(now.month)} ${now.day.toString().padLeft(2, '0')}, ${now.year}';
            }
          } else if (anyCompleted) {
            newStatus = 'current';
          }

          return stage.copyWith(
            tasks: updatedTasks,
            status: newStatus,
            completionDate: completionDate,
          );
        }).toList();

        _applications[appIndex] = app.copyWith(stages: updatedStages);

        if (_prefs != null) {
          await _prefs.setString(
            keyApplications,
            jsonEncode(_applications.map((a) => a.toJson()).toList()),
          );
        }
      });

  @override
  Future<Application> createApplication({
    required String universityId,
    required String courseName,
    String? degreeLevel,
    String? intake,
  }) =>
      _withLatency(() async {
        final uni =
            _universities.where((u) => u.id == universityId).firstOrNull;
        final uniName = uni?.name ?? 'Selected University';
        final country = uni?.country ?? 'Canada';
        final countryCode = uni?.countryCode ?? 'CA';
        final logoGradient = uni?.logoGradient ?? 'from-[#0F172A] to-[#1E293B]';

        final newApp = Application(
          id: 'app-${DateTime.now().millisecondsSinceEpoch}',
          universityId: universityId,
          universityName: uniName,
          programName: courseName,
          country: country,
          countryCode: countryCode,
          degreeLevel: degreeLevel ?? 'Master',
          intake: intake ?? 'Fall 2026',
          status: 'submitted',
          logoGradient: logoGradient,
          submittedAt: DateTime.now(),
          stages: MockSeedData.defaultStages,
        );

        _applications.insert(0, newApp);

        if (_prefs != null) {
          await _prefs.setString(
            keyApplications,
            jsonEncode(_applications.map((a) => a.toJson()).toList()),
          );
        }

        return newApp;
      });

  // ---------------------------------------------------------------------------
  // Document Vault
  // ---------------------------------------------------------------------------
  @override
  Future<List<VaultDocument>> getDocuments() => _withLatency(() {
        return List<VaultDocument>.from(_documents);
      });

  @override
  Future<VaultDocument> uploadDocument({
    required String docId,
    required String fileName,
    required int fileSizeBytes,
    String? mimeType,
  }) =>
      _withLatency(() async {
        final now = DateTime.now();
        final dateStr =
            '${_monthName(now.month)} ${now.day.toString().padLeft(2, '0')}, ${now.year}';
        final sizeKb = (fileSizeBytes / 1024).round();
        final sizeStr = sizeKb > 1024
            ? '${(sizeKb / 1024).toStringAsFixed(1)} MB'
            : '$sizeKb KB';

        final docIndex = _documents
            .indexWhere((d) => d.id == docId || d.documentType == docId);

        VaultDocument updatedDoc;
        if (docIndex != -1) {
          final existing = _documents[docIndex];
          updatedDoc = existing.copyWith(
            fileName: fileName,
            fileSize: sizeStr,
            fileSizeBytes: fileSizeBytes,
            uploadedAt: dateStr,
            status: 'pending',
            sha256Checksum:
                'sim_${DateTime.now().millisecondsSinceEpoch}_sha256',
          );
          _documents[docIndex] = updatedDoc;
        } else {
          updatedDoc = VaultDocument(
            id: docId,
            documentType: docId,
            title: _formatDocTitle(docId),
            fileName: fileName,
            fileSize: sizeStr,
            fileSizeBytes: fileSizeBytes,
            uploadedAt: dateStr,
            status: 'pending',
            sha256Checksum:
                'sim_${DateTime.now().millisecondsSinceEpoch}_sha256',
          );
          _documents.add(updatedDoc);
        }

        // Also update priority actions if this document was pending
        final actionIndex =
            _priorityActions.indexWhere((a) => a.id.contains(docId));
        if (actionIndex != -1) {
          _priorityActions[actionIndex] =
              _priorityActions[actionIndex].copyWith(isCompleted: true);
        }

        if (_prefs != null) {
          await _prefs.setString(keyDocuments,
              jsonEncode(_documents.map((d) => d.toJson()).toList()));
          await _prefs.setString(keyPriorityActions,
              jsonEncode(_priorityActions.map((a) => a.toJson()).toList()));
        }

        return updatedDoc;
      });

  @override
  Future<void> deleteDocument(String docId) => _withLatency(() async {
        final docIndex = _documents
            .indexWhere((d) => d.id == docId || d.documentType == docId);
        if (docIndex == -1) return;

        final existing = _documents[docIndex];
        if (existing.status == 'verified') {
          throw StateError('Cannot delete a verified document.');
        }

        _documents[docIndex] = VaultDocument(
          id: existing.id,
          documentType: existing.documentType,
          title: existing.title,
          status: 'not_uploaded',
        );

        if (_prefs != null) {
          await _prefs.setString(keyDocuments,
              jsonEncode(_documents.map((d) => d.toJson()).toList()));
        }
      });

  @override
  Future<void> verifyDocument(String docId) => _withLatency(() async {
        final docIndex = _documents
            .indexWhere((d) => d.id == docId || d.documentType == docId);
        if (docIndex == -1) return;

        _documents[docIndex] =
            _documents[docIndex].copyWith(status: 'verified');

        if (_prefs != null) {
          await _prefs.setString(keyDocuments,
              jsonEncode(_documents.map((d) => d.toJson()).toList()));
        }
      });

  // ---------------------------------------------------------------------------
  // Visa Tracking & Consulates
  // ---------------------------------------------------------------------------
  @override
  Future<VisaStatusModel> getVisaStatus() => _withLatency(() {
        return VisaStatusModel(
          destinationCountry: 'USA',
          visaType: 'F-1 Student Visa',
          steps: List<VisaStep>.from(_visaSteps),
        );
      });

  @override
  Future<List<VisaStep>> getVisaSteps() => _withLatency(() {
        return List<VisaStep>.from(_visaSteps);
      });

  @override
  Future<void> toggleVisaTask(int stepId, String taskId, bool completed) =>
      _withLatency(() async {
        final stepIndex = _visaSteps.indexWhere((s) => s.id == stepId);
        if (stepIndex == -1) return;

        final step = _visaSteps[stepIndex];
        final updatedChecklist = step.checklist.map((item) {
          if (item.id == taskId) {
            return item.copyWith(isCompleted: completed);
          }
          return item;
        }).toList();

        final allCompleted = updatedChecklist.isNotEmpty &&
            updatedChecklist.every((i) => i.isCompleted);
        String newStatus = step.status;
        String? dateCompleted = step.dateCompleted;

        if (allCompleted) {
          newStatus = 'completed';
          if (dateCompleted == null || dateCompleted.isEmpty) {
            final now = DateTime.now();
            dateCompleted =
                '${_monthName(now.month)} ${now.day.toString().padLeft(2, '0')}, ${now.year}';
          }
        } else if (step.status == 'completed') {
          newStatus = 'active';
        }

        _visaSteps[stepIndex] = step.copyWith(
          checklist: updatedChecklist,
          status: newStatus,
          dateCompleted: dateCompleted,
        );

        // If steps 1-5 are completed, unlock step 6
        final priorCompleted =
            _visaSteps.take(5).every((s) => s.status == 'completed');
        if (priorCompleted &&
            _visaSteps.length >= 6 &&
            _visaSteps[5].status == 'locked') {
          _visaSteps[5] = _visaSteps[5].copyWith(status: 'active');
        }

        if (_prefs != null) {
          await _prefs.setString(keyVisaSteps,
              jsonEncode(_visaSteps.map((s) => s.toJson()).toList()));
        }
      });

  @override
  Future<List<ConsulateSlot>> getConsulateSlots() => _withLatency(() {
        return List<ConsulateSlot>.from(_consulateSlots);
      });

  // ---------------------------------------------------------------------------
  // Consultations & Referrals
  // ---------------------------------------------------------------------------
  @override
  Future<List<ConsultationSlot>> getAvailableSlots(DateTime date) =>
      _withLatency(() {
        // Generate default slots and mark already booked ones as fully booked
        final standardSlots = MockSeedData.defaultConsultationSlots;
        final bookedForDate = _consultations
            .where((b) =>
                b.date.year == date.year &&
                b.date.month == date.month &&
                b.date.day == date.day)
            .map((b) => b.slotTime)
            .toSet();

        return standardSlots.map((slot) {
          if (bookedForDate.contains(slot.slotTime)) {
            return ConsultationSlot(
                slotTime: slot.slotTime, status: 'fully_booked');
          }
          return slot;
        }).toList();
      });

  @override
  Future<List<ConsultationBooking>> getBookedConsultations() =>
      _withLatency(() {
        return List<ConsultationBooking>.from(_consultations);
      });

  @override
  Future<ConsultationBooking> bookConsultation({
    required DateTime date,
    required String slotTime,
    required String counselorId,
    String? topic,
  }) =>
      _withLatency(() async {
        final newBooking = ConsultationBooking(
          id: 'cons-${DateTime.now().millisecondsSinceEpoch}',
          date: date,
          slotTime: slotTime,
          topic: topic ?? 'University Shortlisting & SOP Review',
          counselorName: 'Ms. Priya Sharma',
          counselorId: counselorId,
          status: 'confirmed',
          meetingLink:
              'https://meet.google.com/ffo-cons-${DateTime.now().millisecondsSinceEpoch % 10000}',
        );

        _consultations.add(newBooking);

        if (_prefs != null) {
          await _prefs.setString(keyConsultations,
              jsonEncode(_consultations.map((c) => c.toJson()).toList()));
        }

        return newBooking;
      });

  @override
  Future<ReferralData> getReferralData() => _withLatency(() {
        return MockSeedData.defaultReferralData;
      });

  // ---------------------------------------------------------------------------
  // Dual Chat System
  // ---------------------------------------------------------------------------
  @override
  Future<List<ChatMessage>> getMessages({required String threadType}) =>
      _withLatency(() {
        if (threadType == 'ai') {
          return List<ChatMessage>.from(_aiMessages);
        }
        return List<ChatMessage>.from(_counselorMessages);
      });

  @override
  Future<ChatMessage> sendMessage({
    required String threadType,
    required String content,
  }) =>
      _withLatency(() async {
        final studentMessage = ChatMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          threadType: threadType,
          senderId: 'stu_ff_test_001',
          senderName: 'Aryan Sharma',
          senderRole: 'student',
          content: content,
          timestamp: DateTime.now(),
          isRead: true,
        );

        if (threadType == 'ai') {
          _aiMessages.add(studentMessage);

          // Generate deterministic NLP Bot Response
          final botEvaluation = NLPBotEngine.evaluate(content);
          final botMessage = ChatMessage(
            id: 'msg-${DateTime.now().millisecondsSinceEpoch + 1}',
            threadType: 'ai',
            senderId: 'ai-assistant',
            senderName: 'Fly & Flourish AI Counselor',
            senderRole: 'ai',
            content: botEvaluation.text,
            timestamp: DateTime.now(),
            isRead: true,
            embeddedWidgetType: botEvaluation.embeddedWidgetType,
            widgetPayload: botEvaluation.widgetPayload,
          );
          _aiMessages.add(botMessage);

          if (_prefs != null) {
            await _prefs.setString(keyChatAi,
                jsonEncode(_aiMessages.map((m) => m.toJson()).toList()));
          }
          return studentMessage;
        } else {
          _counselorMessages.add(studentMessage);

          // Simulated human reply from Ms. Priya Sharma
          final counselorReply = ChatMessage(
            id: 'msg-${DateTime.now().millisecondsSinceEpoch + 1}',
            threadType: 'counselor',
            senderId: 'counselor-sarah-01',
            senderName: 'Ms. Priya Sharma',
            senderRole: 'counselor',
            content:
                "Thank you for your message, Aryan! I've noted this in your counseling file. I will review it and get back to you shortly during office hours.",
            timestamp: DateTime.now(),
            isRead: true,
          );
          _counselorMessages.add(counselorReply);

          if (_prefs != null) {
            await _prefs.setString(keyChatCounselor,
                jsonEncode(_counselorMessages.map((m) => m.toJson()).toList()));
          }
          return studentMessage;
        }
      });

  @override
  Future<void> markMessagesRead(String threadType) => _withLatency(() async {
        if (threadType == 'ai') {
          _aiMessages =
              _aiMessages.map((m) => m.copyWith(isRead: true)).toList();
          if (_prefs != null) {
            await _prefs.setString(keyChatAi,
                jsonEncode(_aiMessages.map((m) => m.toJson()).toList()));
          }
        } else {
          _counselorMessages =
              _counselorMessages.map((m) => m.copyWith(isRead: true)).toList();
          if (_prefs != null) {
            await _prefs.setString(keyChatCounselor,
                jsonEncode(_counselorMessages.map((m) => m.toJson()).toList()));
          }
        }
      });

  // ---------------------------------------------------------------------------
  // Profile & Priority Actions
  // ---------------------------------------------------------------------------
  @override
  Future<Map<String, dynamic>> getProfileData() => _withLatency(() {
        return Map<String, dynamic>.from(_profileData);
      });

  @override
  Future<void> updateProfileData(Map<String, dynamic> updates) =>
      _withLatency(() async {
        _profileData.addAll(updates);
        if (_prefs != null) {
          await _prefs.setString(keyProfile, jsonEncode(_profileData));
        }
      });

  @override
  Future<List<PriorityActionItem>> getPriorityActions() => _withLatency(() {
        return List<PriorityActionItem>.from(_priorityActions);
      });

  @override
  Future<void> togglePriorityAction(String id, bool completed) =>
      _withLatency(() async {
        final index = _priorityActions.indexWhere((a) => a.id == id);
        if (index != -1) {
          _priorityActions[index] =
              _priorityActions[index].copyWith(isCompleted: completed);
          if (_prefs != null) {
            await _prefs.setString(keyPriorityActions,
                jsonEncode(_priorityActions.map((a) => a.toJson()).toList()));
          }
        }
      });

  @override
  Future<PriorityActionItem> addPriorityAction({
    required String title,
    required String description,
    required String badge,
    String? badgeColorToken,
    String? actionRoute,
  }) =>
      _withLatency(() async {
        final newAction = PriorityActionItem(
          id: 'act-${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          description: description,
          badge: badge,
          badgeColorToken: badgeColorToken ?? 'amber',
          actionRoute: actionRoute,
          isCompleted: false,
        );

        _priorityActions.insert(0, newAction);

        if (_prefs != null) {
          await _prefs.setString(keyPriorityActions,
              jsonEncode(_priorityActions.map((a) => a.toJson()).toList()));
        }

        return newAction;
      });

  // ---------------------------------------------------------------------------
  // String & Formatting Helpers
  // ---------------------------------------------------------------------------
  static String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return 'Jan';
  }

  static String _formatDocTitle(String docId) {
    switch (docId) {
      case 'passport':
        return 'Passport Copy (Front & Back)';
      case 'transcripts':
        return 'Academic Transcripts';
      case 'sop':
        return 'Statement of Purpose (SOP)';
      case 'lor':
        return 'Letters of Recommendation (LOR)';
      case 'financial':
        return 'Financial Proof (Bank Statement)';
      case 'english':
        return 'English Test Scorecard';
      case 'photos':
        return 'Passport Size Photographs';
      default:
        return docId
            .split('_')
            .map((w) =>
                w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
            .join(' ');
    }
  }
}
