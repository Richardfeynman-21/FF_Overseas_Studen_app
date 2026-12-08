import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Horizontal switcher chips for active university applications.
/// Supports Toronto CS, UBC DS, McGill AI, etc., showing flag, nickname, status, and progress.
class ApplicationSwitcherChips extends StatelessWidget {
  final List<Application> applications;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const ApplicationSwitcherChips({
    super.key,
    required this.applications,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: applications.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final app = applications[index];
          final isSelected =
              app.id == selectedId || (selectedId == null && index == 0);
          final flag = _getCountryFlag(app.countryCode);
          final shortTitle = _getShortName(app.universityName, app.programName);
          final progressInt = app.progressPercentage.round();

          return InkWell(
            onTap: () => onSelected(app.id),
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 220,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? AppColors.primarySubtle : AppColors.primary)
                    : (isDark ? AppColors.cardDark : AppColors.cardLight),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? (isDark ? AppColors.secondary : AppColors.secondary)
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                  width: isSelected ? 1.5 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.18),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        flag,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          shortTitle,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.secondary.withValues(alpha: 0.25)
                              : (isDark
                                  ? AppColors.surfaceSecondaryDark
                                  : AppColors.surfaceSecondaryLight),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.borderLight,
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          '$progressInt%',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.trustTeal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          app.intake,
                          style: AppTextStyles.caption.copyWith(
                            color: isSelected
                                ? Colors.white70
                                : (isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textMutedLight),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusBadge(
                        status: app.status,
                        size: StatusBadgeSize.small,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getCountryFlag(String countryCode) {
    switch (countryCode.toUpperCase()) {
      case 'CA':
        return '🇨🇦';
      case 'US':
      case 'USA':
        return '🇺🇸';
      case 'UK':
      case 'GB':
        return '🇬🇧';
      case 'AU':
        return '🇦🇺';
      case 'DE':
        return '🇩🇪';
      default:
        return '🌐';
    }
  }

  String _getShortName(String uniName, String program) {
    String shortUni = uniName;
    if (uniName.contains('Toronto')) {
      shortUni = 'Toronto';
    } else if (uniName.contains('British Columbia')) {
      shortUni = 'UBC';
    } else if (uniName.contains('McGill')) {
      shortUni = 'McGill';
    } else if (uniName.contains('Oxford')) {
      shortUni = 'Oxford';
    } else if (uniName.contains('Stanford')) {
      shortUni = 'Stanford';
    } else if (uniName.contains('Harvard')) {
      shortUni = 'Harvard';
    } else if (uniName.contains('Melbourne')) {
      shortUni = 'Melbourne';
    } else if (uniName.contains('Munich')) {
      shortUni = 'TUM';
    } else if (uniName.contains('Waterloo')) {
      shortUni = 'Waterloo';
    }

    String shortProg = program;
    if (program.contains('Computer Science') || program.contains('Computing')) {
      shortProg = 'CS';
    } else if (program.contains('Data Science')) {
      shortProg = 'DS';
    } else if (program.contains('Analytics') ||
        program.contains('Artificial Intelligence')) {
      shortProg = 'AI';
    } else if (program.contains('Informatics')) {
      shortProg = 'Informatics';
    } else if (program.contains('Economics') || program.contains('Finance')) {
      shortProg = 'Finance';
    }

    return '$shortUni $shortProg';
  }
}
