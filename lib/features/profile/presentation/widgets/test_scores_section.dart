import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_chip.dart';
import '../../domain/models/profile_models.dart';

class TestScoresSection extends StatefulWidget {
  final TestScoresModel testScores;
  final bool isSaving;
  final Function(TestScoresModel updated) onSave;
  final VoidCallback onContinue;

  const TestScoresSection({
    super.key,
    required this.testScores,
    this.isSaving = false,
    required this.onSave,
    required this.onContinue,
  });

  @override
  State<TestScoresSection> createState() => _TestScoresSectionState();
}

class _TestScoresSectionState extends State<TestScoresSection> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedEnglishTest;
  late TextEditingController _ieltsOverallCtrl;
  late TextEditingController _ieltsListeningCtrl;
  late TextEditingController _ieltsReadingCtrl;
  late TextEditingController _ieltsWritingCtrl;
  late TextEditingController _ieltsSpeakingCtrl;
  late TextEditingController _ieltsDateCtrl;

  late TextEditingController _toeflTotalCtrl;
  late TextEditingController _toeflReadingCtrl;
  late TextEditingController _toeflListeningCtrl;
  late TextEditingController _toeflSpeakingCtrl;
  late TextEditingController _toeflWritingCtrl;
  late TextEditingController _toeflDateCtrl;

  late TextEditingController _pteOverallCtrl;
  late TextEditingController _pteDateCtrl;

  late TextEditingController _duolingoScoreCtrl;
  late TextEditingController _duolingoDateCtrl;

  late bool _hasAptitudeTest;
  late String _selectedAptitudeTest;

  late TextEditingController _greTotalCtrl;
  late TextEditingController _greVerbalCtrl;
  late TextEditingController _greVerbalPctCtrl;
  late TextEditingController _greQuantCtrl;
  late TextEditingController _greQuantPctCtrl;
  late TextEditingController _greAwaCtrl;
  late TextEditingController _greAwaPctCtrl;
  late TextEditingController _greDateCtrl;

  late TextEditingController _gmatTotalCtrl;
  late TextEditingController _gmatVerbalCtrl;
  late TextEditingController _gmatQuantCtrl;
  late TextEditingController _gmatIrCtrl;
  late TextEditingController _gmatAwaCtrl;
  late TextEditingController _gmatDateCtrl;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final t = widget.testScores;
    _selectedEnglishTest = t.englishTestType;

    _ieltsOverallCtrl = TextEditingController(text: t.ieltsOverall);
    _ieltsListeningCtrl = TextEditingController(text: t.ieltsListening);
    _ieltsReadingCtrl = TextEditingController(text: t.ieltsReading);
    _ieltsWritingCtrl = TextEditingController(text: t.ieltsWriting);
    _ieltsSpeakingCtrl = TextEditingController(text: t.ieltsSpeaking);
    _ieltsDateCtrl = TextEditingController(text: t.ieltsExamDate);

    _toeflTotalCtrl = TextEditingController(text: t.toeflTotal);
    _toeflReadingCtrl = TextEditingController(text: t.toeflReading);
    _toeflListeningCtrl = TextEditingController(text: t.toeflListening);
    _toeflSpeakingCtrl = TextEditingController(text: t.toeflSpeaking);
    _toeflWritingCtrl = TextEditingController(text: t.toeflWriting);
    _toeflDateCtrl = TextEditingController(text: t.toeflExamDate);

    _pteOverallCtrl = TextEditingController(text: t.pteOverall);
    _pteDateCtrl = TextEditingController(text: t.pteExamDate);

    _duolingoScoreCtrl = TextEditingController(text: t.duolingoScore);
    _duolingoDateCtrl = TextEditingController(text: t.duolingoExamDate);

    _hasAptitudeTest = t.hasAptitudeTest;
    _selectedAptitudeTest = t.aptitudeTestType;

    _greTotalCtrl = TextEditingController(text: t.greTotal);
    _greVerbalCtrl = TextEditingController(text: t.greVerbal);
    _greVerbalPctCtrl = TextEditingController(text: t.greVerbalPercentile);
    _greQuantCtrl = TextEditingController(text: t.greQuant);
    _greQuantPctCtrl = TextEditingController(text: t.greQuantPercentile);
    _greAwaCtrl = TextEditingController(text: t.greAwa);
    _greAwaPctCtrl = TextEditingController(text: t.greAwaPercentile);
    _greDateCtrl = TextEditingController(text: t.greExamDate);

    _gmatTotalCtrl = TextEditingController(text: t.gmatTotal);
    _gmatVerbalCtrl = TextEditingController(text: t.gmatVerbal);
    _gmatQuantCtrl = TextEditingController(text: t.gmatQuant);
    _gmatIrCtrl = TextEditingController(text: t.gmatIr);
    _gmatAwaCtrl = TextEditingController(text: t.gmatAwa);
    _gmatDateCtrl = TextEditingController(text: t.gmatExamDate);
  }

  @override
  void dispose() {
    _ieltsOverallCtrl.dispose();
    _ieltsListeningCtrl.dispose();
    _ieltsReadingCtrl.dispose();
    _ieltsWritingCtrl.dispose();
    _ieltsSpeakingCtrl.dispose();
    _ieltsDateCtrl.dispose();
    _toeflTotalCtrl.dispose();
    _toeflReadingCtrl.dispose();
    _toeflListeningCtrl.dispose();
    _toeflSpeakingCtrl.dispose();
    _toeflWritingCtrl.dispose();
    _toeflDateCtrl.dispose();
    _pteOverallCtrl.dispose();
    _pteDateCtrl.dispose();
    _duolingoScoreCtrl.dispose();
    _duolingoDateCtrl.dispose();
    _greTotalCtrl.dispose();
    _greVerbalCtrl.dispose();
    _greVerbalPctCtrl.dispose();
    _greQuantCtrl.dispose();
    _greQuantPctCtrl.dispose();
    _greAwaCtrl.dispose();
    _greAwaPctCtrl.dispose();
    _greDateCtrl.dispose();
    _gmatTotalCtrl.dispose();
    _gmatVerbalCtrl.dispose();
    _gmatQuantCtrl.dispose();
    _gmatIrCtrl.dispose();
    _gmatAwaCtrl.dispose();
    _gmatDateCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final updated = widget.testScores.copyWith(
        englishTestType: _selectedEnglishTest,
        ieltsOverall: _ieltsOverallCtrl.text.trim(),
        ieltsListening: _ieltsListeningCtrl.text.trim(),
        ieltsReading: _ieltsReadingCtrl.text.trim(),
        ieltsWriting: _ieltsWritingCtrl.text.trim(),
        ieltsSpeaking: _ieltsSpeakingCtrl.text.trim(),
        ieltsExamDate: _ieltsDateCtrl.text.trim(),
        toeflTotal: _toeflTotalCtrl.text.trim(),
        toeflReading: _toeflReadingCtrl.text.trim(),
        toeflListening: _toeflListeningCtrl.text.trim(),
        toeflSpeaking: _toeflSpeakingCtrl.text.trim(),
        toeflWriting: _toeflWritingCtrl.text.trim(),
        toeflExamDate: _toeflDateCtrl.text.trim(),
        pteOverall: _pteOverallCtrl.text.trim(),
        pteExamDate: _pteDateCtrl.text.trim(),
        duolingoScore: _duolingoScoreCtrl.text.trim(),
        duolingoExamDate: _duolingoDateCtrl.text.trim(),
        hasAptitudeTest: _hasAptitudeTest,
        aptitudeTestType: _selectedAptitudeTest,
        greTotal: _greTotalCtrl.text.trim(),
        greVerbal: _greVerbalCtrl.text.trim(),
        greVerbalPercentile: _greVerbalPctCtrl.text.trim(),
        greQuant: _greQuantCtrl.text.trim(),
        greQuantPercentile: _greQuantPctCtrl.text.trim(),
        greAwa: _greAwaCtrl.text.trim(),
        greAwaPercentile: _greAwaPctCtrl.text.trim(),
        greExamDate: _greDateCtrl.text.trim(),
        gmatTotal: _gmatTotalCtrl.text.trim(),
        gmatVerbal: _gmatVerbalCtrl.text.trim(),
        gmatQuant: _gmatQuantCtrl.text.trim(),
        gmatIr: _gmatIrCtrl.text.trim(),
        gmatAwa: _gmatAwaCtrl.text.trim(),
        gmatExamDate: _gmatDateCtrl.text.trim(),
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
          // English Proficiency Card
          GlassCard(
            enableBlur: false,
            borderRadius: DesignTokens.radiusCard,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader('English Language Proficiency',
                    Icons.language_outlined, isDark),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedEnglishTest,
                  decoration: const InputDecoration(labelText: 'Exam Taken'),
                  items: const [
                    DropdownMenuItem(
                        value: 'IELTS', child: Text('IELTS Academic')),
                    DropdownMenuItem(value: 'TOEFL', child: Text('TOEFL iBT')),
                    DropdownMenuItem(value: 'PTE', child: Text('PTE Academic')),
                    DropdownMenuItem(
                        value: 'Duolingo',
                        child: Text('Duolingo English Test (DET)')),
                    DropdownMenuItem(
                        value: 'Exempted',
                        child: Text('Exempted / Native Speaker')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedEnglishTest = v);
                  },
                ),
                const SizedBox(height: 16),
                if (_selectedEnglishTest == 'IELTS') _buildIeltsInputs(),
                if (_selectedEnglishTest == 'TOEFL') _buildToeflInputs(),
                if (_selectedEnglishTest == 'PTE') _buildPteInputs(),
                if (_selectedEnglishTest == 'Duolingo') _buildDuolingoInputs(),
                if (_selectedEnglishTest == 'Exempted')
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.trustTeal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'You have marked English proficiency as exempted. Your academic transcripts with English instruction will be reviewed by admissions.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Standardized Aptitude Tests (GRE / GMAT) Card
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
                      child: _buildCardHeader('Graduate Aptitude Tests',
                          Icons.analytics_outlined, isDark),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: _hasAptitudeTest,
                      activeThumbColor: AppColors.trustTeal,
                      onChanged: (v) => setState(() => _hasAptitudeTest = v),
                    ),
                  ],
                ),
                if (_hasAptitudeTest) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      GlassChip(
                        label: 'GRE General',
                        icon: Icons.functions_rounded,
                        isSelected: _selectedAptitudeTest == 'GRE',
                        onTap: () =>
                            setState(() => _selectedAptitudeTest = 'GRE'),
                      ),
                      GlassChip(
                        label: 'GMAT Focus',
                        icon: Icons.bar_chart_rounded,
                        isSelected: _selectedAptitudeTest == 'GMAT',
                        onTap: () =>
                            setState(() => _selectedAptitudeTest = 'GMAT'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_selectedAptitudeTest == 'GRE') _buildGreInputs(),
                  if (_selectedAptitudeTest == 'GMAT') _buildGmatInputs(),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    'No standardized aptitude test submitted. Many top Master programs waive GRE for high CGPA applicants.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Save & Continue Button
          GlassButton(
            label: widget.isSaving
                ? 'Saving...'
                : 'Save & Continue to Visas',
            trailingIcon: Icons.arrow_forward_rounded,
            isLoading: widget.isSaving,
            onPressed: widget.isSaving ? null : _submit,
          ),
        ],
      ),
    );
  }

  Widget _buildIeltsInputs() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _ieltsOverallCtrl,
                decoration: const InputDecoration(labelText: 'Overall Band *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _ieltsDateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Exam Date',
                  suffixIcon: Icon(Icons.calendar_today, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 360) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ieltsListeningCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Listening'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _ieltsReadingCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Reading'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ieltsWritingCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Writing'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _ieltsSpeakingCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Speaking'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ieltsListeningCtrl,
                    decoration: const InputDecoration(labelText: 'Listening'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _ieltsReadingCtrl,
                    decoration: const InputDecoration(labelText: 'Reading'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _ieltsWritingCtrl,
                    decoration: const InputDecoration(labelText: 'Writing'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _ieltsSpeakingCtrl,
                    decoration: const InputDecoration(labelText: 'Speaking'),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildToeflInputs() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _toeflTotalCtrl,
                decoration: const InputDecoration(labelText: 'Total Score *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _toeflDateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Exam Date',
                  suffixIcon: Icon(Icons.calendar_today, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 360) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _toeflReadingCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Reading'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _toeflListeningCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Listening'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _toeflSpeakingCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Speaking'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _toeflWritingCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Writing'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _toeflReadingCtrl,
                    decoration: const InputDecoration(labelText: 'Reading'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _toeflListeningCtrl,
                    decoration: const InputDecoration(labelText: 'Listening'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _toeflSpeakingCtrl,
                    decoration: const InputDecoration(labelText: 'Speaking'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _toeflWritingCtrl,
                    decoration: const InputDecoration(labelText: 'Writing'),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildPteInputs() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _pteOverallCtrl,
            decoration: const InputDecoration(labelText: 'Overall Score *'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _pteDateCtrl,
            decoration: const InputDecoration(
              labelText: 'Exam Date',
              suffixIcon: Icon(Icons.calendar_today, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDuolingoInputs() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _duolingoScoreCtrl,
            decoration: const InputDecoration(labelText: 'DET Score *'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _duolingoDateCtrl,
            decoration: const InputDecoration(
              labelText: 'Exam Date',
              suffixIcon: Icon(Icons.calendar_today, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGreInputs() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _greTotalCtrl,
                decoration:
                    const InputDecoration(labelText: 'Total GRE Score *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _greDateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Exam Date',
                  suffixIcon: Icon(Icons.calendar_today, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _greVerbalCtrl,
                decoration:
                    const InputDecoration(labelText: 'Verbal (130-170)'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _greQuantCtrl,
                decoration: const InputDecoration(labelText: 'Quant (130-170)'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _greAwaCtrl,
                decoration: const InputDecoration(labelText: 'AWA (0-6.0)'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGmatInputs() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _gmatTotalCtrl,
                decoration:
                    const InputDecoration(labelText: 'Total GMAT Score *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _gmatDateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Exam Date',
                  suffixIcon: Icon(Icons.calendar_today, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _gmatVerbalCtrl,
                decoration: const InputDecoration(labelText: 'Verbal'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _gmatQuantCtrl,
                decoration: const InputDecoration(labelText: 'Quantitative'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _gmatIrCtrl,
                decoration: const InputDecoration(labelText: 'Data Insights'),
              ),
            ),
          ],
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
