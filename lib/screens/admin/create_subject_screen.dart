import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../providers/subjects_management_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class CreateSubjectScreen extends StatefulWidget {
  final EducationLevel? initialLevel;

  const CreateSubjectScreen({super.key, this.initialLevel});

  @override
  State<CreateSubjectScreen> createState() => _CreateSubjectScreenState();
}

class _CreateSubjectScreenState extends State<CreateSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  EducationLevel _selectedLevel = EducationLevel.middle;
  List<int> _selectedGrades = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLevel != null) {
      _selectedLevel = widget.initialLevel!;
    }
    _updateAvailableGrades();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _updateAvailableGrades() {
    _selectedGrades.clear();
    // Auto-select all grades for the level
    switch (_selectedLevel) {
      case EducationLevel.middle:
        _selectedGrades = [1, 2, 3];
        break;
      case EducationLevel.high:
        _selectedGrades = [1, 2, 3];
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة مادة جديدة'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subject Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم المادة *',
                  hintText: 'مثال: الرياضيات',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال اسم المادة';
                  }
                  if (value.trim().length < 2) {
                    return 'اسم المادة يجب أن يكون حرفين على الأقل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Education Level
              const Text(
                'المرحلة التعليمية *',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: EducationLevel.values.map((level) {
                    return RadioListTile<EducationLevel>(
                      title: Text(Helpers.getEducationLevelArabic(level)),
                      value: level,
                      groupValue: _selectedLevel,
                      onChanged: (value) {
                        setState(() {
                          _selectedLevel = value!;
                          _updateAvailableGrades();
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Grades Selection
              const Text(
                'الصفوف الدراسية *',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: _getGradesForLevel(_selectedLevel).map((grade) {
                    return CheckboxListTile(
                      title: Text(_getGradeArabicName(_selectedLevel, grade)),
                      value: _selectedGrades.contains(grade),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _selectedGrades.add(grade);
                          } else {
                            _selectedGrades.remove(grade);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createSubject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'إضافة المادة',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<int> _getGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return [1, 2, 3];
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  String _getGradeArabicName(EducationLevel level, int grade) {
    switch (level) {
      case EducationLevel.middle:
        return '${Helpers.getGradeArabicName(grade)} المتوسط';
      case EducationLevel.high:
        return '${Helpers.getGradeArabicName(grade)} الثانوي';
    }
  }

  Future<void> _createSubject() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedGrades.isEmpty) {
      Helpers.showErrorSnackBar(context, 'يرجى اختيار صف واحد على الأقل');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider =
          Provider.of<SubjectsManagementProvider>(context, listen: false);

      // Check if subject already exists
      if (provider.subjectExists(_nameController.text.trim(), _selectedLevel)) {
        Helpers.showErrorSnackBar(
            context, 'هذه المادة موجودة بالفعل في هذه المرحلة');
        return;
      }

      final subject = SubjectModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        educationLevel: _selectedLevel,
        grades: _selectedGrades,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await provider.addSubject(subject);

      if (mounted) {
        Helpers.showSnackBar(context, 'تم إضافة المادة بنجاح');
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في إضافة المادة: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
