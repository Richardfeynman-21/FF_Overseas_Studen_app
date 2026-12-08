import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Embedded interactive widgets rendered directly inside chat message bubbles.
class EmbeddedChatWidget extends StatelessWidget {
  final String widgetType;
  final Map<String, dynamic>? payload;
  final Future<void> Function({required String name, required String phone})?
      onRequestCallback;

  const EmbeddedChatWidget({
    super.key,
    required this.widgetType,
    this.payload,
    this.onRequestCallback,
  });

  @override
  Widget build(BuildContext context) {
    switch (widgetType) {
      case 'advisor_card':
        return _buildAdvisorCard(context);
      case 'shortlist_timeline':
        return _buildShortlistTimeline(context);
      case 'vault_shortcut':
        return _buildVaultShortcut(context);
      case 'scholarship_calculator':
        return _ScholarshipCalculatorWidget(payload: payload);
      case 'visa_guide':
        return _buildVisaGuide(context);
      default:
        return const SizedBox.shrink();
    }
  }

  BoxDecoration _innerGlassDecoration(bool isDark, {Color? accentColor}) {
    return BoxDecoration(
      color: isDark
          ? const Color(0xFF1E293B).withValues(alpha: 0.65)
          : Colors.white.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: accentColor?.withValues(alpha: 0.35) ??
            (isDark
                ? AppColors.borderDark
                : Colors.white.withValues(alpha: 0.9)),
      ),
    );
  }

  // 1. Advisor Contact Card
  Widget _buildAdvisorCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = payload?['counselorName'] as String? ?? 'Ms. Priya Sharma';
    final phone = payload?['phone'] as String? ?? '+91 98765 43210';
    final rating = (payload?['rating'] as num?)?.toDouble() ?? 4.9;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: _innerGlassDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : Colors.white,
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/priya_avatar.jpg',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.primarySubtle,
                      alignment: Alignment.center,
                      child: const Text(
                        'PS',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.sapphireBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      'North American STEM Specialist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.secondary.withValues(alpha: 0.2)
                      : AppColors.statusWarningBg,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 13, color: AppColors.secondary),
                    const SizedBox(width: 2),
                    Text(
                      '$rating',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.secondaryLight
                            : AppColors.secondaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.phone_in_talk_rounded,
                size: 14,
                color: isDark
                    ? AppColors.trustTealBright
                    : AppColors.sapphireBlue,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.trustTealBright
                        : AppColors.sapphireBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassButton(
            label: 'Request Instant Callback',
            icon: Icons.ring_volume_rounded,
            minHeight: 42,
            onPressed: () async {
              if (onRequestCallback != null) {
                await onRequestCallback!(name: name, phone: phone);
              }
            },
          ),
        ],
      ),
    );
  }

  // 2. Shortlist Timeline Preview Card
  Widget _buildShortlistTimeline(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final apps = [
      {
        'name': 'University of Toronto',
        'major': 'MS in CS',
        'status': 'Offer Letter Review'
      },
      {
        'name': 'University of British Columbia',
        'major': 'Master of Data Science',
        'status': 'Application Sent'
      },
      {
        'name': 'McGill University',
        'major': 'MSc in AI',
        'status': 'Curation & Shortlisting'
      },
    ];

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: _innerGlassDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timeline_rounded,
                size: 18,
                color: isDark
                    ? AppColors.trustTealBright
                    : AppColors.sapphireBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your Active Applications (3)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...apps.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark.withValues(alpha: 0.7)
                      : AppColors.surfaceSecondaryLight.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 16,
                      color: isDark
                          ? AppColors.trustTealBright
                          : AppColors.sapphireBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a['name']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          Text(
                            '${a['major']} • ${a['status']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textSecondaryLight,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 6),
          GlassButton(
            label: 'Browse 17 Global Universities',
            variant: GlassButtonVariant.secondary,
            minHeight: 40,
            onPressed: () => context.go(AppRoutes.universities),
          ),
        ],
      ),
    );
  }

  // 3. Vault Shortcut Card
  Widget _buildVaultShortcut(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration:
          _innerGlassDecoration(isDark, accentColor: AppColors.secondary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.folder_shared_outlined,
                  size: 18,
                  color: AppColors.secondaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Action Required: Missing Docs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      'Upload to unlock CAS & offers',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const StatusBadge(
                status: 'pending',
                size: StatusBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDocBullet('Letters of Recommendation (LOR)', isDark),
          _buildDocBullet('Passport Size Photographs', isDark),
          const SizedBox(height: 10),
          GlassButton(
            label: 'Open Document Vault',
            icon: Icons.cloud_upload_outlined,
            minHeight: 40,
            onPressed: () => context.go(AppRoutes.vault),
          ),
        ],
      ),
    );
  }

  Widget _buildDocBullet(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 6, color: AppColors.secondaryDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 5. Visa Guide Preview
  Widget _buildVisaGuide(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration:
          _innerGlassDecoration(isDark, accentColor: AppColors.trustTeal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined,
                  size: 18, color: AppColors.trustTeal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'USA F-1 Visa Readiness: 60%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'DS-160 Form is active. Next: Attend Round 1 Mock Session with Ms. Priya Sharma.',
            style: AppTextStyles.caption.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 10),
          GlassButton(
            label: 'Open Visa Processing Center',
            variant: GlassButtonVariant.teal,
            minHeight: 40,
            onPressed: () => context.go(AppRoutes.visa),
          ),
        ],
      ),
    );
  }
}

