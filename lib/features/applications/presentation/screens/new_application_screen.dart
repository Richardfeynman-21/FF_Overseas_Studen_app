import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../providers/applications_provider.dart';

/// Screen allowing student to submit a new university application into their pipeline.
class NewApplicationScreen extends ConsumerStatefulWidget {
  const NewApplicationScreen({super.key});

  @override
  ConsumerState<NewApplicationScreen> createState() =>
      _NewApplicationScreenState();
}

class _NewApplicationScreenState extends ConsumerState<NewApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courseController = TextEditingController();

  String? _selectedCountry;
  University? _selectedUniversity;
  String _selectedDegreeLevel = 'Master';
  String _selectedIntake = 'Fall 2026';

  final List<String> _countries = [
    'All Countries',
    'Canada',
    'USA',
    'UK',
    'Australia',
    'Germany',
  ];

  final List<String> _intakes = [
    'Fall 2026',
    'Spring 2027',
    'Fall 2027',
  ];

  final List<String> _degreeLevels = [
    'Master',
    'Bachelor',
    'Doctorate',
  ];

  @override
  void dispose() {
    _courseController.dispose();
    super.dispose();
  }

  InputDecoration _glassFieldDecoration({
    required bool isDark,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    final radius = BorderRadius.circular(14);
    final fillColor = isDark
        ? AppColors.surfaceElevatedDark.withValues(alpha: 0.60)
        : Colors.white.withValues(alpha: 0.78);
    final borderColor = isDark
        ? AppColors.borderDark
        : Colors.white.withValues(alpha: 0.90);

    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: fillColor,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: isDark ? AppColors.sapphireBright : AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredUnis = state.availableUniversities.where((u) {
      if (_selectedCountry == null || _selectedCountry == 'All Countries') {
        return true;
      }
      return u.country.toLowerCase() == _selectedCountry!.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const GlassAppBar(
        showBackButton: true,
        showBrandLogo: false,
        showNotificationButton: false,
        title: 'New Application',
        subtitle: 'Start your university journey',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.pagePadding,
          14,
          DesignTokens.pagePadding,
          112,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Banner Glass Card
              GlassCard(
                borderRadius: DesignTokens.radiusCard,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppColors.sapphireBright
                                : AppColors.sapphireBlue)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.school_rounded,
                        color: isDark
                            ? AppColors.sapphireBright
                            : AppColors.sapphireBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Target Program Selection',
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Submit your choice to initiate your 7-stage application journey.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Glass Form Card
              GlassCard(
                borderRadius: DesignTokens.radiusCard,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Destination Country',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCountry ?? 'All Countries',
                      isExpanded: true,
                      decoration: _glassFieldDecoration(
                        isDark: isDark,
                        prefixIcon: Icons.public_rounded,
                      ),
                      items: _countries.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCountry = val;
                          _selectedUniversity = null;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Target University',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<University>(
                      key: ValueKey(_selectedCountry),
                      initialValue: _selectedUniversity,
                      isExpanded: true,
                      hint: const Text('Select a university from catalog'),
                      decoration: _glassFieldDecoration(
                        isDark: isDark,
                        prefixIcon: Icons.apartment_rounded,
                      ),
                      items: filteredUnis.map((uni) {
                        return DropdownMenuItem(
                          value: uni,
                          child: Text(
                            '${uni.name} (${uni.country})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      validator: (val) {
                        if (val == null) {
                          return 'Please select a target university';
                        }
                        return null;
                      },
                      onChanged: (uni) {
                        setState(() {
                          _selectedUniversity = uni;
                          if (uni != null && uni.courses.isNotEmpty) {
                            _courseController.text =
                                uni.courses.first.courseName;
                          }
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Desired Program / Course Major',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _courseController,
                      decoration: _glassFieldDecoration(
                        isDark: isDark,
                        hintText: 'e.g. MSc Computer Science',
                        prefixIcon: Icons.menu_book_rounded,
                        suffixIcon: _selectedUniversity != null &&
                                _selectedUniversity!.courses.isNotEmpty
                            ? PopupMenuButton<String>(
                                icon: const Icon(
                                    Icons.arrow_drop_down_circle_outlined),
                                tooltip: 'Choose university course',
                                onSelected: (courseName) {
                                  _courseController.text = courseName;
                                },
                                itemBuilder: (context) {
                                  return _selectedUniversity!.courses.map((c) {
                                    return PopupMenuItem(
                                      value: c.courseName,
                                      child: Text(c.courseName),
                                    );
                                  }).toList();
                                },
                              )
                            : null,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter desired course or program';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Degree Level',
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedDegreeLevel,
                                isExpanded: true,
                                decoration:
                                    _glassFieldDecoration(isDark: isDark),
                                items: _degreeLevels.map((lvl) {
                                  return DropdownMenuItem(
                                      value: lvl, child: Text(lvl));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedDegreeLevel = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Target Intake',
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedIntake,
                                isExpanded: true,
                                decoration:
                                    _glassFieldDecoration(isDark: isDark),
                                items: _intakes.map((itk) {
                                  return DropdownMenuItem(
                                      value: itk, child: Text(itk));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedIntake = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              GlassButton(
                label: 'Submit Application Request',
                variant: GlassButtonVariant.primary,
                icon: Icons.send_rounded,
                isLoading: state.isSubmitting,
                onPressed: state.isSubmitting ? null : _submitApplication,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUniversity == null) return;

    try {
      final app =
          await ref.read(applicationsProvider.notifier).createApplication(
                universityId: _selectedUniversity!.id,
                courseName: _courseController.text.trim(),
                degreeLevel: _selectedDegreeLevel,
                intake: _selectedIntake,
              );

      if (mounted) {
        GlassToast.show(
          context,
          message: 'Application initiated for ${app.universityName}!',
          type: GlassToastType.success,
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        GlassToast.show(
          context,
          message: 'Failed to submit application: $e',
          type: GlassToastType.error,
        );
      }
    }
  }
}
