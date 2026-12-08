import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/applications_provider.dart';
import '../widgets/timeline_stepper.dart';

/// Screen displaying Stitch-aligned Liquid Glass application overview,
/// offer/deposit action card, advisor card, and interactive milestone timeline.
class ApplicationDetailScreen extends ConsumerStatefulWidget {
  final String applicationId;

  const ApplicationDetailScreen({
    super.key,
    required this.applicationId,
  });

  @override
  ConsumerState<ApplicationDetailScreen> createState() =>
      _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState
    extends ConsumerState<ApplicationDetailScreen> {
  String? _actionFeedback;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final application = state.applications
        .where((a) => a.id == widget.applicationId)
        .firstOrNull;

    if (application == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          title: 'Application Detail',
          subtitle: 'Not found',
        ),
        body: GlassEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Application Not Found',
          message:
              'This application may have been removed or is no longer available.',
          actionLabel: 'Return to Applications',
          onAction: () => context.pop(),
        ),
      );
    }

    final statusVisual = _DetailStatusVisual.fromStatus(application.status);
    final completedStages =
        application.stages.where((s) => s.status == 'completed').length;
    final totalStages = application.stages.length;
    final progressInt = application.progressPercentage.round();
    final progressFraction =
        (application.progressPercentage / 100.0).clamp(0.0, 1.0);

    final statusTextColor =
        isDark ? statusVisual.darkTextColor : statusVisual.lightTextColor;
    final statusDotColor =
        isDark ? statusVisual.darkDotColor : statusVisual.lightDotColor;

    final isOfferedOrAccepted = statusVisual.isOffer;
    final isActionRequired = statusVisual.isActionRequired;

    return AutoHideGlassScaffold(
      appBar: GlassAppBar(
        showBackButton: true,
        showBrandLogo: false,
        showThemeToggle: true,
        showNotificationButton: false,
        showProfileAvatar: true,
        title: 'Application Detail',
        subtitle: '#${application.id.toUpperCase()}',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.pagePadding,
          14,
          DesignTokens.pagePadding,
          112,
        ),
        children: [
          // 1. Hero University & Program Glass Card
          GlassCard(
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _UniversityCrestBadge(
                      universityName: application.universityName,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: statusDotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  statusVisual.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0,
                                    color: statusTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            application.universityName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleLarge.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              height: 1.25,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${application.programName} • ${application.country}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0,
                              color: isDark
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Progress Bar + Deadline
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '$completedStages of $totalStages stages • $progressInt%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          color: statusTextColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 7,
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0).withValues(alpha: 0.85),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: AnimatedContainer(
                            duration: DesignTokens.standardMotion,
                            curve: DesignTokens.springCurve,
                            width: constraints.maxWidth * progressFraction,
                            height: 7,
                            decoration: BoxDecoration(
                              color: statusDotColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: isActionRequired
                          ? statusTextColor
                          : (isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        statusVisual.deadlineText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          fontWeight: isActionRequired
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isActionRequired
                              ? statusTextColor
                              : (isDark
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF475569)),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Container(
                  height: 1,
                  color: isDark
                      ? const Color(0xFF334155).withValues(alpha: 0.8)
                      : const Color(0xFFE2E8F0).withValues(alpha: 0.7),
                ),
                const SizedBox(height: 12),

                // 3-Column Glass Meta Chips Grid
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _MetaGlassTile(
                          label: 'Intake',
                          value: application.intake,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetaGlassTile(
                          label: 'Degree',
                          value: application.degreeLevel,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetaGlassTile(
                          label: 'Country',
                          value: application.countryCode.toUpperCase(),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Deposit & Offer Acceptance Card (or Action Required Card)
          if (isOfferedOrAccepted) ...[
            _buildOfferDepositCard(context, application, isDark),
            const SizedBox(height: 16),
          ] else if (isActionRequired) ...[
            _buildActionRequiredCard(context, isDark),
            const SizedBox(height: 16),
          ],

          // 3. Assigned Counselor + Document Vault Action Card
          _buildCounselorAndVaultSection(context, isDark),

          const SizedBox(height: 20),

          // 4. Connected Stage Timeline Stepper
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Stage Timeline',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$completedStages of $totalStages stages',
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  color: statusTextColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          TimelineStepper(
            stages: application.stages,
            onToggleTask: (stageId, taskId, completed) async {
              await ref.read(applicationsProvider.notifier).toggleStageTask(
                    applicationId: application.id,
                    stageId: stageId,
                    taskId: taskId,
                    completed: completed,
                  );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfferDepositCard(
    BuildContext context,
    Application application,
    bool isDark,
  ) {
    final amberText =
        isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E);
    final amberBg = isDark
        ? const Color(0xFFFBBF24).withValues(alpha: 0.2)
        : const Color(0xFFF59E0B).withValues(alpha: 0.15);

    return GlassCard(
      borderRadius: DesignTokens.radiusCard,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTION REQUIRED',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: amberText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Tuition Deposit Due',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accept your offer and complete enrollment deposit by May 15, 2026 to lock your seat and trigger CAS / I-20.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: amberBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.payments_rounded,
                  size: 20,
                  color: amberText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassButton(
            label: 'Accept Offer & Pay Deposit',
            variant: GlassButtonVariant.primary,
            icon: Icons.check_circle_outline_rounded,
            onPressed: () {
              setState(() {
                _actionFeedback =
                    'Offer acceptance checklist opened — deposit confirmation ready.';
              });
              GlassToast.show(
                context,
                message:
                    'Offer acceptance checklist opened in your Document Vault.',
                type: GlassToastType.success,
              );
            },
          ),
          const SizedBox(height: 10),
          GlassButton(
            label: 'View Conditional Offer Letter (PDF)',
            variant: GlassButtonVariant.secondary,
            icon: Icons.description_outlined,
            minHeight: 44,
            onPressed: () {
              setState(() {
                _actionFeedback =
                    '${application.universityName} Offer Letter (PDF) ready.';
              });
              GlassToast.show(
                context,
                message: 'Offer Letter PDF preview ready.',
                type: GlassToastType.info,
              );
            },
          ),
          if (_actionFeedback != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0D9488).withValues(alpha: 0.18)
                    : AppColors.trustTealSubtle.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: (isDark
                          ? AppColors.trustTealBright
                          : AppColors.trustTeal)
                      .withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                _actionFeedback!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFF5EEAD4)
                      : const Color(0xFF115E59),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionRequiredCard(BuildContext context, bool isDark) {
    final amberText =
        isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E);
    final amberBg = isDark
        ? const Color(0xFFFBBF24).withValues(alpha: 0.2)
        : const Color(0xFFF59E0B).withValues(alpha: 0.15);

    return GlassCard(
      borderRadius: DesignTokens.radiusCard,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTION REQUIRED',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: amberText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Supporting Documents Needed',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload your pending transcripts or verification files to advance this application.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: amberBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.upload_file_rounded,
                  size: 20,
                  color: amberText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GlassButton(
            label: 'Upload in Document Vault',
            variant: GlassButtonVariant.primary,
            icon: Icons.folder_shared_outlined,
            onPressed: () => context.push(AppRoutes.vault),
          ),
        ],
      ),
    );
  }

  Widget _buildCounselorAndVaultSection(BuildContext context, bool isDark) {
    final pillColor = isDark ? AppColors.sapphireBright : AppColors.primary;

    return Column(
      children: [
        // Assigned Counselor Glass Card (matching Stitch Application Detail)
        GlassCard(
          borderRadius: DesignTokens.radiusCard,
          padding: const EdgeInsets.all(16),
          enableBlur: false,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : Colors.white.withValues(alpha: 0.95),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/priya_avatar.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const CircleAvatar(
                      backgroundColor: AppColors.sapphireBlue,
                      child: Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADVISOR',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Priya Nair',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.white
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Ask Priya',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.chat),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: pillColor,
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                      ),
                      child: Text(
                        'Ask Priya',
                        style: AppTextStyles.labelMedium.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GlassButton(
                label: 'Open Vault',
                icon: Icons.folder_shared_outlined,
                variant: GlassButtonVariant.secondary,
                minHeight: 44,
                onPressed: () => context.push(AppRoutes.vault),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GlassButton(
                label: 'Ask Advisor',
                icon: Icons.chat_bubble_outline_rounded,
                variant: GlassButtonVariant.primary,
                minHeight: 44,
                onPressed: () => context.push(AppRoutes.chat),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UniversityCrestBadge extends StatelessWidget {
  final String universityName;
  final bool isDark;

  const _UniversityCrestBadge({
    required this.universityName,
    required this.isDark,
  });

  String? get _assetPath {
    final lower = universityName.toLowerCase();
    if (lower.contains('imperial')) return 'assets/images/imperial_crest.jpg';
    if (lower.contains('toronto')) return 'assets/images/toronto_crest.jpg';
    if (lower.contains('munich') || lower.contains('tum')) {
      return 'assets/images/tum_crest.jpg';
    }
    if (lower.contains('melbourne')) return 'assets/images/melbourne_crest.jpg';
    return null;
  }

  String get _monogram {
    final lower = universityName.toLowerCase();
    if (lower.contains('british columbia')) return 'UBC';
    if (lower.contains('mcgill')) return 'McG';
    final words = universityName
        .split(' ')
        .where((w) => w.isNotEmpty && w.toLowerCase() != 'of')
        .toList();
    if (words.isEmpty) return 'U';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final asset = _assetPath;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.sapphireBlue.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.5),
        child: asset != null
            ? Image.asset(
                asset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallbackBadge(),
              )
            : _fallbackBadge(),
      ),
    );
  }

  Widget _fallbackBadge() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      alignment: Alignment.center,
      child: Text(
        _monogram,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

class _MetaGlassTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MetaGlassTile({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.58)
            : Colors.white.withValues(alpha: 0.64),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.85),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              color: isDark ? Colors.white : AppColors.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailStatusVisual {
  final String label;
  final Color lightTextColor;
  final Color darkTextColor;
  final Color lightDotColor;
  final Color darkDotColor;
  final String deadlineText;
  final bool isOffer;
  final bool isActionRequired;

  const _DetailStatusVisual({
    required this.label,
    required this.lightTextColor,
    required this.darkTextColor,
    required this.lightDotColor,
    required this.darkDotColor,
    required this.deadlineText,
    this.isOffer = false,
    this.isActionRequired = false,
  });

  factory _DetailStatusVisual.fromStatus(String raw) {
    final s = raw.toLowerCase().trim();
    if (s == 'offered' || s == 'conditional_offer') {
      return const _DetailStatusVisual(
        label: 'Conditional Offer',
        lightTextColor: Color(0xFF115E59),
        darkTextColor: Color(0xFF5EEAD4),
        lightDotColor: Color(0xFF0D9488),
        darkDotColor: Color(0xFF2DD4BF),
        deadlineText: 'Deposit due May 15, 2026',
        isOffer: true,
      );
    }
    if (s == 'accepted' || s == 'admitted' || s == 'approved') {
      return const _DetailStatusVisual(
        label: 'Accepted',
        lightTextColor: Color(0xFF115E59),
        darkTextColor: Color(0xFF5EEAD4),
        lightDotColor: Color(0xFF0D9488),
        darkDotColor: Color(0xFF2DD4BF),
        deadlineText: 'Deposit due May 15, 2026',
        isOffer: true,
      );
    }
    if (s == 'under_review' ||
        s == 'under review' ||
        s == 'in_review' ||
        s == 'reviewing') {
      return const _DetailStatusVisual(
        label: 'Under Review',
        lightTextColor: Color(0xFF5B21B6),
        darkTextColor: Color(0xFFC4B5FD),
        lightDotColor: Color(0xFF7C3AED),
        darkDotColor: Color(0xFFA78BFA),
        deadlineText: 'Decision expected Apr 30, 2026',
      );
    }
    if (s == 'action_required' ||
        s == 'action required' ||
        s == 'pending' ||
        s == 'docs_needed' ||
        s == 'draft') {
      return const _DetailStatusVisual(
        label: 'Action Required',
        lightTextColor: Color(0xFF92400E),
        darkTextColor: Color(0xFFFCD34D),
        lightDotColor: Color(0xFFD97706),
        darkDotColor: Color(0xFFFBBF24),
        deadlineText: 'Documents due Apr 18, 2026',
        isActionRequired: true,
      );
    }
    if (s == 'rejected' || s == 'declined' || s == 'failed') {
      return const _DetailStatusVisual(
        label: 'Rejected',
        lightTextColor: Color(0xFF991B1B),
        darkTextColor: Color(0xFFFCA5A5),
        lightDotColor: Color(0xFFDC2626),
        darkDotColor: Color(0xFFF87171),
        deadlineText: 'Decision finalized',
      );
    }
    return const _DetailStatusVisual(
      label: 'Submitted',
      lightTextColor: Color(0xFF075985),
      darkTextColor: Color(0xFF7DD3FC),
      lightDotColor: Color(0xFF0284C7),
      darkDotColor: Color(0xFF38BDF8),
      deadlineText: 'Review starts May 02, 2026',
    );
  }
}
