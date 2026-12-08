import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/models/profile_models.dart';

class VisaPermitsSection extends StatefulWidget {
  final VisaPermitsModel visaPermits;
  final bool isSaving;
  final Function(VisaPermitsModel updated) onSave;
  final VoidCallback onFinish;

  const VisaPermitsSection({
    super.key,
    required this.visaPermits,
    this.isSaving = false,
    required this.onSave,
    required this.onFinish,
  });

  @override
  State<VisaPermitsSection> createState() => _VisaPermitsSectionState();
}

class _VisaPermitsSectionState extends State<VisaPermitsSection> {
  late bool _hasPriorRefusal;
  late String _refusalCountry;
  late TextEditingController _refusalYearCtrl;
  late TextEditingController _refusalCategoryCtrl;
  late TextEditingController _refusalExplanationCtrl;
  late TextEditingController _notesCtrl;

  late List<String> _activePermits;

  final List<String> _standardPermitOptions = const [
    'USA B1/B2 Visitor Visa (Valid until 2028)',
    'Canadian Tourist Visa (TRV)',
    'UK Standard Visitor Visa',
    'Schengen Tourist Visa',
    'Australian Subclass 600 Visitor Visa',
  ];

  @override
  void initState() {
    super.initState();
    final v = widget.visaPermits;
    _hasPriorRefusal = v.hasPriorRefusal;
    _refusalCountry = v.refusalCountry;
    _refusalYearCtrl = TextEditingController(text: v.refusalYear);
    _refusalCategoryCtrl = TextEditingController(text: v.refusalCategory);
    _refusalExplanationCtrl = TextEditingController(text: v.refusalExplanation);
    _notesCtrl = TextEditingController(text: v.additionalNotes);
    _activePermits = List<String>.from(v.activePermits);
  }

  @override
  void dispose() {
    _refusalYearCtrl.dispose();
    _refusalCategoryCtrl.dispose();
    _refusalExplanationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final updated = widget.visaPermits.copyWith(
      hasPriorRefusal: _hasPriorRefusal,
      refusalCountry: _refusalCountry,
      refusalYear: _refusalYearCtrl.text.trim(),
      refusalCategory: _refusalCategoryCtrl.text.trim(),
      refusalExplanation: _refusalExplanationCtrl.text.trim(),
      activePermits: _activePermits,
      additionalNotes: _notesCtrl.text.trim(),
    );
    widget.onSave(updated);
    widget.onFinish();
  }

  void _togglePermit(String permit) {
    setState(() {
      if (_activePermits.contains(permit)) {
        _activePermits.remove(permit);
      } else {
        _activePermits.add(permit);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prior Visa Refusal Card
        GlassCard(
          enableBlur: false,
          borderRadius: DesignTokens.radiusCard,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildCardHeader('Immigration & Visa History',
                        Icons.gavel_outlined, isDark),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: _hasPriorRefusal,
                    activeThumbColor: AppColors.secondary,
                    onChanged: (v) => setState(() => _hasPriorRefusal = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Have you ever been refused a visa or permit for any country?',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              if (_hasPriorRefusal) ...[
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _refusalCountry,
                  decoration:
                      const InputDecoration(labelText: 'Refusal Country'),
                  items: const [
                    DropdownMenuItem(
                        value: 'Canada', child: Text('Canada 🇨🇦')),
                    DropdownMenuItem(value: 'USA', child: Text('USA 🇺🇸')),
                    DropdownMenuItem(value: 'UK', child: Text('UK 🇬🇧')),
                    DropdownMenuItem(
                        value: 'Australia', child: Text('Australia 🇦🇺')),
                    DropdownMenuItem(
                        value: 'Schengen', child: Text('Schengen Zone 🇪🇺')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _refusalCountry = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _refusalYearCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Year of Refusal',
                          hintText: 'e.g. 2023',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _refusalCategoryCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Visa Category',
                          hintText: 'e.g. Study Permit / Visitor',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _refusalExplanationCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Circumstances & Resolution',
                    hintText:
                        'Explain the reason given (e.g. insufficient financial proof) and how it has since been resolved.',
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.trustTeal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.trustTeal.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: AppColors.trustTeal, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No prior visa refusals. Clean international travel and immigration history.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.trustTeal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Active Visas & Permits Checklist Card
        GlassCard(
          enableBlur: false,
          borderRadius: DesignTokens.radiusCard,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader('Active Visas & Travel Permits',
                  Icons.card_travel_outlined, isDark),
              const SizedBox(height: 12),
              Text(
                'Select any currently valid visas or permits you hold:',
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 12),
              ..._standardPermitOptions.map((permit) {
                final isChecked = _activePermits.contains(permit);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    permit,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      fontWeight:
                          isChecked ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  value: isChecked,
                  activeColor: AppColors.trustTeal,
                  onChanged: (_) => _togglePermit(permit),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Home Ties & Motivation Card
        GlassCard(
          enableBlur: false,
          borderRadius: DesignTokens.radiusCard,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader('Ties to Home Country & Career Intent',
                  Icons.anchor_outlined, isDark),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Home Ties & Return Plan Declaration',
                  hintText:
                      'Describe your family ties, career prospects in your home country, and post-study return intent.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Save & Finish Profile Button
        GlassButton(
          label: widget.isSaving ? 'Saving Profile...' : 'Save & Update Profile',
          icon: Icons.check_rounded,
          isLoading: widget.isSaving,
          onPressed: widget.isSaving ? null : _submit,
        ),
      ],
    );
  }

  Widget _buildCardHeader(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon,
            size: 18,
            color: isDark ? AppColors.trustTealBright : AppColors.sapphireBlue),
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
