import 'dart:convert';
import 'package:ff_overseas_student/core/models/models.dart';
import 'package:ff_overseas_student/core/storage/mock_seed_data.dart';
import 'package:ff_overseas_student/core/storage/nlp_bot_engine.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  print('================================================================');
  print('=== ADVERSARIAL STRESS TEST SUITE — MILESTONE 1 CHALLENGER 2 ===');
  print('================================================================');

  int totalAssertions = 0;
  int passedAssertions = 0;
  int failedAssertions = 0;
  final List<String> failures = [];

  void expect(bool condition, String description) {
    totalAssertions++;
    if (condition) {
      print('  [PASS] $description');
      passedAssertions++;
    } else {
      print('  [FAIL] $description');
      failedAssertions++;
      failures.add(description);
    }
  }

  // Set up mock SharedPreferences
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  MockDataStore createStore({bool usePrefs = true}) {
    return MockDataStore(
      prefs: usePrefs ? prefs : null,
      config: const MockLatencyConfig.zero(),
    );
  }

  // ===========================================================================
  // SECTION 1: MockDataStore State Mutations
  // ===========================================================================
  print('\n--- [SECTION 1] MockDataStore State Mutations ---');

  // 1.1 Shortlist Toggling & Idempotency
  print('\n[1.1] Shortlists Toggle & Idempotency:');
  {
    final store = createStore();
    final initialList = await store.getShortlistedIds();
    expect(
        initialList.contains('uni-toronto'), 'Toronto initially shortlisted');

    // Repeated toggling (10 times)
    bool currentShortlisted = true;
    for (int i = 0; i < 10; i++) {
      await store.toggleShortlist('uni-toronto');
      currentShortlisted = !currentShortlisted;
      final isShort = await store.isShortlisted('uni-toronto');
      expect(isShort == currentShortlisted,
          'Toronto toggle cycle $i: expected $currentShortlisted, got $isShort');
    }
    // Final state after 10 toggles should match initial state (true)
    expect(await store.isShortlisted('uni-toronto'),
        'After even (10) toggles, state returns to initial (true)');

    // Toggle non-existent university ID
    expect(await store.isShortlisted('non-existent-uni-999') == false,
        'Non-existent university is initially not shortlisted');
    await store.toggleShortlist('non-existent-uni-999');
    expect(await store.isShortlisted('non-existent-uni-999') == true,
        'Non-existent university can be shortlisted');
    await store.toggleShortlist('non-existent-uni-999');
    expect(await store.isShortlisted('non-existent-uni-999') == false,
        'Non-existent university can be unshortlisted');
  }

  // 1.2 Application Pipeline & Stage Task Updates
  print('\n[1.2] Applications & Stage Task Completion Recalculation:');
  {
    final store = createStore();
    final apps = await store.getApplications();
    expect(apps.length >= 3, 'At least 3 applications loaded');
    final toronto = apps.firstWhere((a) => a.id == 'app-toronto-cs');

    // Find stage 5 (Visa Processing)
    final stage5 = toronto.stages.firstWhere((s) => s.id == 5);
    expect(stage5.status == 'current', 'Stage 5 starts as current');
    final pendingTasks = stage5.tasks.where((t) => !t.isCompleted).toList();
    expect(pendingTasks.isNotEmpty, 'Stage 5 has pending tasks');

    // Complete all remaining tasks in Stage 5
    for (final task in pendingTasks) {
      await store.updateStageTask('app-toronto-cs', 5, task.id, true);
    }

    final updatedApp = await store.getApplicationById('app-toronto-cs');
    final updatedStage5 = updatedApp!.stages.firstWhere((s) => s.id == 5);
    expect(updatedStage5.status == 'completed',
        'Stage 5 auto-transitions to completed when all tasks completed');
    expect(updatedStage5.completionDate.isNotEmpty,
        'Stage 5 completionDate is populated (${updatedStage5.completionDate})');

    // Revert a task to incomplete -> status should revert to current
    await store.updateStageTask(
        'app-toronto-cs', 5, pendingTasks.first.id, false);
    final revertedApp = await store.getApplicationById('app-toronto-cs');
    final revertedStage5 = revertedApp!.stages.firstWhere((s) => s.id == 5);
    expect(revertedStage5.status == 'current',
        'Stage 5 reverts to current when a task is unchecked');

    // Test updating a non-existent task or app does not throw
    await store.updateStageTask('non-existent-app', 1, 'task-xyz', true);
    await store.updateStageTask('app-toronto-cs', 99, 'task-xyz', true);
    await store.updateStageTask('app-toronto-cs', 1, 'non-existent-task', true);
    expect(true,
        'Updating non-existent app/stage/task handled gracefully without throwing');

    // Create a new application
    final newApp = await store.createApplication(
      universityId: 'uni-oxford',
      courseName: 'MSc Advanced Computer Science',
      degreeLevel: 'Master',
      intake: 'Fall 2026',
    );
    expect(newApp.universityName == 'University of Oxford',
        'New app university is Oxford');
    expect(newApp.stages.length == 7, 'New app has 7 stages');
    final allApps = await store.getApplications();
    expect(allApps.first.id == newApp.id,
        'New app is prepended to top of applications list');
  }

  // 1.3 Document Vault Mutations & Boundary Filenames
  print(
      '\n[1.3] Document Vault Uploads, Edge Filenames, Extreme Sizes & Deletion:');
  {
    final store = createStore();
    final docs = await store.getDocuments();
    expect(
        docs.length >= 7, 'Initial document vault contains at least 7 items');

    // Upload with standard parameters
    final doc1 = await store.uploadDocument(
      docId: 'lor',
      fileName: 'Academic_Recommendation_Letter.pdf',
      fileSizeBytes: 2097152, // 2 MB
    );
    expect(doc1.status == 'pending', 'Uploaded LOR status is pending');
    expect(doc1.fileSize == '2.0 MB', 'File size formatted as 2.0 MB');
    expect(doc1.sha256Checksum != null && doc1.sha256Checksum!.isNotEmpty,
        'SHA256 checksum generated');

    // Edge case: 0-byte file
    final docZero = await store.uploadDocument(
      docId: 'photos',
      fileName: 'zero_byte.jpg',
      fileSizeBytes: 0,
    );
    expect(docZero.status == 'pending',
        'Zero-byte document uploads with pending status');
    expect(docZero.fileSize == '0 KB',
        'Zero-byte document size formatted as 0 KB');

    // Edge case: Extreme 50 GB file size
    final docHuge = await store.uploadDocument(
      docId: 'transcripts',
      fileName: 'huge_archive.zip',
      fileSizeBytes: 53687091200, // 50 GB = 52428800 KB
    );
    expect(
        docHuge.status == 'pending', 'Extreme 50 GB file uploads successfully');
    expect(docHuge.fileSize != null && docHuge.fileSize!.contains('MB'),
        'Extreme file size formatted cleanly in MB');

    // Edge case: Unicode, emojis, injection strings in filename
    const weirdFileName =
        'SOP_résumé_🎓_test\'; DROP TABLE docs;-- <script>alert(1)</script>.pdf';
    final docWeird = await store.uploadDocument(
      docId: 'sop',
      fileName: weirdFileName,
      fileSizeBytes: 512000,
    );
    expect(docWeird.fileName == weirdFileName,
        'Filename with Unicode, emojis, and SQL/XSS tokens preserved faithfully');

    // Verify document deletion rules:
    // 1. Attempt deleting verified document (passport) -> must throw StateError
    bool threwOnVerifiedDelete = false;
    try {
      await store.deleteDocument('passport');
    } catch (e) {
      if (e is StateError) {
        threwOnVerifiedDelete = true;
      }
    }
    expect(
        threwOnVerifiedDelete, 'Deleting verified document throws StateError');

    // 2. Deleting pending document (lor) succeeds and resets to not_uploaded
    await store.deleteDocument('lor');
    final freshDocs = await store.getDocuments();
    final deletedLor = freshDocs.firstWhere((d) => d.documentType == 'lor');
    expect(deletedLor.status == 'not_uploaded',
        'Deleting pending LOR resets status to not_uploaded');

    // 3. Document verification transition
    await store.uploadDocument(
      docId: 'lor',
      fileName: 'New_LOR.pdf',
      fileSizeBytes: 1048576,
    );
    await store.verifyDocument('lor');
    final verifiedLor =
        (await store.getDocuments()).firstWhere((d) => d.documentType == 'lor');
    expect(verifiedLor.status == 'verified',
        'verifyDocument transitions LOR to verified');
  }

  // 1.4 Consultation Slot Booking & Isolation
  print('\n[1.4] Consultation Slot Booking & State Isolation:');
  {
    final store = createStore();
    final targetDate = DateTime(2026, 11, 15);
    final initialSlots = await store.getAvailableSlots(targetDate);
    expect(initialSlots.length == 5, '5 standard consultation slots available');
    final slot0930 = initialSlots.firstWhere((s) => s.slotTime == '09:30 AM');
    expect(slot0930.isBookable, '09:30 AM initially bookable');

    // Book 09:30 AM slot
    final booking = await store.bookConsultation(
      date: targetDate,
      slotTime: '09:30 AM',
      counselorId: 'counselor-sarah-01',
      topic: 'Adversarial Test Consultation',
    );
    expect(booking.status == 'confirmed', 'Booking status is confirmed');
    expect(booking.meetingLink.startsWith('https://meet.google.com/'),
        'Google Meet link generated (${booking.meetingLink})');
    expect(booking.slotTime == '09:30 AM', 'Booking slotTime is 09:30 AM');

    // Check availability on same date: 09:30 AM must now be fully_booked
    final updatedSlots = await store.getAvailableSlots(targetDate);
    final bookedSlot = updatedSlots.firstWhere((s) => s.slotTime == '09:30 AM');
    expect(!bookedSlot.isBookable && bookedSlot.status == 'fully_booked',
        'Booked 09:30 AM slot is now fully_booked');

    // Other slots on same date remain bookable
    final slot1100 = updatedSlots.firstWhere((s) => s.slotTime == '11:00 AM');
    expect(slot1100.isBookable,
        'Other slots on same date remain available (11:00 AM)');

    // Date isolation: 09:30 AM on NEXT DAY (targetDate + 1) must still be available
    final nextDaySlots =
        await store.getAvailableSlots(targetDate.add(const Duration(days: 1)));
    final nextDay0930 =
        nextDaySlots.firstWhere((s) => s.slotTime == '09:30 AM');
    expect(nextDay0930.isBookable,
        '09:30 AM on next day is available (date isolation works)');
  }

  // 1.5 Dual Chat System & Thread Isolation
  print('\n[1.5] Dual Chat Messaging & Thread Isolation:');
  {
    final store = createStore();
    final initialAiCount = (await store.getMessages(threadType: 'ai')).length;
    final initialCounselorCount =
        (await store.getMessages(threadType: 'counselor')).length;

    // Send AI message
    await store.sendMessage(
      threadType: 'ai',
      content: 'Can I get a scholarship for Canada?',
    );
    final afterAiMessages = await store.getMessages(threadType: 'ai');
    final afterCounselorMessages =
        await store.getMessages(threadType: 'counselor');

    // AI thread should have +2 messages (student message + bot response)
    expect(afterAiMessages.length == initialAiCount + 2,
        'AI thread received exactly 2 messages (student + AI bot response)');
    expect(afterCounselorMessages.length == initialCounselorCount,
        'Counselor thread was completely untouched by AI message (thread isolation)');

    final botReply = afterAiMessages.last;
    expect(botReply.senderRole == 'ai', 'Bot reply role is ai');
    expect(botReply.embeddedWidgetType == 'scholarship_calculator',
        'Bot reply embeddedWidgetType is scholarship_calculator');
    expect(
        botReply.widgetPayload != null &&
            botReply.widgetPayload!['countries'] != null,
        'Bot reply contains widgetPayload with countries list');

    // Send Counselor message
    await store.sendMessage(
      threadType: 'counselor',
      content: 'Hello Ms. Priya, can you help review my CV?',
    );
    final finalCounselorMessages =
        await store.getMessages(threadType: 'counselor');
    expect(finalCounselorMessages.length == initialCounselorCount + 2,
        'Counselor thread received exactly 2 messages (student + counselor simulated reply)');
    final counselorReply = finalCounselorMessages.last;
    expect(counselorReply.senderRole == 'counselor',
        'Counselor reply role is counselor');
    expect(counselorReply.senderName == 'Ms. Priya Sharma',
        'Counselor sender is Ms. Priya Sharma');

    // Mark messages as read
    await store.markMessagesRead('ai');
    final readAiMessages = await store.getMessages(threadType: 'ai');
    expect(readAiMessages.every((m) => m.isRead),
        'markMessagesRead sets isRead = true for all AI messages');
  }

  // 1.6 Universities Catalog Search, Filters & Sorting
  print('\n[1.6] Universities Catalog Search, Filters & Sorting:');
  {
    final store = createStore();

    // Country filter
    final usa = await store.getUniversities(country: 'USA');
    expect(usa.length == 4 && usa.every((u) => u.country == 'USA'),
        'Country filter for USA returns exactly 4 USA universities');

    final germany = await store.getUniversities(country: 'Germany');
    expect(germany.length == 2 && germany.every((u) => u.country == 'Germany'),
        'Country filter for Germany returns exactly 2 German universities');

    // Degree level filter
    final masterUnis = await store.getUniversities(degree: 'Master');
    expect(
        masterUnis.isNotEmpty &&
            masterUnis
                .every((u) => u.courses.any((c) => c.degreeLevel == 'Master')),
        'Degree filter for Master returns universities offering Master programs');

    // Max tuition filter
    final affordable = await store.getUniversities(maxTuition: 30000.0);
    expect(
        affordable.isNotEmpty &&
            affordable.every((u) => u.minTuition <= 30000.0),
        'Max tuition filter (<= 30,000) filters accurately');

    // Query across university name, city, course name, field
    final mitSearch = await store.getUniversities(query: 'Massachusetts');
    expect(mitSearch.length == 1 && mitSearch.first.shortName == 'MIT',
        'Query "Massachusetts" matches MIT');

    final roboticsSearch = await store.getUniversities(query: 'Robotics');
    expect(
        roboticsSearch.isNotEmpty &&
            roboticsSearch.any((u) => u.courses.any((c) =>
                c.courseName.contains('Robotics') ||
                c.field.contains('Robotics'))),
        'Query "Robotics" matches courses with robotics field/name');

    // Sort options: ranking, tuition_asc, tuition_desc, name
    final byRank = await store.getUniversities(sortBy: 'ranking');
    for (int i = 0; i < byRank.length - 1; i++) {
      expect(byRank[i].rankingNumeric <= byRank[i + 1].rankingNumeric,
          'Sort by ranking ordered ascending (${byRank[i].rankingNumeric} <= ${byRank[i + 1].rankingNumeric})');
    }

    final byTuitionAsc = await store.getUniversities(sortBy: 'tuition_asc');
    for (int i = 0; i < byTuitionAsc.length - 1; i++) {
      expect(byTuitionAsc[i].minTuition <= byTuitionAsc[i + 1].minTuition,
          'Sort by tuition_asc ordered ascending');
    }

    final byTuitionDesc = await store.getUniversities(sortBy: 'tuition_desc');
    for (int i = 0; i < byTuitionDesc.length - 1; i++) {
      expect(byTuitionDesc[i].minTuition >= byTuitionDesc[i + 1].minTuition,
          'Sort by tuition_desc ordered descending');
    }

    final byName = await store.getUniversities(sortBy: 'name');
    for (int i = 0; i < byName.length - 1; i++) {
      expect(byName[i].name.compareTo(byName[i + 1].name) <= 0,
          'Sort by name ordered alphabetically');
    }
  }

  // 1.7 Visa Step 6 Unlock Logic
  print('\n[1.7] Visa Processing Step 6 Unlock Logic:');
  {
    final store = createStore();
    final initialSteps = await store.getVisaSteps();
    expect(initialSteps.length == 6, 'Total visa steps is 6');
    expect(initialSteps[5].status == 'locked',
        'Step 6 (Stamping) starts as locked');

    // Complete all checklist tasks in steps 1 to 5
    for (int stepId = 1; stepId <= 5; stepId++) {
      final step = initialSteps.firstWhere((s) => s.id == stepId);
      for (final item in step.checklist) {
        await store.toggleVisaTask(stepId, item.id, true);
      }
    }

    final updatedSteps = await store.getVisaSteps();
    expect(updatedSteps[0].status == 'completed', 'Step 1 is completed');
    expect(updatedSteps[1].status == 'completed', 'Step 2 is completed');
    expect(updatedSteps[2].status == 'completed', 'Step 3 is completed');
    expect(updatedSteps[3].status == 'completed', 'Step 4 is completed');
    expect(updatedSteps[4].status == 'completed', 'Step 5 is completed');
    expect(updatedSteps[5].status == 'active',
        'Step 6 (Stamping) automatically unlocked to active status when Steps 1-5 completed!');
  }

  // 1.8 Profile Data & Priority Actions
  print('\n[1.8] Profile Data & Priority Actions:');
  {
    final store = createStore();
    final profile = await store.getProfileData();
    expect(
        profile['firstName'] == 'Aryan', 'Initial profile firstName is Aryan');
    expect(profile['targetCountry'] == 'Canada',
        'Initial profile targetCountry is Canada');

    await store.updateProfileData({
      'targetCountry': 'USA',
      'targetIntake': 'Spring 2027',
    });
    final updatedProfile = await store.getProfileData();
    expect(updatedProfile['targetCountry'] == 'USA',
        'Profile targetCountry updated to USA');
    expect(updatedProfile['targetIntake'] == 'Spring 2027',
        'Profile targetIntake updated to Spring 2027');

    final actions = await store.getPriorityActions();
    expect(actions.length >= 4, 'At least 4 priority actions present');
    final firstAction = actions.first;
    await store.togglePriorityAction(firstAction.id, true);
    final updatedActions = await store.getPriorityActions();
    expect(updatedActions.firstWhere((a) => a.id == firstAction.id).isCompleted,
        'Priority action completion toggled to true');

    final createdAction = await store.addPriorityAction(
      title: 'Upload Police Clearance Certificate',
      description: 'Required for Canada visa application',
      badge: 'URGENT',
      badgeColorToken: 'red',
      actionRoute: '/vault',
    );
    expect(createdAction.title == 'Upload Police Clearance Certificate',
        'New priority action created successfully');
    final allActions = await store.getPriorityActions();
    expect(allActions.first.id == createdAction.id,
        'New priority action prepended to top of list');
  }

  // ===========================================================================
  // SECTION 2: NLP Bot Engine Stress Testing
  // ===========================================================================
  print('\n--- [SECTION 2] NLP Bot Engine Stress Testing ---');

  final intentTests = <String, Map<String, dynamic>>{
    // 1. Scholarships
    'SCHOLARSHIP FOR MASTER': {
      'widget': 'scholarship_calculator',
      'contains': 'USA'
    },
    'how can i get funding in canada?': {
      'widget': 'scholarship_calculator',
      'contains': 'Canada'
    },
    'financial aid for international students': {
      'widget': 'scholarship_calculator',
      'contains': 'scholarship'
    },
    'Is there any grant or fellowship?': {
      'widget': 'scholarship_calculator',
      'contains': 'DAAD'
    },
    'tuition fees waiver options': {
      'widget': 'scholarship_calculator',
      'contains': 'tuition'
    },

    // 2. Visa & Interview
    'US F-1 Visa procedure': {'widget': 'visa_guide', 'contains': 'visa'},
    'What is the DS-160 and SEVIS fee?': {
      'widget': 'visa_guide',
      'contains': 'DS-160'
    },
    'schedule consulate appointment in embassy': {
      'widget': 'visa_guide',
      'contains': 'Mock Interview'
    },
    'how to prepare for visa interview': {
      'widget': 'visa_guide',
      'contains': '60%'
    },
    'f1 visa checklist': {'widget': 'visa_guide', 'contains': 'Priya'},

    // 3. Counselor / Callback
    'I want to speak to my counselor': {
      'widget': 'advisor_card',
      'contains': 'Priya Sharma'
    },
    'call me back please': {'widget': 'advisor_card', 'contains': '+91 98765'},
    'can I talk to a human agent?': {
      'widget': 'advisor_card',
      'contains': 'priya.sharma@ffoverseas.in'
    },
    'contact advisor immediately': {
      'widget': 'advisor_card',
      'contains': 'Mon–Sat'
    },
    'need support with my file': {
      'widget': 'advisor_card',
      'contains': 'STEM Admissions'
    },

    // 4. Document Vault
    'What documents do I need to upload?': {
      'widget': 'vault_shortcut',
      'contains': 'Vault'
    },
    'Where to submit my transcripts and SOP?': {
      'widget': 'vault_shortcut',
      'contains': 'Transcripts'
    },
    'LOR and passport checklist': {
      'widget': 'vault_shortcut',
      'contains': 'Letters of Recommendation'
    },
    'missing certificate for vault': {
      'widget': 'vault_shortcut',
      'contains': 'approved'
    },

    // 5. Shortlist & Universities
    'Show my university shortlist': {
      'widget': 'shortlist_timeline',
      'contains': 'Toronto'
    },
    'Which universities are ranked highest?': {
      'widget': 'shortlist_timeline',
      'contains': '17'
    },
    'Recommend some college programs': {
      'widget': 'shortlist_timeline',
      'contains': 'shortlisted'
    },
    'timeline for my course choices': {
      'widget': 'shortlist_timeline',
      'contains': 'McGill'
    },

    // 6. Deadlines
    'when is the fall 2026 intake deadline?': {
      'widget': null,
      'contains': 'Dec 15, 2025'
    },
    'dates and schedule for spring application': {
      'widget': null,
      'contains': 'July 15, 2026'
    },
    'what is the intake schedule?': {
      'widget': null,
      'contains': 'Equal Consideration'
    },

    // 7. Fallback & Edge Cases
    '': {'widget': null, 'contains': 'Fly & Flourish'},
    '   ': {'widget': null, 'contains': 'Fly & Flourish'},
    '??????!!!!!': {'widget': null, 'contains': 'Fly & Flourish'},
    'what is the weather in Delhi today?': {
      'widget': null,
      'contains': 'Fly & Flourish'
    },
    'tell me a funny joke': {'widget': null, 'contains': 'Fly & Flourish'},
    '1234567890 !@#\$%^&*()': {'widget': null, 'contains': 'Fly & Flourish'},
    '🔥🔥🔥✈️🎓': {'widget': null, 'contains': 'Fly & Flourish'},
  };

  int nlpIndex = 0;
  for (final entry in intentTests.entries) {
    nlpIndex++;
    final query = entry.key;
    final expectedWidget = entry.value['widget'];
    final expectedContent = entry.value['contains'] as String;

    final response = NLPBotEngine.evaluate(query);
    final widgetMatches = response.embeddedWidgetType == expectedWidget;
    final textMatches =
        response.text.toLowerCase().contains(expectedContent.toLowerCase());

    expect(widgetMatches && textMatches,
        'NLP test #$nlpIndex ("$query") -> widget: $expectedWidget, text contains "$expectedContent"');
  }

  // Validate NLP Widget Payloads Schema
  print('\n[2.2] NLP Bot Widget Payload Structure Validation:');
  {
    final scholarshipResp = NLPBotEngine.evaluate('scholarship');
    expect(scholarshipResp.widgetPayload != null,
        'Scholarship widgetPayload not null');
    expect(scholarshipResp.widgetPayload!['countries'] is List,
        'countries is List');
    expect(
        (scholarshipResp.widgetPayload!['countries'] as List).contains('USA'),
        'countries contains USA');

    final visaResp = NLPBotEngine.evaluate('visa interview');
    expect(visaResp.widgetPayload != null, 'Visa widgetPayload not null');
    expect(visaResp.widgetPayload!['targetCountry'] == 'USA',
        'targetCountry is USA');
    expect(visaResp.widgetPayload!['visaReadinessScore'] == 60,
        'visaReadinessScore is 60');

    final advisorResp = NLPBotEngine.evaluate('talk to counselor');
    expect(advisorResp.widgetPayload != null, 'Advisor widgetPayload not null');
    expect(advisorResp.widgetPayload!['counselorName'] == 'Ms. Priya Sharma',
        'counselorName is Ms. Priya Sharma');
    expect(advisorResp.widgetPayload!['rating'] == 4.9, 'rating is 4.9');

    final vaultResp = NLPBotEngine.evaluate('document vault');
    expect(vaultResp.widgetPayload != null, 'Vault widgetPayload not null');
    expect(
        vaultResp.widgetPayload!['verifiedCount'] == 3, 'verifiedCount is 3');
    expect(vaultResp.widgetPayload!['totalCount'] == 7, 'totalCount is 7');

    final shortlistResp = NLPBotEngine.evaluate('my shortlist');
    expect(shortlistResp.widgetPayload != null,
        'Shortlist widgetPayload not null');
    expect(
        shortlistResp.widgetPayload!['activeCount'] == 3, 'activeCount is 3');
    expect(shortlistResp.widgetPayload!['totalAvailable'] == 17,
        'totalAvailable is 17');
  }

  // ===========================================================================
  // SECTION 3: JSON Serialization Integrity Across All Models
  // ===========================================================================
  print('\n--- [SECTION 3] JSON Serialization Integrity Across All Models ---');

  // 3.1 University & Course Models
  {
    const course = Course(
      id: 'course-test-1',
      universityId: 'uni-test-1',
      courseName: 'MSc Artificial Intelligence',
      field: 'Computer Science & AI',
      degreeLevel: 'Master',
      duration: '2 Years',
      tuition: '\$45,000 / yr',
      scholarship: 'Up to \$15,000',
      intake: 'Fall 2026',
      ieltsScore: '7.5',
      greRequired: 'Optional',
      acceptanceRate: '18%',
    );
    final courseJson = course.toJson();
    final courseRevived = Course.fromJson(courseJson);
    expect(
        courseRevived.id == course.id &&
            courseRevived.courseName == course.courseName &&
            courseRevived.field == course.field &&
            courseRevived.ieltsScore == course.ieltsScore,
        'Course serialization roundtrip preserves all fields');

    final uni = University(
      id: 'uni-adversarial-01',
      name: 'Adversarial Institute of Technology',
      shortName: 'AIT',
      country: 'Canada',
      countryCode: 'CA',
      city: 'Vancouver',
      ranking: 'QS #42',
      rankingNumeric: 42,
      tuitionRange: 'CAD \$30,000 - \$45,000',
      minTuition: 30000.0,
      maxTuition: 45000.0,
      currency: 'CAD',
      scholarship: 'Up to \$20,000 / yr',
      acceptanceRate: '15.4%',
      acceptanceRateNumeric: 0.154,
      logoGradient: 'from-[#0F172A] to-[#1E293B]',
      programsCount: 1,
      courses: [course],
    );
    final uniJson = uni.toJson();
    final uniRevived = University.fromJson(uniJson);
    expect(
        uniRevived.id == uni.id &&
            uniRevived.name == uni.name &&
            uniRevived.courses.length == 1 &&
            uniRevived.minTuition == 30000.0 &&
            uniRevived.acceptanceRateNumeric == 0.154,
        'University serialization roundtrip with nested courses');

    // Test copyWith
    final uniCopied = uni.copyWith(name: 'Updated AIT', rankingNumeric: 40);
    expect(
        uniCopied.name == 'Updated AIT' &&
            uniCopied.rankingNumeric == 40 &&
            uniCopied.id == uni.id,
        'University copyWith updates fields correctly');
  }

  // 3.2 Application, Stage & Task Models
  {
    const task1 =
        StageTask(id: 't-1', label: 'Submit Transcripts', isCompleted: true);
    const task2 =
        StageTask(id: 't-2', label: 'Pay Application Fee', isCompleted: false);
    const stage = ApplicationStage(
      id: 1,
      name: 'Stage 1',
      status: 'current',
      completionDate: '',
      description: 'First stage description',
      tasks: [task1, task2],
    );
    final app = Application(
      id: 'app-adv-01',
      universityId: 'uni-1',
      universityName: 'Test University',
      programName: 'Computer Science',
      country: 'USA',
      countryCode: 'US',
      degreeLevel: 'Master',
      intake: 'Fall 2026',
      status: 'under_review',
      logoGradient: 'gradient',
      submittedAt: DateTime(2026, 8, 15, 12, 0, 0),
      stages: [stage],
    );

    final appJson = app.toJson();
    final appRevived = Application.fromJson(appJson);
    expect(
        appRevived.id == app.id &&
            appRevived.stages.length == 1 &&
            appRevived.stages.first.tasks.length == 2 &&
            appRevived.stages.first.tasks.first.isCompleted == true,
        'Application serialization roundtrip with stages & tasks');
    expect(appRevived.currentStageIndex == 0,
        'currentStageIndex calculated correctly (0)');
    expect(appRevived.progressPercentage == 0.0,
        'progressPercentage calculated correctly (0.0)');

    // Completed stage progress
    const completedStage = ApplicationStage(
      id: 2,
      name: 'Stage 2',
      status: 'completed',
      completionDate: 'Aug 20, 2026',
      description: 'Second stage description',
      tasks: [],
    );
    final appWithCompleted = app.copyWith(stages: [completedStage]);
    expect(appWithCompleted.progressPercentage == 100.0,
        'progressPercentage calculated correctly (100.0%) when all stages completed');
  }

  // 3.3 VaultDocument Model
  {
    const doc = VaultDocument(
      id: 'doc-passport',
      documentType: 'passport',
      title: 'International Passport',
      fileName: 'passport_scan.pdf',
      fileSize: '1.5 MB',
      fileSizeBytes: 1572864,
      uploadedAt: 'Sep 01, 2026',
      status: 'verified',
      sha256Checksum: 'abcdef9876543210',
      rejectionReason: null,
    );
    final docJson = doc.toJson();
    final docRevived = VaultDocument.fromJson(docJson);
    expect(
        docRevived.id == doc.id &&
            docRevived.isUploaded == true &&
            docRevived.isVerified == true &&
            docRevived.canDelete == false &&
            docRevived.sha256Checksum == 'abcdef9876543210',
        'VaultDocument serialization and status getters (verified, non-deletable)');

    const pendingDoc = VaultDocument(
      id: 'doc-sop',
      documentType: 'sop',
      title: 'SOP',
      status: 'pending',
    );
    expect(pendingDoc.canDelete == true && !pendingDoc.isVerified,
        'VaultDocument pending status is deletable and unverified');
  }

  // 3.4 VisaStatusModel, VisaStep, VisaChecklistItem, ConsulateSlot
  {
    const visaItem = VisaChecklistItem(
        id: 'chk-1', label: 'Pay SEVIS fee', isCompleted: true);
    const visaItem2 = VisaChecklistItem(
        id: 'chk-2', label: 'File DS-160', isCompleted: false);
    const visaStep = VisaStep(
      id: 1,
      name: 'Financial Proof & I-20',
      status: 'active',
      description: 'Submit bank statement',
      checklist: [visaItem, visaItem2],
      documentGuides: ['Bank statements', 'Sponsor letter'],
    );
    const visaModel = VisaStatusModel(
      destinationCountry: 'USA',
      visaType: 'F-1 Student Visa',
      steps: [visaStep],
    );

    final visaJson = visaModel.toJson();
    final visaRevived = VisaStatusModel.fromJson(visaJson);
    expect(
        visaRevived.destinationCountry == 'USA' &&
            visaRevived.steps.length == 1 &&
            visaRevived.steps.first.checklist.length == 2 &&
            visaRevived.steps.first.documentGuides.length == 2,
        'VisaStatusModel serialization roundtrip');
    expect(visaRevived.progressPercentage == 50.0,
        'VisaStatusModel progressPercentage calculated correctly (50.0%)');

    const consulate = ConsulateSlot(
      city: 'Hyderabad',
      country: 'India',
      appointmentDate: 'Nov 12, 2026',
      availableSlots: 8,
      status: 'available',
    );
    final consulateRevived = ConsulateSlot.fromJson(consulate.toJson());
    expect(
        consulateRevived.city == 'Hyderabad' &&
            consulateRevived.availableSlots == 8 &&
            consulateRevived.status == 'available',
        'ConsulateSlot serialization roundtrip');
  }

  // 3.5 ConsultationSlot & ConsultationBooking
  {
    const slot = ConsultationSlot(slotTime: '02:30 PM', status: 'available');
    expect(
        slot.isBookable, 'ConsultationSlot isBookable is true for available');
    final slotRevived = ConsultationSlot.fromJson(slot.toJson());
    expect(slotRevived.slotTime == '02:30 PM' && slotRevived.isBookable,
        'ConsultationSlot serialization roundtrip');

    final booking = ConsultationBooking(
      id: 'cons-adv-01',
      date: DateTime(2026, 11, 20),
      slotTime: '02:30 PM',
      topic: 'University Shortlisting',
      counselorName: 'Ms. Priya Sharma',
      counselorId: 'counselor-01',
      status: 'confirmed',
      meetingLink: 'https://meet.google.com/ffo-test-123',
    );
    final bookingRevived = ConsultationBooking.fromJson(booking.toJson());
    expect(
        bookingRevived.id == booking.id &&
            bookingRevived.slotTime == '02:30 PM' &&
            bookingRevived.counselorName == 'Ms. Priya Sharma' &&
            bookingRevived.meetingLink ==
                'https://meet.google.com/ffo-test-123',
        'ConsultationBooking serialization roundtrip');
  }

  // 3.6 ReferralData, ReferralReward, Referee
  {
    const reward = ReferralReward(
      title: '\$100 Cash Reward',
      rewardAmount: '\$100',
      description: 'Earned when referee enrolls',
      isUnlocked: true,
    );
    const referee = Referee(
      name: 'Rohan Mehra',
      university: 'University of Toronto',
      status: 'Enrolled',
      dateJoined: 'Sep 05, 2026',
    );
    const referral = ReferralData(
      referralCode: 'ARYAN2026',
      referralUrl: 'https://ffoverseas.in/ref/ARYAN2026',
      totalFriendsReferred: 5,
      applicationsSubmitted: 3,
      totalRewardsEarned: 300.0,
      pendingRewards: 200.0,
      rewards: [reward],
      referees: [referee],
    );

    final refRevived = ReferralData.fromJson(referral.toJson());
    expect(
        refRevived.referralCode == 'ARYAN2026' &&
            refRevived.rewards.length == 1 &&
            refRevived.rewards.first.isUnlocked == true &&
            refRevived.referees.length == 1 &&
            refRevived.referees.first.name == 'Rohan Mehra',
        'ReferralData serialization roundtrip with rewards and referees');
  }

  // 3.7 ChatMessage & PriorityActionItem
  {
    final msg = ChatMessage(
      id: 'msg-adv-100',
      threadType: 'ai',
      senderId: 'ai-counselor',
      senderName: 'Fly & Flourish AI',
      senderRole: 'ai',
      content: 'Here is your scholarship estimate',
      timestamp: DateTime(2026, 10, 15, 14, 30, 0),
      isRead: true,
      embeddedWidgetType: 'scholarship_calculator',
      widgetPayload: const {'amount': 25000, 'currency': 'CAD'},
    );
    final msgRevived = ChatMessage.fromJson(msg.toJson());
    expect(
        msgRevived.id == msg.id &&
            msgRevived.embeddedWidgetType == 'scholarship_calculator' &&
            msgRevived.widgetPayload?['amount'] == 25000,
        'ChatMessage serialization roundtrip with embedded widgets');

    const action = PriorityActionItem(
      id: 'act-doc-01',
      title: 'Upload Official Transcripts',
      description: 'Your university requires official transcripts',
      badge: 'REQUIRED',
      badgeColorToken: 'amber',
      actionRoute: '/vault',
      isCompleted: false,
    );
    final actionRevived = PriorityActionItem.fromJson(action.toJson());
    expect(
        actionRevived.id == action.id &&
            actionRevived.badge == 'REQUIRED' &&
            actionRevived.actionRoute == '/vault' &&
            actionRevived.isCompleted == false,
        'PriorityActionItem serialization roundtrip');
  }

  // ===========================================================================
  // SECTION 4: Persistence Across Store Restarts
  // ===========================================================================
  print('\n--- [SECTION 4] Persistence Across Store Restarts ---');
  {
    // Initialize store 1 with shared_preferences
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    final store1 = MockDataStore(
        prefs: sharedPrefs, config: const MockLatencyConfig.zero());

    // Make mutations in store 1:
    // 1. Toggle McGill into shortlists (or out of shortlists)
    final initiallyMcgillShort = await store1.isShortlisted('uni-mcgill');
    await store1.toggleShortlist('uni-mcgill');
    expect(await store1.isShortlisted('uni-mcgill') == !initiallyMcgillShort,
        'Store 1 toggles McGill shortlist');

    // 2. Upload document in store 1
    await store1.uploadDocument(
      docId: 'financial',
      fileName: 'Bank_Statement_Oct2026.pdf',
      fileSizeBytes: 3145728, // 3 MB
    );

    // 3. Book consultation in store 1
    final consDate = DateTime(2026, 12, 1);
    await store1.bookConsultation(
      date: consDate,
      slotTime: '04:00 PM',
      counselorId: 'counselor-sarah-01',
      topic: 'Persistence Verification',
    );

    // 4. Send chat message in store 1
    await store1.sendMessage(
      threadType: 'counselor',
      content: 'Hello Ms. Priya, persistence test message!',
    );

    // Simulate APP RESTART: Instantiate store 2 pointing to the SAME SharedPreferences
    final store2 = MockDataStore(
        prefs: sharedPrefs, config: const MockLatencyConfig.zero());

    // Verify mutations survived in store 2:
    // 1. Shortlist state preserved
    expect(await store2.isShortlisted('uni-mcgill') == !initiallyMcgillShort,
        'Store 2 (restarted): McGill shortlist state preserved');

    // 2. Document upload preserved
    final store2Docs = await store2.getDocuments();
    final financialDoc =
        store2Docs.firstWhere((d) => d.documentType == 'financial');
    expect(
        financialDoc.status == 'pending' &&
            financialDoc.fileName == 'Bank_Statement_Oct2026.pdf',
        'Store 2 (restarted): Document upload and status preserved');

    // 3. Consultation booking preserved
    final store2Bookings = await store2.getBookedConsultations();
    expect(
        store2Bookings.any((b) =>
            b.slotTime == '04:00 PM' && b.topic == 'Persistence Verification'),
        'Store 2 (restarted): Consultation booking record preserved');

    // 4. Chat history preserved
    final store2CounselorMsgs =
        await store2.getMessages(threadType: 'counselor');
    expect(
        store2CounselorMsgs.any(
            (m) => m.content == 'Hello Ms. Priya, persistence test message!'),
        'Store 2 (restarted): Counselor chat history preserved');

    // 5. Test resetToDefaults() restores pristine seed state
    await store2.resetToDefaults();
    expect(await store2.isShortlisted('uni-mcgill') == initiallyMcgillShort,
        'Store 2 resetToDefaults(): McGill shortlist reverted to seed default');
  }

  // ===========================================================================
  // SUMMARY REPORT
  // ===========================================================================
  print('\n================================================================');
  print('=== ADVERSARIAL STRESS TEST SUITE SUMMARY ===');
  print('================================================================');
  print('Total Assertions Checked : $totalAssertions');
  print('Passed Assertions        : $passedAssertions');
  print('Failed Assertions        : $failedAssertions');

  if (failedAssertions > 0) {
    print('\nFAILURES RECORDED:');
    for (final f in failures) {
      print('  ❌ $f');
    }
    throw StateError(
        '$failedAssertions assertions failed during stress testing!');
  } else {
    print(
        '\n🎉 ALL $totalAssertions ADVERSARIAL STRESS TEST ASSERTIONS PASSED! 🎉');
  }
}
