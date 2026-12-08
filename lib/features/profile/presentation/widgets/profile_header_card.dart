import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../domain/models/profile_models.dart';

class ProfileHeaderCard extends StatelessWidget {
  final StudentProfileData profileData;
  final VoidCallback? onQuickEdit;

  const ProfileHeaderCard({
    super.key,
    required this.profileData,
    this.onQuickEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final info = profileData.generalInfo;
    final completion = profileData.completionPercentage;

    return GlassCard(
      borderRadius: DesignTokens.radiusHeroCard,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : Colors.white.withValues(alpha: 0.95),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.sapphireBlue.withValues(alpha: 0.16),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/aarav_avatar.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.primarySubtle,
                      child: Text(
                        _getInitials(info.firstName, info.lastName),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Student Name, Verified Badge, Target Summary
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.fullName.isNotEmpty ? info.fullName : 'Aarav Sharma',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${info.targetIntake} • ${info.targetCountry} • ${info.targetDegree}',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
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

              if (onQuickEdit != null) ...[
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Edit profile',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onQuickEdit,
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusPill),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? AppColors.surfaceElevatedDark
                                  .withValues(alpha: 0.72)
                              : Colors.white.withValues(alpha: 0.72),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : Colors.white.withValues(alpha: 0.90),
                          ),
                        ),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            thickness: 0.8,
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.8)
                : AppColors.borderLight.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 12),

          // Profile Completion Meter
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Profile Completion',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedCountUp(
                    target: completion,
                    suffix: '% Complete',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isDark
                          ? AppColors.trustTealBright
                          : AppColors.trustTealDark,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                child: LinearProgressIndicator(
                  value: (completion / 100.0).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? AppColors.trustTealBright : AppColors.trustTealDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getInitials(String first, String last) {
    final f = first.isNotEmpty ? first[0] : 'A';
    final l = last.isNotEmpty ? last[0] : 'S';
    return '$f$l'.toUpperCase();
  }
}
