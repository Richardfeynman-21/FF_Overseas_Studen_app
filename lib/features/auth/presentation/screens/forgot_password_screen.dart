import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/animated_gradient_backdrop.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_input_field.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final success = await ref
        .read(authProvider.notifier)
        .forgotPassword(email: _emailController.text.trim());

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        if (success) _submitted = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = MediaQuery.sizeOf(context).width < 360;

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next is AuthError) {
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
        appBar: GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: false,
          title: 'Reset Password',
          subtitle: 'Account Recovery',
          onBack: () => context.go(AppRoutes.login),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 20,
                16,
                isCompact ? 16 : 20,
                28,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: GlassCard(
                  borderRadius: 28,
                  blurSigma: DesignTokens.blurStrong,
                  padding: EdgeInsets.all(isCompact ? 20 : 24),
                  child: _submitted
                      ? _buildSuccessView(isDark)
                      : _buildFormView(isDark),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(bool isDark) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark
                          ? AppColors.sapphireBright
                          : AppColors.sapphireBlue)
                      .withValues(alpha: isDark ? 0.22 : 0.12),
                  border: Border.all(
                    color: (isDark
                            ? AppColors.sapphireBright
                            : AppColors.sapphireBlue)
                        .withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  Icons.lock_reset_rounded,
                  size: 22,
                  color: isDark
                      ? AppColors.sapphireBright
                      : AppColors.sapphireBlue,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 3.5,
                decoration: BoxDecoration(
                  gradient: AppColors.swooshGradient,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Reset Password',
            style: AppTextStyles.headlineLarge.copyWith(
              color:
                  isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter the email associated with your account and we\'ll send you a recovery link.',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 13,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 22),
          GlassInputField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'student@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onFieldSubmitted: (_) => _handleSubmit(),
          ),
          const SizedBox(height: 22),
          GlassButton(
            label: 'Send Reset Link',
            trailingIcon: Icons.arrow_forward_rounded,
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _handleSubmit,
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: () => context.go(AppRoutes.login),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                minimumSize: const Size(44, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Back to Sign In',
                style: AppTextStyles.labelMedium.copyWith(
                  color: isDark
                      ? AppColors.trustTealBright
                      : AppColors.trustTealDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(bool isDark) {
    final tealAccent =
        isDark ? AppColors.trustTealBright : AppColors.trustTealDark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.trustTeal.withValues(alpha: isDark ? 0.22 : 0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: tealAccent.withValues(alpha: 0.35),
            ),
          ),
          child: Icon(
            Icons.check_circle_outline_rounded,
            color: tealAccent,
            size: 38,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Check Your Email',
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineMedium.copyWith(
            fontWeight: FontWeight.w800,
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We have sent password reset instructions to ${_emailController.text}',
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 13,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        GlassButton(
          label: 'Back to Sign In',
          icon: Icons.arrow_back_rounded,
          onPressed: () => context.go(AppRoutes.login),
        ),
      ],
    );
  }
}
