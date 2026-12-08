import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/models.dart';
import '../../data/repositories/vault_repository.dart';
import 'vault_state.dart';

/// Provider for [VaultNotifier].
final vaultProvider = StateNotifierProvider<VaultNotifier, VaultState>((ref) {
  final repository = ref.watch(vaultRepositoryProvider);
  return VaultNotifier(repository: repository)..loadDocuments();
});

/// StateNotifier managing Document Vault checklist, simulated uploads, and deletions.
class VaultNotifier extends StateNotifier<VaultState> {
  final VaultRepository _repository;

  VaultNotifier({required VaultRepository repository})
      : _repository = repository,
        super(const VaultState());

  /// Loads all documents from repository.
  Future<void> loadDocuments() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final docs = await _repository.getDocuments();
      state = state.copyWith(
        isLoading: false,
        documents: docs,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load documents: $e',
      );
    }
  }

  /// Performs animated multi-stage simulated upload (10% -> 40% -> 80% -> 100%) and persists to MockDataStore.
  Future<VaultDocument> uploadDocument({
    required String docId,
    required String fileName,
    required int fileSizeBytes,
    String? mimeType,
    void Function(double progress, String statusMessage)? onProgressUpdate,
  }) async {
    state = state.copyWith(
      isUploading: true,
      uploadingDocId: docId,
      uploadProgress: 0.10,
    );
    onProgressUpdate?.call(0.10, 'Encrypting document payload with AES-256...');

    try {
      // Stage 1 -> 2: SHA-256 Checksum generation
      await Future.delayed(const Duration(milliseconds: 250));
      state = state.copyWith(uploadProgress: 0.40);
      onProgressUpdate?.call(
          0.40, 'Generating cryptographic SHA-256 checksum...');

      // Stage 2 -> 3: Transmitting to server
      await Future.delayed(const Duration(milliseconds: 250));
      state = state.copyWith(uploadProgress: 0.80);
      onProgressUpdate?.call(0.80, 'Uploading to FF Overseas secure vault...');

      // Stage 3 -> 4: Persisting
      final uploadedDoc = await _repository.uploadDocument(
        docId: docId,
        fileName: fileName,
        fileSizeBytes: fileSizeBytes,
        mimeType: mimeType,
      );

      state = state.copyWith(uploadProgress: 1.0);
      onProgressUpdate?.call(
          1.0, 'Upload verified & submitted for admin review!');
      await Future.delayed(const Duration(milliseconds: 150));

      final updatedDocs = await _repository.getDocuments();
      state = state.copyWith(
        isUploading: false,
        uploadingDocId: null,
        uploadProgress: 0.0,
        documents: updatedDocs,
      );

      return uploadedDoc;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        uploadingDocId: null,
        uploadProgress: 0.0,
        errorMessage: 'Upload failed: $e',
      );
      rethrow;
    }
  }

  /// Deletes a document if status is pending or rejected. Throws StateError if verified.
  Future<void> deleteDocument(String docId) async {
    final doc = state.documents.where((d) => d.id == docId).firstOrNull;
    if (doc != null && doc.status == 'verified') {
      throw StateError(
          'Cannot delete verified document. It is locked by admin.');
    }

    try {
      await _repository.deleteDocument(docId);
      final refreshed = await _repository.getDocuments();
      state = state.copyWith(documents: refreshed);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete document: $e');
      rethrow;
    }
  }

  /// Simulates counselor/admin verification for testing/demo.
  Future<void> verifyDocument(String docId) async {
    try {
      await _repository.verifyDocument(docId);
      final refreshed = await _repository.getDocuments();
      state = state.copyWith(documents: refreshed);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to verify document: $e');
    }
  }
}
