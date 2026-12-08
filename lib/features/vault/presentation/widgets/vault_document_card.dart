import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Liquid Glass card component representing an individual document item in the Vault checklist.
class VaultDocumentCard extends StatelessWidget {
  final VaultDocument document;
  final VoidCallback onPreview;
  final VoidCallback onUpload;
  final VoidCallback onDelete;

  const VaultDocumentCard({
    super.key,
    required this.document,
    required this.onPreview,
    required this.onUpload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isVerified = document.status == 'verified';
    final isPending = document.status == 'pending';
    final isRejected = document.status == 'rejected';
    final isUploaded = document.isUploaded;

    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      borderColor: isVerified
          ? AppColors.trustTeal.withValues(alpha: 0.35)
          : isPending
              ? AppColors.secondary.withValues(alpha: 0.35)
              : isRejected
                  ? AppColors.statusError.withValues(alpha: 0.35)
                  : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Document icon pill + Title/Subtitle + StatusBadge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDocIcon(document.documentType, document.status, isDark),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      document.fileName ??
                          'Mandatory requirement for application & visa filing',
                      style: AppTextStyles.caption.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                status: document.status,
                size: StatusBadgeSize.small,
                customLabel: document.status == 'not_uploaded' ? 'Missing' : null,
              ),
            ],
          ),

          if (isUploaded) ...[
            const SizedBox(height: 12),
            Divider(
              height: 1,
              thickness: 0.8,
              color: isDark
                  ? AppColors.borderDark.withValues(alpha: 0.7)
                  : AppColors.borderLight.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 10),

            // Metadata row: file size, uploaded date, and SHA-256 badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (document.fileSize != null) ...[
                      Icon(
                        Icons.data_usage_rounded,
                        size: 13,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMutedLight,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          document.fileSize!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (document.uploadedAt != null) ...[
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMutedLight,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          document.uploadedAt!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (document.sha256Checksum != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceSecondaryDark
                          : AppColors.surfaceSecondaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 11,
                          color: isDark
                              ? AppColors.trustTealBright
                              : AppColors.trustTealDark,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _formatChecksum(document.sha256Checksum!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 10,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.trustTealBright
                                  : AppColors.trustTealDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],

          const SizedBox(height: 10),

          // Bottom Action buttons wrap (zero overflow on 320px)
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                if (isUploaded) ...[
                  TextButton.icon(
                    onPressed: onPreview,
                    icon: const Icon(Icons.remove_red_eye_outlined, size: 16),
                    label: const Text('Preview'),
                    style: TextButton.styleFrom(
                      foregroundColor: isDark
                          ? AppColors.trustTealBright
                          : AppColors.sapphireBlue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  if (isVerified)
                    Tooltip(
                      message:
                          'Verified documents cannot be deleted as they are locked by counselor.',
                      child: TextButton.icon(
                        onPressed: () => _showLockedDialog(context),
                        icon: Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMutedLight,
                        ),
                        label: Text(
                          'Locked',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textMutedLight,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    )
                  else
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppColors.statusError,
                      ),
                      label: const Text(
                        'Delete',
                        style: TextStyle(color: AppColors.statusError),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.statusError,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: onUpload,
                    icon: const Icon(Icons.upload_file_rounded, size: 16),
                    label: const Text('Upload'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      backgroundColor:
                          isDark ? AppColors.sapphireBright : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocIcon(String docType, String status, bool isDark) {
    IconData iconData;
    Color iconColor;

    switch (docType.toLowerCase()) {
      case 'passport':
      case 'photos':
        iconData = Icons.badge_outlined;
        iconColor = isDark ? const Color(0xFF38BDF8) : AppColors.sapphireBlue;
        break;
      case 'transcripts':
      case 'transcripts_10th':
      case 'transcripts_12th':
      case 'degree':
        iconData = Icons.school_outlined;
        iconColor = isDark ? AppColors.secondaryLight : AppColors.secondaryDark;
        break;
      case 'sop':
        iconData = Icons.picture_as_pdf_outlined;
        iconColor = isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
        break;
      case 'lor':
        iconData = Icons.recommend_outlined;
        iconColor = isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED);
        break;
      case 'english':
        iconData = Icons.translate_rounded;
        iconColor =
            isDark ? AppColors.trustTealBright : AppColors.trustTealDark;
        break;
      case 'financial':
        iconData = Icons.account_balance_outlined;
        iconColor =
            isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
        break;
      default:
        iconData = Icons.description_outlined;
        iconColor = isDark ? const Color(0xFF38BDF8) : AppColors.sapphireBlue;
    }

    if (status == 'rejected') {
      iconColor = AppColors.statusError;
    }

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 21,
      ),
    );
  }

  String _formatChecksum(String hash) {
    if (hash.length > 12) {
      return 'SHA256: ${hash.substring(0, 4)}...${hash.substring(hash.length - 4)}';
    }
    return 'SHA256: $hash';
  }

  void _showLockedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_rounded, color: AppColors.trustTeal),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Document Locked',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: const Text(
          'This document has been verified and approved by your FF Overseas counselor. Verified documents cannot be modified or deleted without counselor authorization.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
