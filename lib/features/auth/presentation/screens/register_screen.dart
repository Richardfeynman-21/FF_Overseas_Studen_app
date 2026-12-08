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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Form keys for each step
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();

  // Step 1: Account
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Step 2: Personal
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();

  // Step 3: Preferences
  String? _selectedCountry;
  String? _selectedDestination;
  String? _selectedDegree;
  String? _selectedIntake;

  static const List<String> _countries = [
    'India',
    'Nepal',
    'Bangladesh',
    'Sri Lanka',
    'Pakistan',
    'Nigeria',
    'Ghana',
    'Kenya',
    'Vietnam',
    'Philippines',
  ];

  static const List<String> _destinations = [
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
    'Germany',
    'Ireland',
    'New Zealand',
    'Singapore',
  ];

  static const List<String> _degreeLevels = [
    'Bachelors',
    'Masters',
    'PhD',
    'Diploma',
  ];

  static const List<String> _intakes = [
    'Fall 2026',
    'Spring 2027',
    'Fall 2027',
    'Spring 2028',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  GlobalKey<FormState> get _currentFormKey {
    switch (_currentStep) {
      case 0:
        return _step1Key;
      case 1:
        return _step2Key;
      case 2:
        return _step3Key;
      default:
        return _step1Key;
    }
  }

  void _nextStep() {
    if (!_currentFormKey.currentState!.validate()) return;

    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _handleRegister();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _handleRegister() async {
    if (!_step3Key.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    await ref.read(authProvider.notifier).register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim().isNotEmpty
              ? _phoneController.text.trim()
              : null,
          country: _selectedCountry,
          preferredDestination: _selectedDestination,
          preferredDegreeLevel: _selectedDegree,
          preferredIntake: _selectedIntake,
        );

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = MediaQuery.sizeOf(context).width < 360;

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
        appBar: GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: false,
          title: 'Create Account',
          subtitle: 'Step ${_currentStep + 1} of 3',
          onBack: _currentStep > 0
              ? _previousStep
              : () => context.go(AppRoutes.login),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Liquid Glass Step Progress Header
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isCompact ? 16 : 20,
                  8,
                  isCompact ? 16 : 20,
                  4,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: GlassCard(
                    borderRadius: DesignTokens.radiusCard,
                    blurSigma: DesignTokens.blurLight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            _buildStepDot(0, isDark),
                            _buildStepLine(0, isDark),
                            _buildStepDot(1, isDark),
                            _buildStepLine(1, isDark),
                            _buildStepDot(2, isDark),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStepLabel(0, 'Account', isDark,
                                  TextAlign.start),
                            ),
                            Expanded(
                              child: _buildStepLabel(1, 'Personal', isDark,
                                  TextAlign.center),
                            ),
                            Expanded(
                              child: _buildStepLabel(2, 'Preferences', isDark,
                                  TextAlign.end),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStep1(isDark, isCompact),
                    _buildStep2(isDark, isCompact),
                    _buildStep3(isDark, isCompact),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepDot(int step, bool isDark) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    final isCompleted = _currentStep > step;
    final activeColor =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return AnimatedContainer(
      duration: DesignTokens.standardMotion,
      width: isCurrent ? 34 : 28,
      height: isCurrent ? 34 : 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? activeColor
            : (isDark
                ? AppColors.surfaceElevatedDark.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.78)),
        border: Border.all(
          color: isActive
              ? activeColor
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.30),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : Text(
                '${step + 1}',
                style: AppTextStyles.labelMedium.copyWith(
                  color: isActive
                      ? Colors.white
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textMutedLight),
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Widget _buildStepLabel(
    int step,
    String title,
    bool isDark,
    TextAlign align,
  ) {
    final isActive = _currentStep >= step;
    return Text(
      title,
      textAlign: align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.caption.copyWith(
        fontWeight: _currentStep == step ? FontWeight.w700 : FontWeight.w500,
        color: isActive
            ? (isDark ? Colors.white : AppColors.sapphireBlue)
            : (isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight),
      ),
    );
  }

  Widget _buildStepLine(int afterStep, bool isDark) {
    final isActive = _currentStep > afterStep;
    final activeColor =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return Expanded(
      child: AnimatedContainer(
        duration: DesignTokens.standardMotion,
        height: 3,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor
              : (isDark
                  ? AppColors.borderDark
                  : AppColors.borderLight.withValues(alpha: 0.9)),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildStepContainer({
    required bool isCompact,
    required GlobalKey<FormState> formKey,
    required List<Widget> children,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isCompact ? 16 : 20,
        10,
        isCompact ? 16 : 20,
        28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: GlassCard(
            borderRadius: 28,
            blurSigma: DesignTokens.blurStrong,
            padding: EdgeInsets.all(isCompact ? 18 : 24),
            child: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildStepHeader({
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return [
      Container(
        width: 44,
        height: 3.5,
        decoration: BoxDecoration(
          gradient: AppColors.swooshGradient,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        title,
        style: AppTextStyles.headlineLarge.copyWith(
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(
          fontSize: 13,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
      ),
      const SizedBox(height: 22),
    ];
  }

  InputDecoration _glassDropdownDecoration({
    required String hintText,
    required IconData prefixIcon,
    required bool isDark,
  }) {
    final radius = BorderRadius.circular(DesignTokens.radiusMedium);
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: isDark
          ? AppColors.surfaceElevatedDark.withValues(alpha: 0.65)
          : Colors.white.withValues(alpha: 0.72),
      prefixIcon: Icon(
        prefixIcon,
        size: 20,
        color: isDark
            ? AppColors.textSecondaryDark
            : AppColors.textSecondaryLight,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: isDark
              ? AppColors.borderDark
              : Colors.white.withValues(alpha: 0.90),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: isDark
              ? AppColors.borderDark
              : AppColors.borderLight.withValues(alpha: 0.85),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.statusError),
      ),
    );
  }

  Widget _buildDropdownLabel(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AppTextStyles.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
          color:
              isDark ? AppColors.textPrimaryDark : AppColors.textSecondaryLight,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Step 1: Account (Email + Password + Confirm)
  // ---------------------------------------------------------------------------
  Widget _buildStep1(bool isDark, bool isCompact) {
    return _buildStepContainer(
      isCompact: isCompact,
      formKey: _step1Key,
      children: [
        ..._buildStepHeader(
          title: 'Create Account',
          subtitle:
              'Start your overseas education journey with personalized guidance.',
          isDark: isDark,
        ),
        GlassInputField(
          controller: _emailController,
          label: 'Email Address',
          hintText: 'student@example.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: Validators.email,
        ),
        const SizedBox(height: 16),
        GlassInputField(
          controller: _passwordController,
          label: 'Password',
          hintText: 'Create a strong password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          validator: Validators.password,
          suffixIcon: IconButton(
            tooltip: _obscurePassword ? 'Show password' : 'Hide password',
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
        ),
        const SizedBox(height: 16),
        GlassInputField(
          controller: _confirmPasswordController,
          label: 'Confirm Password',
          hintText: 'Re-enter your password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscureConfirm,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _nextStep(),
          validator: (value) =>
              Validators.confirmPassword(value, _passwordController.text),
          suffixIcon: IconButton(
            tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
            icon: Icon(
              _obscureConfirm
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () {
              setState(() => _obscureConfirm = !_obscureConfirm);
            },
          ),
        ),
        const SizedBox(height: 24),
        GlassButton(
          label: 'Continue',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: _nextStep,
        ),
        const SizedBox(height: 16),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Already have an account? ',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  minimumSize: const Size(44, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Sign In',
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
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Step 2: Personal Details (First Name, Last Name, Phone)
  // ---------------------------------------------------------------------------
  Widget _buildStep2(bool isDark, bool isCompact) {
    return _buildStepContainer(
      isCompact: isCompact,
      formKey: _step2Key,
      children: [
        ..._buildStepHeader(
          title: 'Personal Details',
          subtitle:
              'Tell us a bit about yourself so we can personalize your experience.',
          isDark: isDark,
        ),
        GlassInputField(
          controller: _firstNameController,
          label: 'First Name',
          hintText: 'John',
          prefixIcon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
          validator: (value) => Validators.name(value, 'First name'),
        ),
        const SizedBox(height: 16),
        GlassInputField(
          controller: _lastNameController,
          label: 'Last Name',
          hintText: 'Doe',
          prefixIcon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
          validator: (value) => Validators.name(value, 'Last name'),
        ),
        const SizedBox(height: 16),
        GlassInputField(
          controller: _phoneController,
          label: 'Phone Number (optional)',
          hintText: '+91 9876543210',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _nextStep(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            return Validators.phone(value);
          },
        ),
        const SizedBox(height: 24),
        GlassButton(
          label: 'Continue',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: _nextStep,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Step 3: Preferences (Country, Destination, Degree, Intake)
  // ---------------------------------------------------------------------------
  Widget _buildStep3(bool isDark, bool isCompact) {
    final dropdownBg = isDark ? AppColors.surfaceElevatedDark : Colors.white;
    final itemStyle = AppTextStyles.bodyMedium.copyWith(
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
    );

    return _buildStepContainer(
      isCompact: isCompact,
      formKey: _step3Key,
      children: [
        ..._buildStepHeader(
          title: 'Study Preferences',
          subtitle:
              'Help us match you with the best universities and programs.',
          isDark: isDark,
        ),
        _buildDropdownLabel('Country of Residence', isDark),
        DropdownButtonFormField<String>(
          initialValue: _selectedCountry,
          isExpanded: true,
          dropdownColor: dropdownBg,
          style: itemStyle,
          decoration: _glassDropdownDecoration(
            hintText: 'Select your country',
            prefixIcon: Icons.public_rounded,
            isDark: isDark,
          ),
          items: _countries
              .map(
                (c) => DropdownMenuItem(
                  value: c,
                  child: Text(c, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedCountry = value),
          validator: (value) => Validators.required(value, 'Country'),
        ),
        const SizedBox(height: 16),
        _buildDropdownLabel('Preferred Destination', isDark),
        DropdownButtonFormField<String>(
          initialValue: _selectedDestination,
          isExpanded: true,
          dropdownColor: dropdownBg,
          style: itemStyle,
          decoration: _glassDropdownDecoration(
            hintText: 'Select destination',
            prefixIcon: Icons.flight_takeoff_rounded,
            isDark: isDark,
          ),
          items: _destinations
              .map(
                (d) => DropdownMenuItem(
                  value: d,
                  child: Text(d, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedDestination = value),
          validator: (value) =>
              Validators.required(value, 'Preferred destination'),
        ),
        const SizedBox(height: 16),
        _buildDropdownLabel('Preferred Degree Level', isDark),
        DropdownButtonFormField<String>(
          initialValue: _selectedDegree,
          isExpanded: true,
          dropdownColor: dropdownBg,
          style: itemStyle,
          decoration: _glassDropdownDecoration(
            hintText: 'Select degree level',
            prefixIcon: Icons.school_outlined,
            isDark: isDark,
          ),
          items: _degreeLevels
              .map(
                (d) => DropdownMenuItem(
                  value: d,
                  child: Text(d, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedDegree = value),
          validator: (value) => Validators.required(value, 'Degree level'),
        ),
        const SizedBox(height: 16),
        _buildDropdownLabel('Preferred Intake', isDark),
        DropdownButtonFormField<String>(
          initialValue: _selectedIntake,
          isExpanded: true,
          dropdownColor: dropdownBg,
          style: itemStyle,
          decoration: _glassDropdownDecoration(
            hintText: 'Select intake',
            prefixIcon: Icons.calendar_today_outlined,
            isDark: isDark,
          ),
          items: _intakes
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedIntake = value),
          validator: (value) => Validators.required(value, 'Preferred intake'),
        ),
        const SizedBox(height: 24),
        GlassButton(
          label: 'Create Account',
          trailingIcon: Icons.check_rounded,
          isLoading: _isSubmitting,
          onPressed: _isSubmitting ? null : _nextStep,
        ),
      ],
    );
  }
}
