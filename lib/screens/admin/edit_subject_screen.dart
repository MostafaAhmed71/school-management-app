import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../providers/subjects_management_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class EditSubjectScreen extends StatefulWidget {
  final SubjectModel subject;

  const EditSubjectScreen({super.key, required this.subject});

  @override
  State<EditSubjectScreen> createState() => _EditSubjectScreenState();
}

class _EditSubjectScreenState extends State<EditSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  late EducationLevel _selectedLevel;
  late List<int> _selectedGrades;
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.subject.name;
    _selectedLevel = widget.subject.educationLevel;
    _selectedGrades = List.from(widget.subject.grades);
    _isActive = widget.subject.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل المادة'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _saveChanges,
            icon: const Icon(Icons.save),
            tooltip: 'حفظ التغييرات',
          ),
        ],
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

              // Education Level (Read-only for existing subjects)
              const Text(
                'المرحلة التعليمية',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.school, color: Colors.grey[600]),
                    const SizedBox(width: 12),
                    Text(
                      Helpers.getEducationLevelArabic(_selectedLevel),
                      style:
                          AppTheme.bodyStyle.copyWith(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'لا يمكن تغيير المرحلة التعليمية للمادة الموجودة',
                style: AppTheme.captionStyle.copyWith(color: Colors.grey[600]),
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
              const SizedBox(height: 24),

              // Active Status
              Card(
                child: SwitchListTile(
                  title: const Text('حالة المادة'),
                  subtitle: Text(_isActive ? 'مفعلة' : 'غير مفعلة'),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                  secondary: Icon(
                    _isActive ? Icons.visibility : Icons.visibility_off,
                    color: _isActive ? Colors.green : Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Subject Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'معلومات المادة',
                        style: AppTheme.subHeadingStyle,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow('تاريخ الإنشاء',
                          Helpers.formatDate(widget.subject.createdAt)),
                      _buildInfoRow('آخر تحديث',
                          Helpers.formatDate(widget.subject.updatedAt)),
                      _buildInfoRow('معرف المادة', widget.subject.id),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'حفظ التغييرات',
                              style: TextStyle(color: Colors.white),
                            ),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style:
                  AppTheme.captionStyle.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.captionStyle,
            ),
          ),
        ],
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

  Future<void> _saveChanges() async {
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

      // Check if name changed and already exists
      if (_nameController.text.trim() != widget.subject.name) {
        if (provider.subjectExists(
            _nameController.text.trim(), _selectedLevel)) {
          Helpers.showErrorSnackBar(
              context, 'هذا الاسم مستخدم بالفعل في هذه المرحلة');
          return;
        }
      }

      final updatedSubject = widget.subject.copyWith(
        name: _nameController.text.trim(),
        grades: _selectedGrades,
        isActive: _isActive,
        updatedAt: DateTime.now(),
      );

      await provider.updateSubject(updatedSubject);

      if (mounted) {
        Helpers.showSnackBar(context, 'تم حفظ التغييرات بنجاح');
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في حفظ التغييرات: $e');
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