// 4. Interactive Scholarship Calculator Widget
class _ScholarshipCalculatorWidget extends StatefulWidget {
  final Map<String, dynamic>? payload;

  const _ScholarshipCalculatorWidget({this.payload});

  @override
  State<_ScholarshipCalculatorWidget> createState() =>
      _ScholarshipCalculatorWidgetState();
}

class _ScholarshipCalculatorWidgetState
    extends State<_ScholarshipCalculatorWidget> {
  String _selectedCountry = 'USA';

  final Map<String, Map<String, String>> _countryData = const {
    'USA': {
      'range': 'Up to \$30,000 / year',
      'types': 'Merit Fellowships & Graduate Research Assistantships (GRA)',
      'criteria': 'GRE 320+, GPA 3.7+, published undergraduate research',
    },
    'Canada': {
      'range': 'CAD \$17,500 Base Stipend',
      'types': 'Major Entrance Awards & Departmental Research Grants',
      'criteria': 'IELTS 7.5+, 85%+ undergraduate marks in STEM',
    },
    'UK': {
      'range': 'Up to £20,000 / year',
      'types': 'Clarendon Fund, Gates Cambridge & Vice-Chancellor Awards',
      'criteria': 'First Class Honours (equivalent 8.5+ CGPA), strong SOP',
    },
    'Australia': {
      'range': 'Up to AUD \$25,000 / year',
      'types': 'Global Excellence Scholarships & Research Training Program',
      'criteria': 'ATAR 95+ equivalent, prior academic distinction',
    },
    'Germany': {
      'range': 'DAAD up to €1,200 / month',
      'types': 'Zero tuition public universities + DAAD monthly stipend',
      'criteria': 'GRE Quant 165+, German A1/A2 optional but favored',
    },
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _countryData[_selectedCountry] ?? _countryData['USA']!;
    final activeBg =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.65)
            : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.9),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calculate_outlined,
                  size: 18, color: AppColors.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Scholarship Eligibility Assessor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _countryData.keys.map((c) {
                final isSelected = _selectedCountry == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => setState(() => _selectedCountry = c),
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? activeBg
                            : (isDark
                                ? AppColors.surfaceDark
                                : AppColors.surfaceSecondaryLight),
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textSecondaryLight),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceDark.withValues(alpha: 0.7)
                  : AppColors.surfaceSecondaryLight.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'ESTIMATED FUNDING',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 9,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMutedLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        current['range']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.trustTealBright
                              : AppColors.trustTealDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '• Types: ${current['types']}',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '• Criteria: ${current['criteria']}',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMutedLight,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
