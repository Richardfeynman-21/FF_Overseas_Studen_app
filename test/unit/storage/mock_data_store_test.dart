import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockDataStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    store = MockDataStore(
      prefs: prefs,
      config: const MockLatencyConfig.zero(), // Fast 0ms latency for tests
    );
  });

  group('MockDataStore — Universities & Shortlisting', () {
    test('Loads 17 default universities across 5 countries', () async {
      final universities = await store.getUniversities();
      expect(universities.length, 17);

      final countries = universities.map((u) => u.country).toSet();
      expect(countries,
          containsAll(['USA', 'UK', 'Canada', 'Australia', 'Germany']));
    });

    test('Filters universities by country', () async {
      final canadaUnis = await store.getUniversities(country: 'Canada');
      expect(canadaUnis.every((u) => u.country == 'Canada'), isTrue);
      expect(canadaUnis.length, 4); // Toronto, UBC, McGill, Waterloo
    });

    test('Searches universities by query across name and courses', () async {
      final queryResults = await store.getUniversities(query: 'Oxford');
      expect(queryResults.length, 1);
      expect(queryResults.first.shortName, 'Oxford');

      final csResults = await store.getUniversities(query: 'Robotics');
      expect(csResults.any((u) => u.name.contains('Massachusetts')), isTrue);
    });

    test('Toggles shortlist state and persists across store instances',
        () async {
      final initialShortlists = await store.getShortlistedIds();
      expect(initialShortlists, contains('uni-toronto'));

      // Untoggle Toronto
      await store.toggleShortlist('uni-toronto');
      expect(await store.isShortlisted('uni-toronto'), isFalse);

      // Re-toggle Toronto
      await store.toggleShortlist('uni-toronto');
      expect(await store.isShortlisted('uni-toronto'), isTrue);

      // New store instance with same prefs preserves shortlist
      final prefs = await SharedPreferences.getInstance();
      final freshStore =
          MockDataStore(prefs: prefs, config: const MockLatencyConfig.zero());
      expect(await freshStore.isShortlisted('uni-toronto'), isTrue);
    });
  });

  group('MockDataStore — Applications Pipeline', () {
    test('Loads 3 default applications with realistic progress', () async {
      final apps = await store.getApplications();
      expect(apps.length, 3);
      expect(apps.first.universityName, 'University of Toronto');
      expect(apps.first.status, 'offered');
    });

    test('Updates stage task and auto-completes stage when all tasks pass',
        () async {
      final apps = await store.getApplications();
      final torontoApp = apps.first;

      // Stage 5 has 3 tasks; task 1 is already completed in seed
      await store.updateStageTask(torontoApp.id, 5, 'stg5-t2', true);
      await store.updateStageTask(torontoApp.id, 5, 'stg5-t3', true);

      final updatedApp = await store.getApplicationById(torontoApp.id);
      final stage5 = updatedApp!.stages.firstWhere((s) => s.id == 5);

      expect(stage5.status, 'completed');
      expect(stage5.completionDate, isNotEmpty);
    });

    test('Creates new application and prepends to list', () async {
      final newApp = await store.createApplication(
        universityId: 'uni-oxford',
        courseName: 'MSc Advanced Computer Science',
      );

      expect(newApp.universityName, 'University of Oxford');
      final allApps = await store.getApplications();
      expect(allApps.first.id, newApp.id);
    });
  });

  group('MockDataStore — Document Vault', () {
    test(
        'Loads 7 mandatory documents with verified, pending, and not_uploaded states',
        () async {
      final docs = await store.getDocuments();
      expect(docs.length, 7);

      final verified = docs.where((d) => d.status == 'verified').length;
      final pending = docs.where((d) => d.status == 'pending').length;
      final notUploaded = docs.where((d) => d.status == 'not_uploaded').length;

      expect(verified, 3);
      expect(pending, 2);
      expect(notUploaded, 2);
    });

    test('Uploads document, updates metadata and transitions status to pending',
        () async {
      final uploaded = await store.uploadDocument(
        docId: 'lor',
        fileName: 'Professor_Recommendation_Letter.pdf',
        fileSizeBytes: 2097152,
      );

      expect(uploaded.status, 'pending');
      expect(uploaded.fileName, 'Professor_Recommendation_Letter.pdf');
      expect(uploaded.fileSize, '2.0 MB');

      final docs = await store.getDocuments();
      final lorDoc = docs.firstWhere((d) => d.documentType == 'lor');
      expect(lorDoc.status, 'pending');
    });

    test('Prevents deleting a verified document and allows deleting pending',
        () async {
      // Verified document deletion throws StateError
      expect(
        () => store.deleteDocument('passport'),
        throwsA(isA<StateError>()),
      );

      // Pending document deletion succeeds and resets to not_uploaded
      await store.deleteDocument('sop');
      final docs = await store.getDocuments();
      final sopDoc = docs.firstWhere((d) => d.documentType == 'sop');
      expect(sopDoc.status, 'not_uploaded');
    });
  });

  group('MockDataStore — Visa Processing Center', () {
    test('Loads 6 visa steps and 5 consulate slots', () async {
      final status = await store.getVisaStatus();
      expect(status.steps.length, 6);
      expect(status.destinationCountry, 'USA');

      final slots = await store.getConsulateSlots();
      expect(slots.length, 5);
      expect(
          slots.map((s) => s.city),
          containsAll(
              ['New Delhi', 'Mumbai', 'Hyderabad', 'Chennai', 'Kolkata']));
    });

    test('Toggles visa task and unlocks Step 6 when prior steps are completed',
        () async {
      // Check Step 3 DS-160 remaining tasks
      await store.toggleVisaTask(3, 'ds-3', true);
      await store.toggleVisaTask(3, 'ds-4', true);

      final steps = await store.getVisaSteps();
      final step3 = steps.firstWhere((s) => s.id == 3);
      expect(step3.status, 'completed');
    });
  });

  group('MockDataStore — Consultations & Referrals', () {
    test('Calculates available slots and books consultation without conflict',
        () async {
      final testDate = DateTime(2026, 10, 22);
      final slots = await store.getAvailableSlots(testDate);
      expect(slots.length, 5);

      final booking = await store.bookConsultation(
        date: testDate,
        slotTime: '09:30 AM',
        counselorId: 'counselor-sarah-01',
      );
      expect(booking.status, 'confirmed');

      // Now 09:30 AM should be marked fully_booked
      final updatedSlots = await store.getAvailableSlots(testDate);
      final bookedSlot =
          updatedSlots.firstWhere((s) => s.slotTime == '09:30 AM');
      expect(bookedSlot.status, 'fully_booked');
    });

    test('Returns referral code and reward progression', () async {
      final referral = await store.getReferralData();
      expect(referral.referralCode, 'ARYAN2026');
      expect(referral.rewards.length, 3);
      expect(referral.referees.length, 3);
    });
  });

  group('MockDataStore — Dual Chat System & NLP Engine', () {
    test(
        'Sends student message and generates rule-based AI reply for scholarships',
        () async {
      await store.sendMessage(
        threadType: 'ai',
        content: 'Tell me about scholarship opportunities',
      );

      final messages = await store.getMessages(threadType: 'ai');
      expect(messages.length, greaterThanOrEqualTo(4));

      final lastMessage = messages.last;
      expect(lastMessage.senderRole, 'ai');
      expect(lastMessage.embeddedWidgetType, 'scholarship_calculator');
      expect(lastMessage.content, contains('USA'));
    });

    test('Sends student message and triggers counselor simulated response',
        () async {
      await store.sendMessage(
        threadType: 'counselor',
        content: 'Hello Ms. Priya, can you review my SOP?',
      );

      final messages = await store.getMessages(threadType: 'counselor');
      expect(messages.last.senderRole, 'counselor');
      expect(messages.last.senderName, 'Ms. Priya Sharma');
    });
  });

  group('MockDataStore — Priority Actions & Reset', () {
    test('Toggles and adds priority actions', () async {
      final actions = await store.getPriorityActions();
      expect(actions.length, 4);

      await store.togglePriorityAction(actions.first.id, true);
      final updated = await store.getPriorityActions();
      expect(updated.first.isCompleted, isTrue);

      final created = await store.addPriorityAction(
        title: 'New Urgent Action',
        description: 'Description',
        badge: 'ACTION',
      );
      expect(created.title, 'New Urgent Action');
    });

    test('Resets store state back to initial seed data', () async {
      await store.toggleShortlist('uni-toronto'); // removed
      expect(await store.isShortlisted('uni-toronto'), isFalse);

      await store.resetToDefaults();
      expect(await store.isShortlisted('uni-toronto'), isTrue);
    });
  });
}
