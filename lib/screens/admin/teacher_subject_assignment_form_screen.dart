import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/teacher_subject_assignment_model.dart';
import '../../models/user_model.dart';
import '../../providers/teacher_subject_assignment_provider.dart';
import '../../providers/user_management_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../providers/sections_provider.dart';
import '../../providers/subject_provider.dart';
import '../../utils/helpers.dart';
import '../../utils/unified_design_system.dart';

class TeacherSubjectAssignmentFormScreen extends StatefulWidget {
  final TeacherSubjectAssignmentModel? existingAssignment;

  const TeacherSubjectAssignmentFormScreen(
      {super.key, this.existingAssignment});

  @override
  State<TeacherSubjectAssignmentFormScreen> createState() =>
      _TeacherSubjectAssignmentFormScreenState();
}

class _TeacherSubjectAssignmentFormScreenState
    extends State<TeacherSubjectAssignmentFormScreen> {
  bool _isInitializing = true;
  String? _selectedTeacherId;
  EducationLevel? _selectedEducationLevel;
  final Map<int, List<String>> _gradesWithSections = {}; // كل صف مع فصوله
  final Set<String> _selectedSubjects = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    final userProvider =
        Provider.of<UserManagementProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);
    final sectionsProvider =
        Provider.of<SectionsProvider>(context, listen: false);
    final subjectProviderForGrades =
        Provider.of<SubjectProvider>(context, listen: false);

    try {
      if (userProvider.users.isEmpty) {
        await userProvider.loadUsers();
      }
      if (subjectProvider.subjects.isEmpty) {
        await subjectProvider.loadSubjects();
      }
      if (sectionsProvider.sections.isEmpty) {
        await sectionsProvider.loadSections();
      }
      subjectProviderForGrades.loadAllSubjects();

      setState(() {
        _isInitializing = false;
        _selectedTeacherId = widget.existingAssignment?.teacherId;
        _selectedEducationLevel = widget.existingAssignment?.educationLevel;
        if (widget.existingAssignment != null) {
          _gradesWithSections
              .addAll(widget.existingAssignment!.gradesWithSections);
        }
        _selectedSubjects
            .addAll(widget.existingAssignment?.subjects ?? const []);
      });
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل البيانات: $e');
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _saveAssignment() async {
    if (_selectedTeacherId == null || _selectedTeacherId!.isEmpty) {
      Helpers.showErrorSnackBar(context, 'الرجاء اختيار معلم');
      return;
    }
    if (_selectedEducationLevel == null) {
      Helpers.showErrorSnackBar(context, 'الرجاء اختيار المرحلة');
      return;
    }
    if (_gradesWithSections.isEmpty) {
      Helpers.showErrorSnackBar(context, 'الرجاء اختيار صف واحد على الأقل');
      return;
    }
    // التحقق من أن كل صف له فصول
    bool hasEmptySections = false;
    for (final entry in _gradesWithSections.entries) {
      if (entry.value.isEmpty) {
        hasEmptySections = true;
        break;
      }
    }
    if (hasEmptySections) {
      Helpers.showErrorSnackBar(
          context, 'الرجاء اختيار فصل واحد على الأقل لكل صف');
      return;
    }
    if (_selectedSubjects.isEmpty) {
      Helpers.showErrorSnackBar(context, 'الرجاء اختيار مادة واحدة على الأقل');
      return;
    }

    final assignmentProvider =
        Provider.of<TeacherSubjectAssignmentProvider>(context, listen: false);
    final userProvider =
        Provider.of<UserManagementProvider>(context, listen: false);

    final teacher =
        userProvider.users.firstWhere((user) => user.id == _selectedTeacherId);

    final success = await assignmentProvider.assignSubjectsToTeacher(
      teacherId: teacher.id,
      teacherName: teacher.name,
      subjects: _selectedSubjects.toList(),
      educationLevel: _selectedEducationLevel!,
      gradesWithSections: Map<int, List<String>>.from(_gradesWithSections),
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSnackBar(context, 'تم حفظ إسناد المواد بنجاح');
      Navigator.of(context).pop();
    } else {
      Helpers.showErrorSnackBar(context, 'فشل في حفظ إسناد المواد');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserManagementProvider>(context);
    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: true);
    final sectionsProvider = Provider.of<SectionsProvider>(context);
    final subjectProviderForGrades =
        Provider.of<SubjectProvider>(context, listen: true);

    final List<UserModel> teachers = userProvider.users
        .where((user) => user.role == UserRole.teacher)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingAssignment == null
            ? 'إسناد مواد جديدة'
            : 'تعديل إسناد المواد'),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isInitializing
          ? const Center(child: CircularProgressIndicator())
          : teachers.isEmpty
              ? _buildEmptyTeachersState()
              : _buildFormContent(teachers, subjectProvider, sectionsProvider,
                  subjectProviderForGrades),
    );
  }

  Widget _buildEmptyTeachersState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 64, color: Colors.red[200]),
            const SizedBox(height: 16),
            const Text(
              'لا يوجد معلمين في النظام حالياً.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'يرجى إضافة معلمين من شاشة إدارة المستخدمين ثم العودة لإسناد المواد.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('عودة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent(
    List<UserModel> teachers,
    SubjectsManagementProvider subjectProvider,
    SectionsProvider sectionsProvider,
    SubjectProvider subjectProviderForGrades,
  ) {
    final grades = _selectedEducationLevel != null
        ? subjectProviderForGrades.getAvailableGrades(_selectedEducationLevel!)
        : <int>[];
    final sectionNames = sectionsProvider.getSectionNames();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.existingAssignment == null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: UnifiedDesignSystem.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: UnifiedDesignSystem.primaryColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: UnifiedDesignSystem.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'يمكنك إضافة إسنادات متعددة لنفس المعلم بصفوف أو فصول مختلفة. كل إسناد يحتوي على مواد معينة لصفوف وفصول محددة.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          DropdownButtonFormField<String>(
            initialValue: _selectedTeacherId,
            decoration: const InputDecoration(
              labelText: 'اختر المعلم',
              border: OutlineInputBorder(),
            ),
            items: teachers.map((teacher) {
              return DropdownMenuItem(
                value: teacher.id,
                child: Text(teacher.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedTeacherId = value;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<EducationLevel>(
            initialValue: _selectedEducationLevel,
            decoration: const InputDecoration(
              labelText: 'المرحلة التعليمية *',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: EducationLevel.middle,
                child: Text('متوسط'),
              ),
              DropdownMenuItem(
                value: EducationLevel.high,
                child: Text('ثانوي'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedEducationLevel = value;
                _gradesWithSections.clear();
                _selectedSubjects.clear();
              });
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'الصفوف والفصول *',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...grades.map((grade) {
            final isGradeSelected = _gradesWithSections.containsKey(grade);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isGradeSelected
                      ? UnifiedDesignSystem.primaryColor
                      : Colors.grey.shade300,
                  width: isGradeSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
                color: isGradeSelected
                    ? UnifiedDesignSystem.primaryColor.withOpacity(0.05)
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'الصف $grade',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isGradeSelected
                            ? UnifiedDesignSystem.primaryColor
                            : null,
                      ),
                    ),
                    value: isGradeSelected,
                    onChanged: _selectedEducationLevel != null
                        ? (value) {
                            setState(() {
                              if (value == true) {
                                _gradesWithSections[grade] = [];
                              } else {
                                _gradesWithSections.remove(grade);
                              }
                              _selectedSubjects.clear();
                            });
                          }
                        : null,
                  ),
                  if (isGradeSelected) ...[
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.only(right: 16),
                      child: Text(
                        'اختر الفصول:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Builder(
                      builder: (context) {
                        final selectedSectionsForGrade =
                            _gradesWithSections[grade] ?? <String>[];
                        return Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: sectionNames.map((sectionName) {
                            final isSectionSelected =
                                selectedSectionsForGrade.contains(sectionName);
                            return FilterChip(
                              label: Text(sectionName),
                              selected: isSectionSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _gradesWithSections[grade]!
                                        .add(sectionName);
                                  } else {
                                    _gradesWithSections[grade]!
                                        .remove(sectionName);
                                  }
                                });
                              },
                              selectedColor: UnifiedDesignSystem.primaryColor
                                  .withOpacity(0.3),
                              checkmarkColor: UnifiedDesignSystem.primaryColor,
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
          const Text(
            'المواد المتاحة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: subjectProvider.subjects.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text('لا توجد مواد متاحة. يرجى إضافة مواد أولاً.'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: subjectProvider.subjects.length,
                    itemBuilder: (context, index) {
                      final subject = subjectProvider.subjects[index];
                      final isSelected =
                          _selectedSubjects.contains(subject.name);
                      return CheckboxListTile(
                        title: Text(subject.name),
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _selectedSubjects.add(subject.name);
                            } else {
                              _selectedSubjects.remove(subject.name);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveAssignment,
              style: ElevatedButton.styleFrom(
                backgroundColor: UnifiedDesignSystem.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'حفظ الإسناد',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
