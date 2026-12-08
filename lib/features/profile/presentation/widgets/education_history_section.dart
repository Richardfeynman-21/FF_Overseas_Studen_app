import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/models/profile_models.dart';
import 'education_entry_dialog.dart';

class EducationHistorySection extends StatelessWidget {
  final List<EducationItemModel> educationList;
  final bool isSaving;
  final Function(EducationItemModel item) onAdd;
  final Function(EducationItemModel item) onUpdate;
  final Function(String id) onDelete;
  final VoidCallback onContinue;

  const EducationHistorySection({
    super.key,
    required this.educationList,
    this.isSaving = false,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
    required this.onContinue,
  });

  void _showAddDialog(BuildContext context) async {
    final result = await showDialog<EducationItemModel>(
      context: context,
      builder: (_) => const EducationEntryDialog(),
    );
    if (result != null) {
      onAdd(result);
    }
  }

  void _showEditDialog(BuildContext context, EducationItemModel item) async {
    final result = await showDialog<EducationItemModel>(
      context: context,
      builder: (_) => EducationEntryDialog(initialItem: item),
    );
    if (result != null) {
      onUpdate(result);
    }
  }

  void _confirmDelete(BuildContext context, EducationItemModel item) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Remove Education Record?'),
        content: Text(
          'Are you sure you want to remove "${item.institutionName}" from your profile?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: AppColors.statusError,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              onDelete(item.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Academic Background',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () => _showAddDialog(context),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add School'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                backgroundColor:
                    isDark ? AppColors.sapphireBright : AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (educationList.isEmpty)
          GlassCard(
            enableBlur: false,
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Icon(
                  Icons.school_outlined,
                  size: 40,
                  color: AppColors.textMutedLight,
                ),
                const SizedBox(height: 12),
                Text(
                  'No Education History Added Yet',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add high school, undergraduate, or diploma credentials to enhance your university profile.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _showAddDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add First School'),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: educationList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = educationList[index];
              return _buildEducationCard(context, item, isDark);
            },
          ),

        const SizedBox(height: 24),

        // Save & Continue Button
        GlassButton(
          label: isSaving ? 'Saving...' : 'Save & Continue to Scores',
          trailingIcon: Icons.arrow_forward_rounded,
          isLoading: isSaving,
          onPressed: isSaving ? null : onContinue,
        ),
      ],
    );
  }

  Widget _buildEducationCard(
    BuildContext context,
    EducationItemModel item,
    bool isDark,
  ) {
    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.institutionName,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.degreeLevel} · ${item.fieldOfStudy}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    color: AppColors.primary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _showEditDialog(context, item),
                    tooltip: 'Edit record',
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    color: AppColors.statusError,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _confirmDelete(context, item),
                    tooltip: 'Delete record',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildTag(
                'Grade: ${item.gradeScore}',
                AppColors.primary,
                isDark,
              ),
              _buildTag(
                '${item.startYear} - ${item.graduationYear}',
                AppColors.secondary,
                isDark,
              ),
              if (item.country.isNotEmpty)
                _buildTag(
                  item.country,
                  Colors.blueGrey,
                  isDark,
                ),
              if (item.hasCertificate)
                _buildTag(
                  '✓ Certificate Ready',
                  AppColors.trustTeal,
                  isDark,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.0,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : color,
        ),
      ),
    );
  }
}
