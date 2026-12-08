import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/animated_gradient_backdrop.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_chip.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/vault_provider.dart';
import '../widgets/document_preview_sheet.dart';
import '../widgets/upload_simulation_modal.dart';
import '../widgets/vault_conic_progress.dart';
import '../widgets/vault_document_card.dart';

/// Document Vault main screen displaying mandatory checklist items,
/// conic verification progress, category/status filters, and floating Upload CTA.
class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  String _selectedFilter = 'All';
  bool _isUploadModalOpen = false;

  static const List<String> _filters = [
    'All',
    'Verified',
    'Pending',
    'Missing',
    'Academic',
    'Identity',
    'Financial',
    'Test Scores',
  ];

  bool _matchesFilter(VaultDocument doc) {
    final t = '${doc.documentType} ${doc.title}'.toLowerCase();
    switch (_selectedFilter) {
      case 'All':
        return true;
      case 'Verified':
        return doc.status == 'verified';
      case 'Pending':
        return doc.status == 'pending' || doc.status == 'rejected';
      case 'Missing':
        return doc.status == 'not_uploaded';
      case 'Academic':
        return t.contains('transcript') ||
            t.contains('degree') ||
            t.contains('sop') ||
            t.contains('lor') ||
            t.contains('resume');
      case 'Identity':
        return t.contains('passport') || t.contains('id') || t.contains('photo');
      case 'Financial':
        return t.contains('bank') ||
            t.contains('loan') ||
            t.contains('sponsor') ||
            t.contains('financial');
      case 'Test Scores':
        return t.contains('ielts') ||
            t.contains('toefl') ||
            t.contains('gre') ||
            t.contains('gmat') ||
            t.contains('english') ||
            t.contains('language');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vaultProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredDocs = state.documents.where(_matchesFilter).toList();
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final fabBottom = math.max(bottomInset, 12.0) + 12.0;
    final listBottomPadding = math.max(bottomInset, 12.0) + 96.0;

    return AnimatedGradientBackdrop(
      child: AutoHideGlassScaffold(
        appBar: GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: false,
          title: 'Document Vault',
          subtitle: '${state.verifiedCount} of ${state.totalCount} verified',
          trailingActions: [
            IconButton(
              icon: Icon(
                Icons.upload_file_rounded,
                color: isDark
                    ? AppColors.secondaryLight
                    : AppColors.secondaryDark,
                size: 22,
              ),
              onPressed: () => _openUploadModal(context, ref),
              tooltip: 'Upload Document',
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ],
        ),
        body: state.isLoading
            ? ListView(
                padding: EdgeInsets.fromLTRB(16, 12, 16, listBottomPadding),
                children: const [
                  GlassSkeletonCard(height: 150),
                  SizedBox(height: 14),
                  GlassSkeletonCard(height: 110),
                  SizedBox(height: 12),
                  GlassSkeletonCard(height: 110),
                ],
              )
            : Stack(
                children: [
                  SwooshRefreshIndicator(
                    onRefresh: () =>
                        ref.read(vaultProvider.notifier).loadDocuments(),
                    child: ListView(
                      padding:
                          EdgeInsets.only(top: 10, bottom: listBottomPadding),
                      children: [
                        // Encrypted Storage eyebrow
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.secondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'ENCRYPTED STORAGE',
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Conic / Circular Progress Hero Card
                        VaultConicProgress(
                          verifiedCount: state.verifiedCount,
                          totalCount: state.totalCount,
                          pendingCount: state.pendingCount,
                          rejectedCount: state.rejectedCount,
                          notUploadedCount: state.notUploadedCount,
                        ),

                        const SizedBox(height: 8),

                        // Security Assurance Banner
                        GlassCard(
                          enableBlur: false,
                          borderRadius: DesignTokens.radiusCard,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                size: 18,
                                color: isDark
                                    ? AppColors.trustTealBright
                                    : AppColors.trustTealDark,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '256-bit AES Encrypted Dossier. Verified documents are locked to preserve audit integrity.',
                                  style: AppTextStyles.caption.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Category & Status Filter Chips
                        SizedBox(
                          height: 44,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: DesignTokens.space16,
                            ),
                            itemCount: _filters.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final filter = _filters[index];
                              return GlassChip(
                                label: filter,
                                isSelected: _selectedFilter == filter,
                                onTap: () =>
                                    setState(() => _selectedFilter = filter),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Mandatory Checklist Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'MANDATORY DOCUMENTS CHECKLIST',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.textMutedDark
                                        : AppColors.textMutedLight,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${filteredDocs.length} Items',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Documents Checklist
                        if (filteredDocs.isEmpty)
                          GlassEmptyState(
                            icon: Icons.folder_open_rounded,
                            title: 'No Matching Documents',
                            message:
                                'No documents match the $_selectedFilter filter.',
                            actionLabel: 'Show All Documents',
                            onAction: () =>
                                setState(() => _selectedFilter = 'All'),
                          )
                        else
                          ...filteredDocs.map(
                            (doc) => VaultDocumentCard(
                              document: doc,
                              onPreview: () => _openPreviewSheet(context, doc),
                              onUpload: () => _openUploadModal(
                                context,
                                ref,
                                docId: doc.id,
                                docTitle: doc.title,
                              ),
                              onDelete: () => _confirmDelete(context, ref, doc),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Floating 'Upload Document' pill CTA above the bottom nav bar
                  if (!_isUploadModalOpen)
                    Positioned(
                      right: 16,
                      bottom: fabBottom,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _openUploadModal(context, ref),
                          borderRadius:
                              BorderRadius.circular(DesignTokens.radiusPill),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.sapphireBright
                                  : AppColors.sapphireBlue,
                              borderRadius:
                                  BorderRadius.circular(DesignTokens.radiusPill),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.sapphireBlue
                                      .withValues(alpha: 0.32),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Upload Document',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  void _openPreviewSheet(BuildContext context, VaultDocument document) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DocumentPreviewSheet(document: document),
    );
  }

  Future<void> _openUploadModal(
    BuildContext context,
    WidgetRef ref, {
    String? docId,
    String? docTitle,
  }) async {
    if (_isUploadModalOpen) return;
    setState(() => _isUploadModalOpen = true);
    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.cardDark
            : AppColors.cardLight,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.radiusSheet),
          ),
        ),
        builder: (ctx) => UploadSimulationModal(
          initialDocId: docId,
          initialTitle: docTitle,
          onUpload: ({
            required docId,
            required fileName,
            required fileSizeBytes,
            mimeType,
            onProgressUpdate,
          }) async {
            await ref.read(vaultProvider.notifier).uploadDocument(
                  docId: docId,
                  fileName: fileName,
                  fileSizeBytes: fileSizeBytes,
                  mimeType: mimeType,
                  onProgressUpdate: onProgressUpdate,
                );
          },
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadModalOpen = false);
      }
    }
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    VaultDocument document,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text(
          'Are you sure you want to remove "${document.title}"? You can re-upload a replacement file anytime before counselor audit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await ref
                    .read(vaultProvider.notifier)
                    .deleteDocument(document.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Removed ${document.title} from vault.'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$e'),
                      backgroundColor: AppColors.statusError,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: AppColors.statusError,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
