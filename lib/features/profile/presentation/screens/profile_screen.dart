import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/liquid_motion.dart';
import '../../../../shared/widgets/system_states.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../vault/presentation/providers/vault_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/education_history_section.dart';
import '../widgets/general_info_section.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_tab_bar.dart';
import '../widgets/test_scores_section.dart';
import '../widgets/visa_permits_section.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final GlobalKey _detailsSectionKey = GlobalKey();
  bool _pushNotificationsEnabled = true;

  void _scrollToDetails() {
    ref.read(profileProvider.notifier).setActiveTab(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _detailsSectionKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: DesignTokens.standardMotion,
          curve: DesignTokens.springCurve,
          alignment: 0.05,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final vaultState = ref.watch(vaultProvider);
    final notifier = ref.read(profileProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen(profileProvider, (prev, next) {
      if (next.successMessage != null &&
          next.successMessage != prev?.successMessage) {
        GlassToast.show(context,
            message: next.successMessage!, type: GlassToastType.success);
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        GlassToast.show(context,
            message: next.errorMessage!, type: GlassToastType.error);
      }
    });

    final vaultSubtitle = vaultState.totalCount > 0
        ? '${vaultState.verifiedCount}/${vaultState.totalCount} Verified'
        : '7 mandatory docs';

    return AutoHideGlassScaffold(
      appBar: GlassAppBar(
        title: 'My Profile',
        subtitle: 'Student Hub',
        showBrandLogo: false,
        showProfileAvatar: false,
        trailingActions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => notifier.loadProfile(),
            tooltip: 'Reload Profile',
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
              children: const [
                GlassSkeletonCard(height: 150),
                SizedBox(height: 14),
                GlassSkeletonCard(height: 160),
              ],
            );
          }

          if (state.errorMessage != null && state.profileData.id.isEmpty) {
            return GlassErrorState(
              title: 'Failed to load profile',
              message: state.errorMessage!,
              onRetry: () => notifier.loadProfile(),
            );
          }

          return SwooshRefreshIndicator(
            onRefresh: () => notifier.loadProfile(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.pagePadding,
                12,
                DesignTokens.pagePadding,
                116,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Profile Header Card with Verified badge, Target summary, Quick Edit & Completion meter
                  ProfileHeaderCard(
                    profileData: state.profileData,
                    onQuickEdit: _scrollToDetails,
                  ),
                  const SizedBox(height: 18),

                  // 2. 2x2 Equal-Height Quick Portal Hub Bento Grid
                  _buildSectionHeader('QUICK PORTAL HUB', isDark),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _QuickHubCard(
                            icon: Icons.folder_open_rounded,
                            title: 'Document Vault',
                            subtitle: vaultSubtitle,
                            accent: isDark
                                ? const Color(0xFF38BDF8)
                                : AppColors.sapphireBlue,
                            subtitleHighlight: true,
                            onTap: () => context.push(AppRoutes.vault),
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickHubCard(
                            icon: Icons.verified_user_outlined,
                            title: 'Visa Center',
                            subtitle: '6-step F-1 guide',
                            accent: isDark
                                ? AppColors.trustTealBright
                                : AppColors.trustTealDark,
                            subtitleHighlight: true,
                            onTap: () => context.push(AppRoutes.visa),
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _QuickHubCard(
                            icon: Icons.calendar_month_outlined,
                            title: 'Consultation',
                            subtitle: 'Priya • Available',
                            accent: isDark
                                ? AppColors.secondaryLight
                                : AppColors.secondaryDark,
                            onTap: () => context.push(AppRoutes.consultation),
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickHubCard(
                            icon: Icons.card_giftcard_rounded,
                            title: 'Refer & Earn',
                            subtitle: 'Earn \$200',
                            accent: isDark
                                ? const Color(0xFFA78BFA)
                                : AppColors.statusUnderReview,
                            subtitleHighlight: true,
                            onTap: () => context.push(AppRoutes.refer),
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 3. Profile Details Tabs (General, Academics, Scores, Visas)
                  _buildSectionHeader(
                    'STUDENT DOSSIER DETAILS',
                    isDark,
                    key: _detailsSectionKey,
                  ),
                  ProfileTabBar(
                    activeIndex: state.activeTabIndex,
                    onTabChanged: (index) => notifier.setActiveTab(index),
                  ),
                  const SizedBox(height: 14),

                  // 4. Active Interactive Sub-section
                  if (state.activeTabIndex == 0)
                    GeneralInfoSection(
                      generalInfo: state.profileData.generalInfo,
                      isSaving: state.isSaving,
                      onSave: (info) => notifier.updateGeneralInfo(info),
                      onContinue: () => notifier.saveAndContinue(),
                    )
                  else if (state.activeTabIndex == 1)
                    EducationHistorySection(
                      educationList: state.profileData.educationList,
                      isSaving: state.isSaving,
                      onAdd: (item) => notifier.addEducation(item),
                      onUpdate: (item) => notifier.updateEducation(item),
                      onDelete: (id) => notifier.deleteEducation(id),
                      onContinue: () => notifier.saveAndContinue(),
                    )
                  else if (state.activeTabIndex == 2)
                    TestScoresSection(
                      testScores: state.profileData.testScores,
                      isSaving: state.isSaving,
                      onSave: (scores) => notifier.updateTestScores(scores),
                      onContinue: () => notifier.saveAndContinue(),
                    )
                  else if (state.activeTabIndex == 3)
                    VisaPermitsSection(
                      visaPermits: state.profileData.visaPermits,
                      isSaving: state.isSaving,
                      onSave: (permits) => notifier.updateVisaPermits(permits),
                      onFinish: () {
                        GlassToast.show(
                          context,
                          message: 'Profile updated and saved to session!',
                          type: GlassToastType.success,
                        );
                      },
                    ),

                  const SizedBox(height: 24),
                  _buildSectionHeader('PREFERENCES & SECURITY', isDark),
                  _buildSettingsTile(
                    context,
                    icon: isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    title: 'Dark Mode',
                    subtitle: isDark
                        ? 'Dark theme active • Tap to switch'
                        : 'Light theme active • Tap to switch',
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .toggleLightDark(
                            currentBrightness: Theme.of(context).brightness),
                    trailing: Switch(
                      value: isDark,
                      activeThumbColor: AppColors.trustTeal,
                      onChanged: (_) => ref
                          .read(themeModeProvider.notifier)
                          .toggleLightDark(
                              currentBrightness: Theme.of(context).brightness),
                    ),
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.notifications_none_rounded,
                    title: 'Push Notifications',
                    subtitle: 'Receive updates on offer letters and visas',
                    onTap: () => setState(() =>
                        _pushNotificationsEnabled = !_pushNotificationsEnabled),
                    trailing: Switch(
                      value: _pushNotificationsEnabled,
                      activeThumbColor: AppColors.trustTeal,
                      onChanged: (val) =>
                          setState(() => _pushNotificationsEnabled = val),
                    ),
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.password_rounded,
                    title: 'Change Password',
                    subtitle: 'Update your portal security credentials',
                    onTap: () => context.push(AppRoutes.changePassword),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 18),
                  GlassButton(
                    label: 'Sign Out',
                    icon: Icons.logout_rounded,
                    variant: GlassButtonVariant.outline,
                    onPressed: () async {
                      final confirm = await _showLogoutDialog(context, isDark);
                      if (confirm == true) {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          context.go(AppRoutes.login);
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool?> _showLogoutDialog(BuildContext context, bool isDark) {
    return showDialog<bool>(
      context: context,
      builder: (dialogCtx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.statusError
                      .withValues(alpha: isDark ? 0.18 : 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.statusError,
                  size: 28,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Sign Out?',
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineSmall.copyWith(
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Are you sure you want to sign out of your student portal? You can sign back in anytime.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        side: BorderSide(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.of(dialogCtx).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.statusError,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.of(dialogCtx).pop(true),
                      child: const Text('Sign Out'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark, {Key? key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTextStyles.labelSmall.copyWith(
          color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    required bool isDark,
  }) {
    return GlassCard(
      enableBlur: false,
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.zero,
      borderRadius: DesignTokens.radiusMedium,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.surfaceSecondaryDark
                : AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isDark ? AppColors.trustTealBright : AppColors.sapphireBlue,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: AppTextStyles.titleSmall.copyWith(
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              )
            : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
      ),
    );
  }
}

class _QuickHubCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final bool subtitleHighlight;
  final VoidCallback onTap;
  final bool isDark;

  const _QuickHubCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    this.subtitleHighlight = false,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      enableBlur: false,
      borderRadius: DesignTokens.radiusCard,
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              Icon(
                Icons.north_east_rounded,
                size: 18,
                color: isDark
                    ? AppColors.textMutedDark
                    : AppColors.textMutedLight,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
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
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontWeight:
                      subtitleHighlight ? FontWeight.w700 : FontWeight.w500,
                  color: subtitleHighlight
                      ? (isDark
                          ? AppColors.trustTealBright
                          : AppColors.trustTealDark)
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
