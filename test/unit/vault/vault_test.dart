import 'package:flutter_test/flutter_test.dart';
import 'package:ff_overseas_student/core/storage/mock_data_store.dart';
import 'package:ff_overseas_student/features/vault/data/repositories/vault_repository.dart';
import 'package:ff_overseas_student/features/vault/presentation/providers/vault_provider.dart';

void main() {
  group('Document Vault Unit Tests', () {
    late MockDataStore dataStore;
    late VaultRepository repository;
    late VaultNotifier notifier;

    setUp(() async {
      dataStore = MockDataStore(
        prefs: null,
        config: const MockLatencyConfig.zero(),
      );
      repository = VaultRepository(dataStore: dataStore);
      notifier = VaultNotifier(repository: repository);
      await notifier.loadDocuments();
    });

    test('Loads 7 mandatory documents with correct initial statuses', () {
      expect(notifier.state.totalCount, 7);
      expect(notifier.state.verifiedCount, 3);
      expect(notifier.state.pendingCount, 2);
      expect(notifier.state.notUploadedCount, 2);
      expect(notifier.state.rejectedCount, 0);
      expect(notifier.state.verifiedPercentage, 43); // 3/7 = 42.8% -> 43%
    });

    test('Simulates 4-stage document upload and updates state with metadata',
        () async {
      final doc = notifier.state.documents.firstWhere((d) => d.id == 'doc-lor');
      expect(doc.status, 'not_uploaded');

      final progressSteps = <double>[];
      await notifier.uploadDocument(
        docId: 'doc-lor',
        fileName: 'Aryan_LOR_Prof_Sharma.pdf',
        fileSizeBytes: 1258291,
        onProgressUpdate: (progress, message) {
          progressSteps.add(progress);
        },
      );

      // Verify progress steps occurred
      expect(progressSteps, containsAll([0.10, 0.40, 0.80, 1.0]));

      // Verify document in updated state
      final updatedDoc =
          notifier.state.documents.firstWhere((d) => d.id == 'doc-lor');
      expect(updatedDoc.status, 'pending');
      expect(updatedDoc.fileName, 'Aryan_LOR_Prof_Sharma.pdf');
      expect(updatedDoc.fileSize, '1.2 MB');
      expect(updatedDoc.sha256Checksum, isNotNull);
      expect(updatedDoc.uploadedAt, isNotNull);

      // Pending count should increase from 2 to 3
      expect(notifier.state.pendingCount, 3);
      expect(notifier.state.notUploadedCount, 1);
    });

    test('Prevents deleting verified documents by throwing StateError',
        () async {
      final passport =
          notifier.state.documents.firstWhere((d) => d.id == 'doc-passport');
      expect(passport.status, 'verified');
      expect(passport.canDelete, isFalse);

      expect(
        () => notifier.deleteDocument('doc-passport'),
        throwsA(isA<StateError>()),
      );
    });

    test('Allows deleting pending documents and resets to not_uploaded',
        () async {
      final sop = notifier.state.documents.firstWhere((d) => d.id == 'doc-sop');
      expect(sop.status, 'pending');
      expect(sop.canDelete, isTrue);

      await notifier.deleteDocument('doc-sop');

      final updatedSop =
          notifier.state.documents.firstWhere((d) => d.id == 'doc-sop');
      expect(updatedSop.status, 'not_uploaded');
      expect(updatedSop.isUploaded, isFalse);
    });

    test('Counselor verification changes status from pending to verified',
        () async {
      await notifier.verifyDocument('doc-sop');

      final verifiedSop =
          notifier.state.documents.firstWhere((d) => d.id == 'doc-sop');
      expect(verifiedSop.status, 'verified');
      expect(verifiedSop.isVerified, isTrue);
      expect(verifiedSop.canDelete, isFalse);
      expect(notifier.state.verifiedCount, 4);
    });
  });
}
