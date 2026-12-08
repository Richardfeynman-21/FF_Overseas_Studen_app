import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/status_badge.dart';

class _LiveStoryItem {
  final String label;
  final String title;
  final String detail;
  final String status;
  final IconData icon;
  final Color ringColor;
  final Color ringEndColor;
  final bool hasIndicatorDot;

  const _LiveStoryItem({
    required this.label,
    required this.title,
    required this.detail,
    required this.status,
    required this.icon,
    required this.ringColor,
    required this.ringEndColor,
    this.hasIndicatorDot = false,
  });
}

/// Refined gradient hairline story-ring strip for live admissions and visa updates.
class LiveUpdatesStrip extends StatelessWidget {
  const LiveUpdatesStrip({super.key});

  static const List<_LiveStoryItem> _stories = [
    _LiveStoryItem(
      label: 'Imperial',
      title: 'Imperial College London',
      detail:
          'Your MSc Computing application passed initial screening and is with the Faculty Committee.',
      status: 'under_review',
      icon: Icons.school_rounded,
      ringColor: AppColors.statusUnderReview,
      ringEndColor: AppColors.statusInfo,
      hasIndicatorDot: true,
    ),
    _LiveStoryItem(
      label: 'Visa CAS',
      title: 'Visa Readiness Milestone',
      detail:
          'Passport & IELTS scorecards verified. Financial proof review is 78% complete.',
      status: 'verified',
      icon: Icons.verified_user_rounded,
      ringColor: AppColors.trustTeal,
      ringEndColor: AppColors.trustTealBright,
    ),
    _LiveStoryItem(
      label: 'Action',
      title: 'Transcript Upload Due',
      detail:
          'Upload your latest semester transcript in the Document Vault to unlock final CAS issuance.',
      status: 'pending',
      icon: Icons.upload_file_rounded,
      ringColor: AppColors.secondary,
      ringEndColor: AppColors.secondaryLight,
      hasIndicatorDot: true,
    ),
    _LiveStoryItem(
      label: 'Toronto',
      title: 'University of Toronto',
      detail:
          'Application #FF-2025-8841 submitted and acknowledged by Graduate Admissions.',
      status: 'submitted',
      icon: Icons.send_rounded,
      ringColor: AppColors.statusInfo,
      ringEndColor: Color(0xFF22D3EE),
    ),
  ];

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
                'Live Updates',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_stories.length} recent',
              style: AppTextStyles.labelSmall.copyWith(
                fontSize: 11,
                letterSpacing: 0,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final item = _stories[index];
              return Semantics(
                button: true,
                label: 'Live update: ${item.label}',
                child: InkWell(
                  onTap: () => _showStorySheet(context, item, isDark),
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 66,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              padding: const EdgeInsets.all(2.2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.bottomLeft,
                                  end: Alignment.topRight,
                                  colors: [
                                    item.ringColor.withValues(alpha: 0.85),
                                    item.ringEndColor.withValues(alpha: 0.85),
                                  ],
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: isDark
                                        ? [
                                            const Color(0xFF1E293B)
                                                .withValues(alpha: 0.92),
                                            const Color(0xFF0F172A)
                                                .withValues(alpha: 0.88),
                                          ]
                                        : [
                                            Colors.white.withValues(alpha: 0.92),
                                            Colors.white.withValues(alpha: 0.78),
                                          ],
                                  ),
                                  border: Border.all(
                                    color: isDark
                                        ? AppColors.borderDark
                                        : Colors.white.withValues(alpha: 0.9),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 22,
                                  color: item.ringColor,
                                ),
                              ),
                            ),
                            if (item.hasIndicatorDot)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 13,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    color: item.ringColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.surfaceDark
                                          : Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 11,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showStorySheet(
      BuildContext context, _LiveStoryItem item, bool isDark) {
    showGlassBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(status: item.status),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            style: AppTextStyles.headlineSmall.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.detail,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 20),
          GlassButton(
            label: 'Got it',
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
}
