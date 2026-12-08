import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/models/profile_models.dart';

class GeneralInfoSection extends StatefulWidget {
  final GeneralInfoModel generalInfo;
  final bool isSaving;
  final Function(GeneralInfoModel updated) onSave;
  final VoidCallback onContinue;

  const GeneralInfoSection({
    super.key,
    required this.generalInfo,
    this.isSaving = false,
    required this.onSave,
    required this.onContinue,
  });

  @override
  State<GeneralInfoSection> createState() => _GeneralInfoSectionState();
}

class _GeneralInfoSectionState extends State<GeneralInfoSection> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _dobController;
  late TextEditingController _passportNumController;
  late TextEditingController _passportExpController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _postalCodeController;

  late String _selectedCitizenship;
  late String _selectedTargetCountry;
  late String _selectedTargetDegree;
  late String _selectedTargetIntake;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final info = widget.generalInfo;
    _firstNameController = TextEditingController(text: info.firstName);
    _lastNameController = TextEditingController(text: info.lastName);
    _emailController = TextEditingController(text: info.email);
    _phoneController = TextEditingController(text: info.phone);
    _dobController = TextEditingController(text: info.dateOfBirth);
    _passportNumController = TextEditingController(text: info.passportNumber);
    _passportExpController = TextEditingController(text: info.passportExpiry);
    _addressController = TextEditingController(text: info.addressLine);
    _cityController = TextEditingController(text: info.city);
    _stateController = TextEditingController(text: info.state);
    _postalCodeController = TextEditingController(text: info.postalCode);

    _selectedCitizenship = info.citizenship;
    _selectedTargetCountry = info.targetCountry;
    _selectedTargetDegree = info.targetDegree;
    _selectedTargetIntake = info.targetIntake;
  }

  @override
  void didUpdateWidget(covariant GeneralInfoSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.generalInfo != widget.generalInfo) {
      _firstNameController.text = widget.generalInfo.firstName;
      _lastNameController.text = widget.generalInfo.lastName;
      _emailController.text = widget.generalInfo.email;
      _phoneController.text = widget.generalInfo.phone;
      _dobController.text = widget.generalInfo.dateOfBirth;
      _passportNumController.text = widget.generalInfo.passportNumber;
      _passportExpController.text = widget.generalInfo.passportExpiry;
      _addressController.text = widget.generalInfo.addressLine;
      _cityController.text = widget.generalInfo.city;
      _stateController.text = widget.generalInfo.state;
      _postalCodeController.text = widget.generalInfo.postalCode;
      _selectedCitizenship = widget.generalInfo.citizenship;
      _selectedTargetCountry = widget.generalInfo.targetCountry;
      _selectedTargetDegree = widget.generalInfo.targetDegree;
      _selectedTargetIntake = widget.generalInfo.targetIntake;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _passportNumController.dispose();
    _passportExpController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      final updated = widget.generalInfo.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        dateOfBirth: _dobController.text.trim(),
        citizenship: _selectedCitizenship,
        passportNumber: _passportNumController.text.trim(),
        passportExpiry: _passportExpController.text.trim(),
        addressLine: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        targetCountry: _selectedTargetCountry,
        targetDegree: _selectedTargetDegree,
        targetIntake: _selectedTargetIntake,
      );
      widget.onSave(updated);
      widget.onContinue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Personal Details Card
          GlassCard(
            enableBlur: false,
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(
                    'Personal Details', Icons.person_outline, isDark),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameController,
                        decoration:
                            const InputDecoration(labelText: 'First Name *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lastNameController,
                        decoration:
                            const InputDecoration(labelText: 'Last Name *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _emailController,
                        decoration:
                            const InputDecoration(labelText: 'Email Address *'),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Invalid email'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        decoration:
                            const InputDecoration(labelText: 'Phone Number *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dobController,
                        decoration: const InputDecoration(
                          labelText: 'Date of Birth (YYYY-MM-DD)',
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _selectedCitizenship,
                        decoration:
                            const InputDecoration(labelText: 'Citizenship'),
                        items: const [
                          DropdownMenuItem(
                              value: 'Indian', child: Text('Indian')),
                          DropdownMenuItem(
                              value: 'Nepalese', child: Text('Nepalese')),
                          DropdownMenuItem(
                              value: 'Bangladeshi', child: Text('Bangladeshi')),
                          DropdownMenuItem(
                              value: 'Sri Lankan', child: Text('Sri Lankan')),
                          DropdownMenuItem(
                              value: 'Other', child: Text('Other')),
                        ],
                        onChanged: (v) {
                          if (v != null)
                            setState(() => _selectedCitizenship = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Passport Details Card
          GlassCard(
            enableBlur: false,
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(
                    'Passport Identification', Icons.badge_outlined, isDark),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _passportNumController,
                        decoration: const InputDecoration(
                          labelText: 'Passport Number *',
                          hintText: 'e.g. M8472910',
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _passportExpController,
                        decoration: const InputDecoration(
                          labelText: 'Passport Expiry *',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Residential Address Card
          GlassCard(
            enableBlur: false,
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(
                    'Residential Address', Icons.home_outlined, isDark),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration:
                      const InputDecoration(labelText: 'Street Address'),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 340) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _cityController,
                                  decoration:
                                      const InputDecoration(labelText: 'City'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _stateController,
                                  decoration: const InputDecoration(
                                      labelText: 'State'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _postalCodeController,
                            decoration:
                                const InputDecoration(labelText: 'Postal Code'),
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _cityController,
                            decoration:
                                const InputDecoration(labelText: 'City'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _stateController,
                            decoration: const InputDecoration(
                                labelText: 'State / Province'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _postalCodeController,
                            decoration:
                                const InputDecoration(labelText: 'Postal Code'),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Study Preferences Card
          GlassCard(
            enableBlur: false,
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(
                    'Study Abroad Preferences', Icons.public_outlined, isDark),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedTargetCountry,
                  decoration:
                      const InputDecoration(labelText: 'Target Study Country'),
                  items: const [
                    DropdownMenuItem(
                        value: 'Canada', child: Text('Canada 🇨🇦')),
                    DropdownMenuItem(value: 'USA', child: Text('USA 🇺🇸')),
                    DropdownMenuItem(
                        value: 'UK', child: Text('United Kingdom 🇬🇧')),
                    DropdownMenuItem(
                        value: 'Australia', child: Text('Australia 🇦🇺')),
                    DropdownMenuItem(
                        value: 'Germany', child: Text('Germany 🇩🇪')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedTargetCountry = v);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _selectedTargetDegree,
                        decoration: const InputDecoration(
                            labelText: 'Target Degree Level'),
                        items: const [
                          DropdownMenuItem(
                              value: 'Bachelor',
                              child: Text('Bachelor Degree')),
                          DropdownMenuItem(
                              value: 'Master', child: Text('Master Degree')),
                          DropdownMenuItem(
                              value: 'Doctorate',
                              child: Text('Doctorate / PhD')),
                          DropdownMenuItem(
                              value: 'Diploma',
                              child: Text('Post-Grad Diploma')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedTargetDegree = v);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _selectedTargetIntake,
                        decoration:
                            const InputDecoration(labelText: 'Target Intake'),
                        items: const [
                          DropdownMenuItem(
                              value: 'Fall 2026',
                              child: Text('Fall 2026 (Sep)')),
                          DropdownMenuItem(
                              value: 'Spring 2027',
                              child: Text('Spring 2027 (Jan)')),
                          DropdownMenuItem(
                              value: 'Summer 2027',
                              child: Text('Summer 2027 (May)')),
                          DropdownMenuItem(
                              value: 'Fall 2027',
                              child: Text('Fall 2027 (Sep)')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedTargetIntake = v);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Save & Continue Button
          GlassButton(
            label: widget.isSaving ? 'Saving...' : 'Save & Continue to Academics',
            trailingIcon: Icons.arrow_forward_rounded,
            isLoading: widget.isSaving,
            onPressed: widget.isSaving ? null : _submitForm,
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 18, color: isDark ? AppColors.trustTealBright : AppColors.sapphireBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
        ),
      ],
    );
  }
}
