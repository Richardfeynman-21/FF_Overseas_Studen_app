import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/text_styles.dart';

/// Category-based upload simulation modal supporting simulated file/camera pick and 4-stage progress animation.
class UploadSimulationModal extends StatefulWidget {
  final String? initialDocId;
  final String? initialTitle;
  final Future<void> Function({
    required String docId,
    required String fileName,
    required int fileSizeBytes,
    String? mimeType,
    void Function(double progress, String statusMessage)? onProgressUpdate,
  }) onUpload;

  const UploadSimulationModal({
    super.key,
    this.initialDocId,
    this.initialTitle,
    required this.onUpload,
  });

  @override
  State<UploadSimulationModal> createState() => _UploadSimulationModalState();
}

class _UploadSimulationModalState extends State<UploadSimulationModal> {
  late String _selectedCategory;
  bool _isUploading = false;
  double _progress = 0.0;
  String _statusMessage = '';

  final Map<String, String> _categories = {
    'doc-passport': 'Passport Copy (Front & Back)',
    'doc-transcripts': 'Academic Transcripts / Degree',
    'doc-sop': 'Statement of Purpose (SOP)',
    'doc-lor': 'Letters of Recommendation (LOR)',
    'doc-english': 'English Test Score (IELTS / TOEFL)',
    'doc-financial': 'Financial Proof / Bank Statement',
    'doc-photos': 'Passport Size Photographs',
  };

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialDocId ?? _categories.keys.first;
    if (!_categories.containsKey(_selectedCategory)) {
      _categories[_selectedCategory] =
          widget.initialTitle ?? 'Selected Document';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Modal Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Upload Document',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              IconButton(
                onPressed:
                    _isUploading ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Upload a PDF or scan to submit for counselor verification and university review.',
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 18),

          // Category Dropdown
          Text(
            'Document Category',
            style:
                AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.category_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _categories.entries.map((entry) {
              return DropdownMenuItem(
                value: entry.key,
                child: Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: _isUploading
                ? null
                : (val) {
                    if (val != null) {
                      setState(() => _selectedCategory = val);
                    }
                  },
          ),

          const SizedBox(height: 20),

          // If Uploading -> Show 4-Stage Progress Animation
          if (_isUploading) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceSecondaryDark
                    : AppColors.surfaceSecondaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Upload Progress',
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${(_progress * 100).round()}%',
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 8,
                      backgroundColor:
                          isDark ? AppColors.borderDark : AppColors.borderLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage,
                          style: AppTextStyles.caption.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            // Pick Options: Browse Files or Camera
            Text(
              'Select Source',
              style: AppTextStyles.labelMedium
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _simulateUpload(isCamera: false),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 8),
                      decoration: BoxDecoration(
                        color:
                            isDark ? AppColors.cardDark : AppColors.cardLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.upload_file_rounded,
                            size: 32,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Browse PDF / File',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'PDF, DOCX up to 25MB',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMutedLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _simulateUpload(isCamera: true),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 8),
                      decoration: BoxDecoration(
                        color:
                            isDark ? AppColors.cardDark : AppColors.cardLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_outlined,
                            size: 32,
                            color: AppColors.secondary,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Camera / Scan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Take photo of document',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMutedLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _simulateUpload({required bool isCamera}) async {
    setState(() {
      _isUploading = true;
      _progress = 0.10;
      _statusMessage = 'Reading payload & encrypting...';
    });

    final ext = isCamera ? 'jpg' : 'pdf';
    final categoryClean = _selectedCategory.replaceAll('doc-', '');
    final fileName = 'Aryan_${categoryClean.toUpperCase()}_2026.$ext';
    final fileSize = isCamera ? 1887436 : 2411724;

    try {
      await widget.onUpload(
        docId: _selectedCategory,
        fileName: fileName,
        fileSizeBytes: fileSize,
        mimeType: isCamera ? 'image/jpeg' : 'application/pdf',
        onProgressUpdate: (progress, message) {
          if (mounted) {
            setState(() {
              _progress = progress;
              _statusMessage = message;
            });
          }
        },
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$fileName uploaded successfully to vault!',
            ),
            backgroundColor: AppColors.trustTeal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    }
  }
}
