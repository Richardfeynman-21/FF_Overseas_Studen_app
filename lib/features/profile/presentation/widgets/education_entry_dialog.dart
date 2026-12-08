import 'package:flutter/material.dart';
import '../../domain/models/profile_models.dart';

class EducationEntryDialog extends StatefulWidget {
  final EducationItemModel? initialItem;

  const EducationEntryDialog({super.key, this.initialItem});

  @override
  State<EducationEntryDialog> createState() => _EducationEntryDialogState();
}

class _EducationEntryDialogState extends State<EducationEntryDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _institutionController;
  late TextEditingController _degreeController;
  late TextEditingController _fieldController;
  late TextEditingController _gradeController;
  late TextEditingController _startYearController;
  late TextEditingController _gradYearController;
  late TextEditingController _countryController;

  late String _selectedGradingScheme;
  late bool _hasCertificate;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _institutionController =
        TextEditingController(text: item?.institutionName ?? '');
    _degreeController = TextEditingController(text: item?.degreeLevel ?? '');
    _fieldController = TextEditingController(text: item?.fieldOfStudy ?? '');
    _gradeController = TextEditingController(text: item?.gradeScore ?? '');
    _startYearController =
        TextEditingController(text: item?.startYear ?? '2020');
    _gradYearController =
        TextEditingController(text: item?.graduationYear ?? '2024');
    _countryController = TextEditingController(text: item?.country ?? 'India');

    _selectedGradingScheme = item?.gradingScheme ?? 'CGPA (out of 10)';
    _hasCertificate = item?.hasCertificate ?? true;
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _gradeController.dispose();
    _startYearController.dispose();
    _gradYearController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final entry = EducationItemModel(
        id: widget.initialItem?.id ??
            'edu-${DateTime.now().millisecondsSinceEpoch}',
        institutionName: _institutionController.text.trim(),
        country: _countryController.text.trim(),
        degreeLevel: _degreeController.text.trim(),
        fieldOfStudy: _fieldController.text.trim(),
        gradingScheme: _selectedGradingScheme,
        gradeScore: _gradeController.text.trim(),
        startYear: _startYearController.text.trim(),
        graduationYear: _gradYearController.text.trim(),
        hasCertificate: _hasCertificate,
      );
      Navigator.of(context).pop(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialItem != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Education Record' : 'Add Education Record'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Institution / University *',
                  hintText: 'e.g. Delhi Technological University',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _degreeController,
                decoration: const InputDecoration(
                  labelText: 'Degree Level *',
                  hintText: 'e.g. Bachelor of Technology / Class XII',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fieldController,
                decoration: const InputDecoration(
                  labelText: 'Field of Study *',
                  hintText: 'e.g. Computer Engineering / Science',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedGradingScheme,
                decoration: const InputDecoration(labelText: 'Grading Scheme'),
                items: const [
                  DropdownMenuItem(
                      value: 'CGPA (out of 10)',
                      child: Text('CGPA (out of 10)')),
                  DropdownMenuItem(
                      value: 'Percentage (%)', child: Text('Percentage (%)')),
                  DropdownMenuItem(
                      value: 'GPA (out of 4.0)',
                      child: Text('GPA (out of 4.0)')),
                  DropdownMenuItem(
                      value: 'Grade (A-F)', child: Text('Grade (A-F)')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedGradingScheme = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _gradeController,
                decoration: const InputDecoration(
                  labelText: 'Grade / Score *',
                  hintText: 'e.g. 8.8 / 10 or 92%',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startYearController,
                      decoration: const InputDecoration(
                        labelText: 'Start Year',
                        hintText: '2020',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _gradYearController,
                      decoration: const InputDecoration(
                        labelText: 'Graduation Year *',
                        hintText: '2024',
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _countryController,
                decoration: const InputDecoration(
                  labelText: 'Country of Study',
                  hintText: 'India',
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Official Degree / Certificate Available'),
                subtitle:
                    const Text('Marksheets or transcripts ready to upload'),
                value: _hasCertificate,
                onChanged: (v) => setState(() => _hasCertificate = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 44),
          ),
          child: Text(isEditing ? 'Save Changes' : 'Add Record'),
        ),
      ],
    );
  }
}
