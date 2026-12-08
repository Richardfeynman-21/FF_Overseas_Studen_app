/// Document Vault domain model for FF Overseas Student Portal.
class VaultDocument {
  final String id;
  final String
      documentType; // 'passport', 'transcripts', 'sop', 'lor', 'financial', 'english', 'photos'
  final String title;
  final String? fileName;
  final String? fileSize;
  final int? fileSizeBytes;
  final String? uploadedAt;
  final String status; // 'verified', 'pending', 'rejected', 'not_uploaded'
  final String? sha256Checksum;
  final String? rejectionReason;

  const VaultDocument({
    required this.id,
    required this.documentType,
    required this.title,
    this.fileName,
    this.fileSize,
    this.fileSizeBytes,
    this.uploadedAt,
    required this.status,
    this.sha256Checksum,
    this.rejectionReason,
  });

  bool get isUploaded => status != 'not_uploaded';
  bool get isVerified => status == 'verified';
  bool get canDelete => status == 'pending' || status == 'rejected';

  factory VaultDocument.fromJson(Map<String, dynamic> json) => VaultDocument(
        id: json['id'] as String,
        documentType: json['documentType'] as String,
        title: json['title'] as String,
        fileName: json['fileName'] as String?,
        fileSize: json['fileSize'] as String?,
        fileSizeBytes: json['fileSizeBytes'] as int?,
        uploadedAt: json['uploadedAt'] as String?,
        status: json['status'] as String,
        sha256Checksum: json['sha256Checksum'] as String?,
        rejectionReason: json['rejectionReason'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'documentType': documentType,
        'title': title,
        'fileName': fileName,
        'fileSize': fileSize,
        'fileSizeBytes': fileSizeBytes,
        'uploadedAt': uploadedAt,
        'status': status,
        'sha256Checksum': sha256Checksum,
        'rejectionReason': rejectionReason,
      };

  VaultDocument copyWith({
    String? id,
    String? documentType,
    String? title,
    String? fileName,
    String? fileSize,
    int? fileSizeBytes,
    String? uploadedAt,
    String? status,
    String? sha256Checksum,
    String? rejectionReason,
  }) =>
      VaultDocument(
        id: id ?? this.id,
        documentType: documentType ?? this.documentType,
        title: title ?? this.title,
        fileName: fileName ?? this.fileName,
        fileSize: fileSize ?? this.fileSize,
        fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
        uploadedAt: uploadedAt ?? this.uploadedAt,
        status: status ?? this.status,
        sha256Checksum: sha256Checksum ?? this.sha256Checksum,
        rejectionReason: rejectionReason ?? this.rejectionReason,
      );
}
