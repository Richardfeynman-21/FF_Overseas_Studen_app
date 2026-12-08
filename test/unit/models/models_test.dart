import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/models/models.dart';

void main() {
  group('University and Course Domain Models', () {
    test('University fromJson and toJson preserves all fields', () {
      final uni = University(
        id: 'test-uni',
        name: 'Test University',
        shortName: 'TestU',
        country: 'Canada',
        countryCode: 'CA',
        city: 'Toronto',
        ranking: 'QS #10',
        rankingNumeric: 10,
        tuitionRange: 'CAD \$40,000 / yr',
        minTuition: 40000,
        maxTuition: 50000,
        currency: 'CAD',
        scholarship: 'Up to \$20,000',
        acceptanceRate: '25%',
        acceptanceRateNumeric: 0.25,
        logoGradient: 'from-blue to-teal',
        programsCount: 15,
        courses: const [
          Course(
            id: 'c1',
            universityId: 'test-uni',
            courseName: 'Computer Science',
            field: 'CS',
            degreeLevel: 'Master',
            duration: '2 Years',
            tuition: 'CAD \$40,000',
            scholarship: '\$5,000',
            intake: 'Fall 2026',
            ieltsScore: '7.0',
            greRequired: 'Optional',
            acceptanceRate: '20%',
          ),
        ],
      );

      final json = uni.toJson();
      final revived = University.fromJson(json);

      expect(revived.id, uni.id);
      expect(revived.name, uni.name);
      expect(revived.countryCode, 'CA');
      expect(revived.rankingNumeric, 10);
      expect(revived.courses.length, 1);
      expect(revived.courses.first.courseName, 'Computer Science');

      final copied = uni.copyWith(name: 'Updated University');
      expect(copied.name, 'Updated University');
      expect(copied.id, uni.id);
    });
  });

  group('Application and Stage Domain Models', () {
    test('Application progressPercentage and currentStageIndex calculation',
        () {
      final app = Application(
        id: 'app-test',
        universityId: 'uni-1',
        universityName: 'Uni 1',
        programName: 'Program 1',
        country: 'USA',
        countryCode: 'US',
        degreeLevel: 'Master',
        intake: 'Fall 2026',
        status: 'under_review',
        logoGradient: 'gradient',
        submittedAt: DateTime(2026, 6, 1),
        stages: const [
          ApplicationStage(
            id: 1,
            name: 'Stage 1',
            status: 'completed',
            completionDate: 'Jun 01',
            description: 'Desc 1',
            tasks: [StageTask(id: 't1', label: 'Task 1', isCompleted: true)],
          ),
          ApplicationStage(
            id: 2,
            name: 'Stage 2',
            status: 'completed',
            completionDate: 'Jun 05',
            description: 'Desc 2',
            tasks: [StageTask(id: 't2', label: 'Task 2', isCompleted: true)],
          ),
          ApplicationStage(
            id: 3,
            name: 'Stage 3',
            status: 'current',
            completionDate: '',
            description: 'Desc 3',
            tasks: [
              StageTask(id: 't3', label: 'Task 3', isCompleted: false),
            ],
          ),
          ApplicationStage(
            id: 4,
            name: 'Stage 4',
            status: 'pending',
            completionDate: '',
            description: 'Desc 4',
            tasks: [],
          ),
        ],
      );

      expect(app.currentStageIndex, 2);
      expect(app.progressPercentage, 50.0);

      final json = app.toJson();
      final revived = Application.fromJson(json);
      expect(revived.id, app.id);
      expect(revived.stages.length, 4);
    });
  });

  group('VaultDocument Domain Model', () {
    test('VaultDocument status getters and JSON roundtrip', () {
      const verifiedDoc = VaultDocument(
        id: 'doc-pass',
        documentType: 'passport',
        title: 'Passport Copy',
        fileName: 'pass.pdf',
        fileSize: '1.2 MB',
        fileSizeBytes: 1258291,
        uploadedAt: 'Jun 10, 2026',
        status: 'verified',
        sha256Checksum: 'abcdef123456',
      );

      expect(verifiedDoc.isUploaded, isTrue);
      expect(verifiedDoc.isVerified, isTrue);
      expect(verifiedDoc.canDelete, isFalse);

      const notUploadedDoc = VaultDocument(
        id: 'doc-lor',
        documentType: 'lor',
        title: 'LOR',
        status: 'not_uploaded',
      );

      expect(notUploadedDoc.isUploaded, isFalse);
      expect(notUploadedDoc.isVerified, isFalse);

      const pendingDoc = VaultDocument(
        id: 'doc-sop',
        documentType: 'sop',
        title: 'SOP',
        status: 'pending',
      );
      expect(pendingDoc.canDelete, isTrue);

      final json = verifiedDoc.toJson();
      final revived = VaultDocument.fromJson(json);
      expect(revived.fileName, 'pass.pdf');
      expect(revived.sha256Checksum, 'abcdef123456');
    });
  });

  group('Visa Domain Models', () {
    test('VisaStatusModel progress calculation and step serialization', () {
      final visa = VisaStatusModel(
        destinationCountry: 'USA',
        visaType: 'F-1 Student Visa',
        steps: const [
          VisaStep(
            id: 1,
            name: 'Step 1',
            status: 'completed',
            description: 'Desc',
            checklist: [
              VisaChecklistItem(id: 'c1', label: 'Item 1', isCompleted: true),
              VisaChecklistItem(id: 'c2', label: 'Item 2', isCompleted: true),
            ],
          ),
          VisaStep(
            id: 2,
            name: 'Step 2',
            status: 'active',
            description: 'Desc 2',
            checklist: [
              VisaChecklistItem(id: 'c3', label: 'Item 3', isCompleted: false),
              VisaChecklistItem(id: 'c4', label: 'Item 4', isCompleted: false),
            ],
          ),
        ],
      );

      expect(visa.progressPercentage, 50.0);

      const slot = ConsulateSlot(
        city: 'New Delhi',
        country: 'India',
        appointmentDate: 'Oct 28, 2026',
        availableSlots: 14,
        status: 'available',
      );
      expect(slot.city, 'New Delhi');
      expect(ConsulateSlot.fromJson(slot.toJson()).availableSlots, 14);
    });
  });

  group('Consultation and Referral Domain Models', () {
    test(
        'ConsultationSlot bookable logic and ConsultationBooking serialization',
        () {
      const avail = ConsultationSlot(slotTime: '11:00 AM', status: 'available');
      const booked =
          ConsultationSlot(slotTime: '02:00 PM', status: 'fully_booked');

      expect(avail.isBookable, isTrue);
      expect(booked.isBookable, isFalse);

      final booking = ConsultationBooking(
        id: 'cons-1',
        date: DateTime(2026, 10, 20),
        slotTime: '11:00 AM',
        topic: 'Visa Prep',
        counselorName: 'Ms. Priya Sharma',
        counselorId: 'c1',
        status: 'confirmed',
        meetingLink: 'https://meet.google.com/test',
      );

      final json = booking.toJson();
      final revived = ConsultationBooking.fromJson(json);
      expect(revived.id, 'cons-1');
      expect(revived.slotTime, '11:00 AM');
    });

    test('ReferralData serialization', () {
      const ref = ReferralData(
        referralCode: 'CODE123',
        referralUrl: 'https://test/ref',
        totalFriendsReferred: 3,
        applicationsSubmitted: 2,
        totalRewardsEarned: 200,
        pendingRewards: 100,
        rewards: [
          ReferralReward(
            title: '\$100 Cash',
            rewardAmount: '\$100',
            description: 'Desc',
            isUnlocked: true,
          ),
        ],
        referees: [
          Referee(
            name: 'Student A',
            university: 'U of T',
            status: 'Applied',
            dateJoined: 'May 01',
          ),
        ],
      );

      final json = ref.toJson();
      final revived = ReferralData.fromJson(json);
      expect(revived.referralCode, 'CODE123');
      expect(revived.rewards.length, 1);
      expect(revived.referees.first.name, 'Student A');
    });
  });

  group('ChatMessage Domain Model', () {
    test('ChatMessage properties, embedded widgets, and role detection', () {
      final msg = ChatMessage(
        id: 'm1',
        threadType: 'ai',
        senderId: 'stu-1',
        senderName: 'Aryan',
        senderRole: 'student',
        content: 'Help with visa',
        timestamp: DateTime(2026, 10, 15, 10, 30),
        isRead: true,
        embeddedWidgetType: 'visa_guide',
        widgetPayload: const {'score': 60},
      );

      expect(msg.isFromStudent, isTrue);
      expect(msg.embeddedWidgetType, 'visa_guide');
      expect(msg.widgetPayload?['score'], 60);

      final json = msg.toJson();
      final revived = ChatMessage.fromJson(json);
      expect(revived.content, 'Help with visa');
      expect(revived.embeddedWidgetType, 'visa_guide');
    });
  });
}
