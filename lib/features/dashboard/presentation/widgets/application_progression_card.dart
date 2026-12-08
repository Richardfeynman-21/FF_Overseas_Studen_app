import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/application.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Apple Wallet-inspired Active Stack card + 7-Stage Connected Progression
/// Stepper for the student's active university applications.
class ApplicationProgressionCard extends StatelessWidget {
  final List<Application> applications;
  final String selectedApplicationId;
  final Function(String id) onSelectApplication;
  final VoidCallback onViewDetails;

  const ApplicationProgressionCard({
    super.key,
    required this.applications,
    required this.selectedApplicationId,
    required this.onSelectApplication,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentApp = applications.firstWhere(
      (a) => a.id == selectedApplicationId,
      orElse: () => applications.isNotEmpty
          ? applications.first
          : Application(
              id: 'none',
              universityId: '',
              universityName: 'No active application',
              programName: 'Select an application',
              country: 'Canada',
              countryCode: 'CA',
              degreeLevel: 'Master',
              intake: 'Fall 2026',
              status: 'draft',
              logoGradient: '',
              submittedAt: DateTime(2026, 1, 1),
              stages: const [],
            ),
    );

    final nextApp = applications.length > 1
        ? applications.firstWhere(
            (a) => a.id != currentApp.id,
            orElse: () => applications.first,
          )
        : null;

    final progress = currentApp.progressPercentage;
    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final sapphireAccent =
        isDark ? const Color(0xFF7DD3FC) : AppColors.sapphireBlue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row (matching Stitch Active Stack header)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Application Journey Roadmap',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                  color: primaryText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onViewDetails,
              style: TextButton.styleFrom(
                foregroundColor: sapphireAccent,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: const Size(44, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View All',
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: sapphireAccent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Apple Wallet Stacked Card Depth
        Stack(
          children: [
            if (nextApp != null)
              Positioned(
                top: 0,
                left: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => onSelectApplication(nextApp.id),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceElevatedDark.withValues(alpha: 0.62)
                          : Colors.white.withValues(alpha: 0.66),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      border: Border.all(
                        color: isDark
                            ? AppColors.borderDark
                            : Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            nextApp.universityName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 11,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w600,
                              color: secondaryText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _statusLabel(nextApp.status),
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 10,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF7DD3FC)
                                : AppColors.statusInfoDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Front Primary Wallet Glass Card
            Padding(
              padding: EdgeInsets.only(top: nextApp != null ? 30 : 0),
              child: GlassCard(
                borderRadius: 26,
                blurSigma: DesignTokens.blurMedium,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Application Switcher Pills
                    if (applications.length > 1) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: applications.map((app) {
                            final isSelected = app.id == currentApp.id;
                            final selectedBg = isDark
                                ? AppColors.sapphireBright
                                : AppColors.sapphireBlue;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                onTap: () => onSelectApplication(app.id),
                                borderRadius: BorderRadius.circular(
                                    DesignTokens.radiusPill),
                                child: AnimatedContainer(
                                  duration: DesignTokens.fastMotion,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? selectedBg
                                        : (isDark
                                            ? AppColors.surfaceElevatedDark
                                                .withValues(alpha: 0.58)
                                            : Colors.white
                                                .withValues(alpha: 0.64)),
                                    borderRadius: BorderRadius.circular(
                                        DesignTokens.radiusPill),
                                    border: Border.all(
                                      color: isSelected
                                          ? selectedBg
                                          : (isDark
                                              ? AppColors.borderDark
                                              : Colors.white
                                                  .withValues(alpha: 0.85)),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _countryFlag(app.countryCode),
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _shortAppName(app),
                                        style: AppTextStyles.labelSmall.copyWith(
                                          fontSize: 11.5,
                                          letterSpacing: 0,
                                          color: isSelected
                                              ? Colors.white
                                              : primaryText,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Active Application Header (Crest + Title + Status + Ring)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _UniversityBadge(app: currentApp, isDark: isDark),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentApp.universityName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${currentApp.programName} • ${currentApp.country}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: secondaryText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StatusBadge(
                                status: currentApp.status,
                                size: StatusBadgeSize.small,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Compact Circular Progress Ring
                        SizedBox(
                          width: 52,
                          height: 52,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 52,
                                height: 52,
                                child: CircularProgressIndicator(
                                  value: (progress / 100.0).clamp(0.0, 1.0),
                                  strokeWidth: 4.5,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: isDark
                                      ? Colors.white.withValues(alpha: 0.1)
                                      : Colors.black.withValues(alpha: 0.08),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    progress >= 50
                                        ? (isDark
                                            ? AppColors.trustTealBright
                                            : AppColors.trustTealDark)
                                        : AppColors.secondary,
                                  ),
                                ),
                              ),
                              Text(
                                '${progress.round()}%',
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 11,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w800,
                                  color: primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // 7-Stage Connected Progression Stepper
                    Text(
                      'Pipeline Stages (7-Stage Progression)',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontSize: 12,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: currentApp.stages.length,
                      itemBuilder: (context, index) {
                        final stage = currentApp.stages[index];
                        final isLast = index == currentApp.stages.length - 1;
                        return _buildStageItem(
                          context,
                          stage,
                          index + 1,
                          isLast,
                          isDark,
                        );
                      },
                    ),

                    const SizedBox(height: 14),
                    Divider(
                      height: 1,
                      color: isDark
                          ? AppColors.borderDark.withValues(alpha: 0.8)
                          : AppColors.borderLight.withValues(alpha: 0.8),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: onViewDetails,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${currentApp.degreeLevel} • ${currentApp.intake}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Track',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    fontSize: 12,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w700,
                                    color: sapphireAccent,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: sapphireAccent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStageItem(
    BuildContext context,
    ApplicationStage stage,
    int stepNumber,
    bool isLast,
    bool isDark,
  ) {
    final isCompleted = stage.status == 'completed';
    final isCurrent =
        stage.status == 'current' || stage.status == 'in_progress';

    final Color nodeColor = isCompleted
        ? AppColors.trustTeal
        : (isCurrent
            ? AppColors.secondary
            : (isDark ? AppColors.borderDark : Colors.grey.shade400));

    final Color lineColor = isCompleted
        ? AppColors.trustTeal
        : (isDark ? AppColors.borderDark : AppColors.borderLight);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.trustTeal
                      : (isCurrent ? AppColors.secondary : Colors.transparent),
                  border: Border.all(
                    color: nodeColor,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : Text(
                          '$stepNumber',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: isCurrent
                                ? Colors.white
                                : (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textMutedLight),
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: lineColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          stage.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: 13,
                            fontWeight: isCurrent || isCompleted
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (stage.completionDate.isNotEmpty)
                        Text(
                          stage.completionDate,
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 0,
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.trustTealDark,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'CURRENT',
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 9.5,
                              color: isDark
                                  ? AppColors.secondaryLight
                                  : const Color(0xFFB45309),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (stage.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      stage.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11.5,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String raw) {
    switch (raw.toLowerCase()) {
      case 'under_review':
        return 'Review';
      case 'submitted':
        return 'Submitted';
      case 'offered':
      case 'accepted':
        return 'Offered';
      default:
        return 'Draft';
    }
  }

  String _countryFlag(String countryCode) {
    switch (countryCode.toUpperCase()) {
      case 'CA':
        return '🇨🇦';
      case 'US':
        return '🇺🇸';
      case 'GB':
      case 'UK':
        return '🇬🇧';
      case 'AU':
        return '🇦🇺';
      case 'DE':
        return '🇩🇪';
      default:
        return '🎓';
    }
  }

  String _shortAppName(Application app) {
    if (app.id.contains('toronto')) return 'Toronto (CS)';
    if (app.id.contains('ubc')) return 'UBC (DS)';
    if (app.id.contains('mcgill')) return 'McGill (AI)';
    return app.universityName.split(' ').first;
  }
}

class _UniversityBadge extends StatelessWidget {
  final Application app;
  final bool isDark;

  const _UniversityBadge({required this.app, required this.isDark});

  String? get _assetPath {
    final lower = '${app.id} ${app.universityName}'.toLowerCase();
    if (lower.contains('toronto')) return 'assets/images/toronto_crest.jpg';
    if (lower.contains('imperial')) return 'assets/images/imperial_crest.jpg';
    if (lower.contains('melbourne')) return 'assets/images/melbourne_crest.jpg';
    if (lower.contains('tum') || lower.contains('munich')) {
      return 'assets/images/tum_crest.jpg';
    }
    return null;
  }

  String get _monogram {
    final words = app.universityName
        .split(' ')
        .where((w) => w.isNotEmpty && w.toLowerCase() != 'of')
        .toList();
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return app.universityName.isNotEmpty
        ? app.universityName.substring(0, app.universityName.length.clamp(1, 3)).toUpperCase()
        : 'FF';
  }

  @override
  Widget build(BuildContext context) {
    final asset = _assetPath;
    final fallback = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.sapphireBlue.withValues(alpha: 0.20),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        _monogram,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    );

    if (asset == null) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        asset,
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}
