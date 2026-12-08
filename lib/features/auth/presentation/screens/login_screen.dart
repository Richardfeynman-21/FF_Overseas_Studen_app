import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/animated_gradient_backdrop.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_chip.dart';
import '../../../../shared/widgets/glass_input_field.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

enum _LoginMode { emailPassword, phoneOtp }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  _LoginMode _loginMode = _LoginMode.emailPassword;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _otpSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    await ref.read(authProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleOtpAction() async {
    if (!_otpSent) {
      if (_phoneController.text.trim().length < 7) {
        GlassToast.show(
          context,
          message: 'Enter a valid mobile number to receive your OTP.',
          type: GlassToastType.warning,
        );
        return;
      }
      setState(() => _otpSent = true);
      // TODO: Wire live SMS OTP endpoint when backend OTP route is ready.
      GlassToast.show(
        context,
        message: 'Demo verification code sent: 482910',
        type: GlassToastType.info,
      );
      return;
    }

    if (_otpController.text.trim().length < 4) {
      GlassToast.show(
        context,
        message: 'Enter the 6-digit verification code (demo: 482910).',
        type: GlassToastType.warning,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    ref.read(authProvider.notifier).continueAsDemo();
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 360;

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next is AuthAuthenticated) {
        context.go(AppRoutes.dashboard);
      } else if (next is AuthError) {
        GlassToast.show(
          context,
          message: next.message,
          type: GlassToastType.error,
        );
      }
    });

    return AnimatedGradientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 16 : 20,
                    56,
                    isCompact ? 16 : 20,
                    28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Branded Logo Medallion (Stitch Login Header)
                        Container(
                          height: 64,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.95)
                                : Colors.white.withValues(alpha: 0.86),
                            borderRadius: BorderRadius.circular(
                              DesignTokens.radiusMedium,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                            boxShadow: DesignTokens.glassShadowLight(),
                          ),
                          child: Image.asset(
                            'assets/images/ff_logo.png',
                            height: 50,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.flight_takeoff_rounded,
                              size: 34,
                              color: AppColors.sapphireBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Signature Brand Swoosh Accent Bar
                        Container(
                          width: 56,
                          height: 3.5,
                          decoration: BoxDecoration(
                            gradient: AppColors.swooshGradient,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Text(
                          'FF Overseas',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headlineLarge.copyWith(
                            fontSize: 21,
                            letterSpacing: -0.3,
                            color: isDark
                                ? Colors.white
                                : AppColors.sapphireBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Fly & Flourish Overseas • Student Portal',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Trust Highlights Strip
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _TrustPill(
                              icon: Icons.school_outlined,
                              label: '17+ Global Universities',
                            ),
                            _TrustPill(
                              icon: Icons.verified_user_outlined,
                              label: 'Encrypted Vault',
                            ),
                            _TrustPill(
                              icon: Icons.auto_awesome_outlined,
                              label: '24/7 AI Advisor',
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Main Liquid Glass Auth Card
                        GlassCard(
                          borderRadius: 30,
                          blurSigma: DesignTokens.blurStrong,
                          padding: EdgeInsets.all(isCompact ? 18 : 24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome Back',
                                  style: AppTextStyles.titleLarge.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Sign in to access your applications and visa center',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Mode Switcher: Email Sign In vs Phone OTP
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.surfaceElevatedDark
                                            .withValues(alpha: 0.72)
                                        : AppColors.primarySubtle
                                            .withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(
                                      DesignTokens.radiusPill,
                                    ),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.borderDark
                                              .withValues(alpha: 0.7)
                                          : Colors.white
                                              .withValues(alpha: 0.85),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _ModeTab(
                                          label: 'Email Sign In',
                                          selected: _loginMode ==
                                              _LoginMode.emailPassword,
                                          isDark: isDark,
                                          onTap: () => setState(() =>
                                              _loginMode =
                                                  _LoginMode.emailPassword),
                                        ),
                                      ),
                                      Expanded(
                                        child: _ModeTab(
                                          label: 'Phone OTP',
                                          selected:
                                              _loginMode == _LoginMode.phoneOtp,
                                          isDark: isDark,
                                          onTap: () => setState(() =>
                                              _loginMode = _LoginMode.phoneOtp),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),

                                if (_loginMode == _LoginMode.emailPassword) ...[
                                  GlassInputField(
                                    controller: _emailController,
                                    label: 'Email Address',
                                    hintText: 'aarav.sharma@student.edu',
                                    prefixIcon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: Validators.email,
                                  ),
                                  const SizedBox(height: 16),
                                  GlassInputField(
                                    controller: _passwordController,
                                    label: 'Password',
                                    hintText: '••••••••••••',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _handleLogin(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Password is required.';
                                      }
                                      if (value.length < 8) {
                                        return 'Password must be at least 8 characters.';
                                      }
                                      return null;
                                    },
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? 'Show password'
                                          : 'Hide password',
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () => setState(() =>
                                          _obscurePassword = !_obscurePassword),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () =>
                                          context.go(AppRoutes.forgotPassword),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        minimumSize: const Size(44, 36),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Forgot Password?',
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                          color: isDark
                                              ? AppColors.trustTealBright
                                              : AppColors.trustTealDark,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  GlassButton(
                                    label: 'Sign In',
                                    trailingIcon: Icons.arrow_forward_rounded,
                                    isLoading: _isSubmitting,
                                    onPressed:
                                        _isSubmitting ? null : _handleLogin,
                                  ),
                                ] else ...[
                                  GlassInputField(
                                    controller: _phoneController,
                                    label: 'Mobile Number',
                                    hintText: '+91 98765 43210',
                                    prefixIcon: Icons.phone_android_rounded,
                                    keyboardType: TextInputType.phone,
                                  ),
                                  if (_otpSent) ...[
                                    const SizedBox(height: 14),
                                    GlassInputField(
                                      controller: _otpController,
                                      label: '6-Digit OTP Code',
                                      hintText: '482910',
                                      prefixIcon: Icons.pin_outlined,
                                      keyboardType: TextInputType.number,
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  GlassButton(
                                    label: _otpSent
                                        ? 'Verify & Sign In'
                                        : 'Send 6-Digit OTP',
                                    trailingIcon: Icons.arrow_forward_rounded,
                                    isLoading: _isSubmitting,
                                    onPressed:
                                        _isSubmitting ? null : _handleOtpAction,
                                  ),
                                ],

                                const SizedBox(height: 12),

                                // One-Tap Demo Entry
                                GlassButton(
                                  label: 'Continue in Demo Mode',
                                  icon: Icons.explore_outlined,
                                  variant: GlassButtonVariant.secondary,
                                  onPressed: _isSubmitting
                                      ? null
                                      : () => ref
                                          .read(authProvider.notifier)
                                          .continueAsDemo(),
                                ),

                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: isDark
                                            ? AppColors.borderDark
                                            : AppColors.borderLight
                                                .withValues(alpha: 0.85),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        'or continue with',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.2,
                                          color: isDark
                                              ? AppColors.textSecondaryDark
                                              : AppColors.textSecondaryLight,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: isDark
                                            ? AppColors.borderDark
                                            : AppColors.borderLight
                                                .withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Center(
                                  child: Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      GlassChip(
                                        label: 'Google SSO',
                                        icon: Icons.g_mobiledata_rounded,
                                        onTap: () => ref
                                            .read(authProvider.notifier)
                                            .continueAsDemo(),
                                      ),
                                      GlassChip(
                                        label: 'Passkey',
                                        icon: Icons.fingerprint_rounded,
                                        onTap: () => ref
                                            .read(authProvider.notifier)
                                            .continueAsDemo(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Sign Up Link
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'New to FF Overseas? ',
                              style: AppTextStyles.bodySmall.copyWith(
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go(AppRoutes.register),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                minimumSize: const Size(44, 36),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Create Student Account',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: isDark
                                      ? AppColors.trustTealBright
                                      : AppColors.trustTealDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const _TrustPill(
                          icon: Icons.verified_user_outlined,
                          label: '256-bit Encrypted Student Portal',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Floating Top-Right Theme Toggle (placed last so it stays on top)
              Positioned(
                top: 12,
                right: 16,
                child: Semantics(
                  button: true,
                  label: 'Toggle light and dark mode',
                  child: ClipOval(
                    child: BackdropFilter(
                      filter: DesignTokens.blurFilter(DesignTokens.blurLight),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .toggleLightDark(
                                currentBrightness:
                                    Theme.of(context).brightness,
                              ),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? AppColors.surfaceElevatedDark
                                      .withValues(alpha: 0.65)
                                  : Colors.white.withValues(alpha: 0.72),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : Colors.white.withValues(alpha: 0.88),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.25 : 0.05,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              size: 20,
                              color: isDark
                                  ? AppColors.secondaryLight
                                  : AppColors.primaryMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
        child: AnimatedContainer(
          duration: DesignTokens.fastMotion,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.24),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected
                  ? Colors.white
                  : (isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceElevatedDark.withValues(alpha: 0.62)
            : Colors.white.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.88),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isDark ? AppColors.trustTealBright : AppColors.trustTealDark,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                fontSize: 11,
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
}
