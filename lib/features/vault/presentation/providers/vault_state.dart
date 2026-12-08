import '../../../../core/models/models.dart';

/// Immutable state representing the Document Vault screen.
class VaultState {
  final bool isLoading;
  final String? errorMessage;
  final List<VaultDocument> documents;
  final bool isUploading;
  final double uploadProgress;
  final String? uploadingDocId;

  const VaultState({
    this.isLoading = false,
    this.errorMessage,
    this.documents = const [],
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.uploadingDocId,
  });

  /// Total count of all documents.
  int get totalCount => documents.length;

  /// Count of verified documents.
  int get verifiedCount =>
      documents.where((d) => d.status == 'verified').length;

  /// Count of documents pending admin review.
  int get pendingCount => documents.where((d) => d.status == 'pending').length;

  /// Count of documents rejected by admin.
  int get rejectedCount =>
      documents.where((d) => d.status == 'rejected').length;

  /// Count of documents not yet uploaded.
  int get notUploadedCount =>
      documents.where((d) => d.status == 'not_uploaded').length;

  /// Ratio of verified documents (0.0 to 1.0).
  double get verifiedRatio =>
      totalCount == 0 ? 0.0 : verifiedCount / totalCount;

  /// Percentage of verified documents (0 to 100).
  int get verifiedPercentage => (verifiedRatio * 100).round();

  VaultState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<VaultDocument>? documents,
    bool? isUploading,
    double? uploadProgress,
    String? uploadingDocId,
  }) {
    return VaultState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      documents: documents ?? this.documents,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadingDocId: uploadingDocId ?? this.uploadingDocId,
    );
  }
}
