import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/mock_data_store.dart';
import '../../../../core/storage/mock_data_store_provider.dart';

/// Provider for [VaultRepository].
final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  final dataStore = ref.watch(mockDataStoreProvider);
  return VaultRepository(dataStore: dataStore);
});

/// Repository handling all Document Vault data operations with MockDataStore.
class VaultRepository {
  final IMockDataStore _dataStore;

  const VaultRepository({required IMockDataStore dataStore})
      : _dataStore = dataStore;

  /// Fetches all vault documents.
  Future<List<VaultDocument>> getDocuments() async {
    return await _dataStore.getDocuments();
  }

  /// Uploads a document into the vault with simulated size and metadata.
  Future<VaultDocument> uploadDocument({
    required String docId,
    required String fileName,
    required int fileSizeBytes,
    String? mimeType,
  }) async {
    return await _dataStore.uploadDocument(
      docId: docId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
    );
  }

  /// Deletes a pending or rejected document. Throws StateError if document is verified.
  Future<void> deleteDocument(String docId) async {
    await _dataStore.deleteDocument(docId);
  }

  /// Counselor verification simulation (admin approval).
  Future<void> verifyDocument(String docId) async {
    await _dataStore.verifyDocument(docId);
  }
}
