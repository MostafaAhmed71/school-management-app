import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/student_observation_report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../models/user_model.dart';
import '../../services/student_observation_report_service.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../utils/app_logger.dart';
import '../../widgets/enhanced_text_field.dart';

class CreateStudentObservationReportScreen extends StatefulWidget {
  const CreateStudentObservationReportScreen({super.key});

  @override
  State<CreateStudentObservationReportScreen> createState() =>
      _CreateStudentObservationReportScreenState();
}

class _CreateStudentObservationReportScreenState
    extends State<CreateStudentObservationReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();

  // متغيرات مشتركة
  bool _isSubjectBasedMethod =
      true; // true = اختيار حسب المواد، false = اختيار حسب المعلمين
  bool _isLoading = false;

  // متغيرات الطريقة الحالية (اختيار حسب المواد)
  List<String> _selectedSubjects = [];
  List<String> _availableSubjects = [];
  EducationLevel? _selectedEducationLevel;
  int? _selectedGrade;
  String? _selectedSection; // الفصل المختار
  List<int> _availableGrades = [];
  List<String> _availableSections = []; // الفصول المتاحة

  // متغيرات الطريقة الجديدة (اختيار حسب المعلمين)
  List<EducationLevel> _selectedEducationLevels = [];
  List<int> _selectedGrades = [];
  String? _selectedSectionForNewMethod; // الفصل المختار في الطريقة الجديدة
  List<TeacherInfo> _availableTeachers = [];
  List<String> _selectedTeacherIds = [];
  bool _isLoadingTeachers = false;

  // متغيرات لتخزين المواد المختارة لكل معلم
  // المفتاح: teacherId، القيمة: قائمة المواد المختارة
  Map<String, List<String>> _selectedSubjectsByTeacher = {};

  // متغيرات صف وفصل الطالب (منفصلة عن اختيار المعلمين)
  EducationLevel? _studentEducationLevel; // المرحلة التعليمية للطالب
  int? _studentGrade; // صف الطالب
  String? _studentSection; // فصل الطالب

  @override
  void initState() {
    super.initState();
    // تأخير تحميل المواد حتى بعد اكتمال البناء
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSubjects();
    });
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    setState(() => _isLoading = true);

    try {
      final subjectProvider =
          Provider.of<SubjectsManagementProvider>(context, listen: false);
      await subjectProvider.loadSubjects();

      _updateAvailableSubjects();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'فشل في تحميل المواد الدراسية');
      }
    }
  }

  void _updateAvailableSubjects() {
    if (_selectedEducationLevel == null) {
      setState(() {
        _availableSubjects = [];
        _selectedSubjects.clear();
        _isLoading = false;
      });
      return;
    }

    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);

    List<String> subjects = [];

    if (_selectedGrade != null) {
      // تصفية المواد حسب المرحلة والصف
      // ملاحظة: نستخدم LinkedHashSet لتجنب التكرار مع الحفاظ على الترتيب
      final subjectSet = <String>{};

      for (final subject in subjectProvider.subjects) {
        if (subject.educationLevel == _selectedEducationLevel &&
            subject.grades.contains(_selectedGrade) &&
            subject.isActive) {
          subjectSet.add(subject.name);
        }
      }

      subjects = subjectSet.toList();
      AppLogger.debug(
          '🔍 المواد المتاحة للصف $_selectedGrade: ${subjects.join(", ")}');
    } else {
      // تصفية المواد حسب المرحلة فقط
      final subjectSet = <String>{};

      for (final subject in subjectProvider.subjects) {
        if (subject.educationLevel == _selectedEducationLevel &&
            subject.isActive) {
          subjectSet.add(subject.name);
        }
      }

      subjects = subjectSet.toList();
      AppLogger.debug('🔍 المواد المتاحة للمرحلة: ${subjects.join(", ")}');
    }

    subjects.sort();

    setState(() {
      _availableSubjects = subjects;
      // إزالة المواد المحددة التي لم تعد متاحة
      _selectedSubjects
          .removeWhere((subject) => !_availableSubjects.contains(subject));
      _isLoading = false;
    });
  }

  /// تحديث الفصول المتاحة عند تغيير الصف
  void _updateAvailableSections() {
    if (_selectedGrade == null) {
      setState(() {
        _availableSections = [];
        _selectedSection = null;
      });
      return;
    }

    // الفصول الافتراضية (أ، ب، ج، د)
    final defaultSections = ['أ', 'ب', 'ج', 'د'];

    setState(() {
      _availableSections = defaultSections;
      _selectedSection = null; // إعادة تعيين الفصل المختار
    });
  }

  void _onEducationLevelChanged(EducationLevel? level) {
    setState(() {
      _selectedEducationLevel = level;
      _selectedGrade = null; // إعادة تعيين الصف
      _selectedSubjects.clear(); // إزالة المواد المحددة

      // تحديث الصفوف المتاحة
      if (level != null) {
        switch (level) {
          case EducationLevel.middle:
          case EducationLevel.high:
            _availableGrades = [1, 2, 3];
            break;
        }
      } else {
        _availableGrades = [];
      }
    });

    _updateAvailableSubjects();
  }

  void _onGradeChanged(int? grade) {
    setState(() {
      _selectedGrade = grade;
      _selectedSubjects.clear(); // إزالة المواد المحددة
    });

    _updateAvailableSubjects();
    _updateAvailableSections(); // تحديث الفصول المتاحة
  }

  String _getGradeName(int grade, EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return '${_getGradeNameInArabic(grade)} متوسط';
      case EducationLevel.high:
        return '${_getGradeNameInArabic(grade)} ثانوي';
    }
  }

  String _getGradeNameInArabic(int grade) {
    switch (grade) {
      case 1:
        return 'الأول';
      case 2:
        return 'الثاني';
      case 3:
        return 'الثالث';
      case 4:
        return 'الرابع';
      case 5:
        return 'الخامس';
      case 6:
        return 'السادس';
      default:
        return 'الصف $grade';
    }
  }

  /// تحميل المعلمين المتاحين للطريقة الجديدة
  Future<void> _loadAvailableTeachers() async {
    if (_selectedEducationLevels.isEmpty || _selectedGrades.isEmpty) {
      setState(() {
        _availableTeachers = [];
        _selectedTeacherIds = [];
      });
      return;
    }

    setState(() {
      _isLoadingTeachers = true;
    });

    try {
      final teachers =
          await StudentObservationReportService.instance.getAvailableTeachers(
        educationLevels: _selectedEducationLevels,
        grades: _selectedGrades,
      );

      setState(() {
        _availableTeachers = teachers;
        _selectedTeacherIds = []; // إعادة تعيين الاختيارات
        _isLoadingTeachers = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingTeachers = false;
      });
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل المعلمين: $e');
      }
    }
  }

  /// التبديل بين الطريقتين
  void _toggleMethod() {
    setState(() {
      _isSubjectBasedMethod = !_isSubjectBasedMethod;

      // إعادة تعيين البيانات عند التبديل
      if (_isSubjectBasedMethod) {
        // إعادة تعيين بيانات الطريقة الجديدة
        _selectedEducationLevels = [];
        _selectedGrades = [];
        _availableTeachers = [];
        _selectedTeacherIds = [];
        _selectedSubjectsByTeacher = {};
      } else {
        // إعادة تعيين بيانات الطريقة الحالية
        _selectedEducationLevel = null;
        _selectedGrade = null;
        _selectedSubjects = [];
        _availableSubjects = [];
        _availableGrades = [];
      }
    });
  }

  Future<void> _createReport() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final reportProvider =
        Provider.of<StudentObservationReportProvider>(context, listen: false);

    bool success = false;

    if (_isSubjectBasedMethod) {
      // الطريقة الحالية: اختيار حسب المواد
      if (_selectedEducationLevel == null) {
        Helpers.showErrorSnackBar(context, 'يرجى اختيار المرحلة التعليمية');
        return;
      }

      if (_selectedGrade == null) {
        Helpers.showErrorSnackBar(context, 'يرجى اختيار الصف');
        return;
      }

      if (_selectedSection == null) {
        Helpers.showErrorSnackBar(context, 'يرجى اختيار الفصل');
        return;
      }

      if (_selectedSubjects.isEmpty) {
        Helpers.showErrorSnackBar(context, 'يرجى اختيار مادة واحدة على الأقل');
        return;
      }

      // بدء التحميل
      setState(() {
        _isLoading = true;
      });

      success = await reportProvider.createReport(
        studentName: _studentNameController.text.trim(),
        requestedBy: authProvider.currentUser!.id,
        requestedByName: authProvider.currentUser!.name,
        subjects: _selectedSubjects,
        educationLevel: _studentEducationLevel!, // استخدام مرحلة الطالب
        grade: _studentGrade!, // استخدام صف الطالب
        section: _studentSection!, // استخدام فصل الطالب
      );
    } else {
      // الطريقة الجديدة: اختيار حسب المعلمين
      if (_selectedEducationLevels.isEmpty) {
        Helpers.showErrorSnackBar(
            context, 'يرجى اختيار مرحلة تعليمية واحدة على الأقل');
        return;
      }

      if (_selectedGrades.isEmpty) {
        Helpers.showErrorSnackBar(context, 'يرجى اختيار صف واحد على الأقل');
        return;
      }

      if (_selectedTeacherIds.isEmpty) {
        Helpers.showErrorSnackBar(context, 'يرجى اختيار معلم واحد على الأقل');
        return;
      }

      // التحقق من أن كل معلم لديه مادة واحدة على الأقل مختارة
      bool hasSelectedSubjects = true;
      for (final teacherId in _selectedTeacherIds) {
        final selectedSubjects = _selectedSubjectsByTeacher[teacherId] ?? [];
        if (selectedSubjects.isEmpty) {
          hasSelectedSubjects = false;
          break;
        }
      }

      if (!hasSelectedSubjects) {
        Helpers.showErrorSnackBar(
            context, 'يرجى اختيار مادة واحدة على الأقل لكل معلم');
        return;
      }

      // بدء التحميل
      setState(() {
        _isLoading = true;
      });

      // الحصول على المرحلة التعليمية
      // تحديد المرحلة بناءً على المعلمين المختارين
      EducationLevel? selectedEducationLevel;

      if (_selectedEducationLevels.length == 1) {
        // إذا كان هناك مرحلة واحدة فقط، نستخدمها
        selectedEducationLevel = _selectedEducationLevels.first;
      } else if (_selectedEducationLevels.isNotEmpty &&
          _availableTeachers.isNotEmpty &&
          _selectedTeacherIds.isNotEmpty) {
        // إذا كان هناك أكثر من مرحلة، نحدد المرحلة من أول معلم مختار
        final firstSelectedTeacherId = _selectedTeacherIds.first;

        final firstTeacher = _availableTeachers.firstWhere(
          (t) => t.id == firstSelectedTeacherId,
          orElse: () => _availableTeachers.first,
        );

        // تحويل educationLevels من String إلى EducationLevel
        if (firstTeacher.educationLevels.isNotEmpty) {
          final levelString = firstTeacher.educationLevels.first;
          if (levelString == 'middle') {
            selectedEducationLevel = EducationLevel.middle;
          } else if (levelString == 'high') {
            selectedEducationLevel = EducationLevel.high;
          }
        }

        // إذا لم نتمكن من تحديد المرحلة من المعلم، نستخدم أول مرحلة مختارة
        selectedEducationLevel ??= _selectedEducationLevels.first;
      } else if (_selectedEducationLevels.isNotEmpty) {
        selectedEducationLevel = _selectedEducationLevels.first;
      }

      success = await reportProvider.createReportByTeachers(
        studentName: _studentNameController.text.trim(),
        requestedBy: authProvider.currentUser!.id,
        requestedByName: authProvider.currentUser!.name,
        selectedTeacherIds: _selectedTeacherIds,
        selectedSubjectsByTeacher: _selectedSubjectsByTeacher,
        grade: _studentGrade, // استخدام صف الطالب
        section: _studentSection, // استخدام فصل الطالب
        educationLevel: _studentEducationLevel, // استخدام مرحلة الطالب
      );
    }

    if (mounted) {
      // إيقاف التحميل
      setState(() {
        _isLoading = false;
      });

      if (success) {
        Helpers.showSuccessSnackBar(context, 'تم إنشاء التقرير بنجاح');
        Navigator.of(context).pop();
      } else {
        final errorMessage =
            reportProvider.errorMessage ?? 'فشل في إنشاء التقرير';
        Helpers.showErrorSnackBar(context, errorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'إنشاء تقرير ملاحظات طالب',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // بطاقة معلومات التقرير
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.assignment,
                                  color: UnifiedDesignSystem.primaryColor,
                                  size: 28,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'معلومات التقرير',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Toggle للتبديل بين الطريقتين
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: UnifiedDesignSystem.primaryColor
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: UnifiedDesignSystem.primaryColor
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'طريقة إنشاء التقرير:',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: UnifiedDesignSystem.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            if (!_isSubjectBasedMethod) {
                                              _toggleMethod();
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 12, horizontal: 16),
                                            decoration: BoxDecoration(
                                              color: _isSubjectBasedMethod
                                                  ? UnifiedDesignSystem
                                                      .primaryColor
                                                  : Colors.grey[200],
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'اختيار حسب المواد',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: _isSubjectBasedMethod
                                                    ? Colors.white
                                                    : Colors.grey[600],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            if (_isSubjectBasedMethod) {
                                              _toggleMethod();
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 12, horizontal: 16),
                                            decoration: BoxDecoration(
                                              color: !_isSubjectBasedMethod
                                                  ? UnifiedDesignSystem
                                                      .primaryColor
                                                  : Colors.grey[200],
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'اختيار حسب المعلمين',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: !_isSubjectBasedMethod
                                                    ? Colors.white
                                                    : Colors.grey[600],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // حقل اسم الطالب
                            EnhancedTextField(
                              controller: _studentNameController,
                              labelText: 'اسم الطالب',
                              hintText: 'أدخل اسم الطالب كاملاً',
                              prefixIcon: const Icon(Icons.person),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'يرجى إدخال اسم الطالب';
                                }
                                if (value.trim().length < 3) {
                                  return 'اسم الطالب يجب أن يكون 3 أحرف على الأقل';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // معلومات صف وفصل الطالب
                            _buildStudentClassInfo(),

                            const SizedBox(height: 20),

                            // عرض الحقول بناءً على الطريقة المختارة
                            if (_isSubjectBasedMethod) ...[
                              // الطريقة الحالية: اختيار حسب المواد
                              _buildSubjectBasedFields(),
                            ] else ...[
                              // الطريقة الجديدة: اختيار حسب المعلمين
                              _buildTeacherBasedFields(),
                            ],

                            const SizedBox(height: 30),

                            // زر الإرسال
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading || _isLoadingTeachers
                                    ? null
                                    : _createReport,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      UnifiedDesignSystem.primaryColor,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isLoading || _isLoadingTeachers
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : const Text(
                                        'إنشاء التقرير',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// بناء حقول الطريقة الحالية (اختيار حسب المواد)
  Widget _buildSubjectBasedFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // حقل المرحلة التعليمية
        DropdownButtonFormField<EducationLevel>(
          initialValue: _selectedEducationLevel,
          decoration: InputDecoration(
            labelText: 'المرحلة التعليمية',
            prefixIcon: const Icon(Icons.school),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: EducationLevel.values.map((level) {
            String levelText;
            switch (level) {
              case EducationLevel.middle:
                levelText = 'متوسط';
                break;
              case EducationLevel.high:
                levelText = 'ثانوي';
                break;
            }
            return DropdownMenuItem(
              value: level,
              child: Text(levelText),
            );
          }).toList(),
          onChanged: _onEducationLevelChanged,
          validator: (value) {
            if (value == null) {
              return 'يرجى اختيار المرحلة التعليمية';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // حقل الصف
        DropdownButtonFormField<int>(
          initialValue: _selectedGrade,
          decoration: InputDecoration(
            labelText: 'الصف',
            prefixIcon: const Icon(Icons.class_),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: _availableGrades.map((grade) {
            return DropdownMenuItem(
              value: grade,
              child: Text(_selectedEducationLevel != null
                  ? _getGradeName(grade, _selectedEducationLevel!)
                  : 'الصف $grade'),
            );
          }).toList(),
          onChanged: _selectedEducationLevel != null ? _onGradeChanged : null,
          validator: (value) {
            if (value == null) {
              return 'يرجى اختيار الصف';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // حقل الفصل
        DropdownButtonFormField<String>(
          initialValue: _selectedSection,
          decoration: InputDecoration(
            labelText: 'الفصل',
            prefixIcon: const Icon(Icons.door_sliding),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: _availableSections.map((section) {
            return DropdownMenuItem(
              value: section,
              child: Text('فصل $section'),
            );
          }).toList(),
          onChanged: _selectedGrade != null
              ? (value) {
                  setState(() {
                    _selectedSection = value;
                  });
                }
              : null,
          validator: (value) {
            if (value == null) {
              return 'يرجى اختيار الفصل';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // بطاقة اختيار المواد
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.subject,
                      color: UnifiedDesignSystem.primaryColor,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'المواد الدراسية',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'اختر المواد التي تريد ملاحظات المعلمين عنها',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),

                // قائمة المواد
                if (_availableSubjects.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'لا توجد مواد دراسية متاحة',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                else
                  ...(_availableSubjects.map(
                    (subject) => CheckboxListTile(
                      title: Text(
                        subject,
                        style: const TextStyle(fontSize: 16),
                      ),
                      value: _selectedSubjects.contains(subject),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedSubjects.add(subject);
                          } else {
                            _selectedSubjects.remove(subject);
                          }
                        });
                      },
                      activeColor: UnifiedDesignSystem.primaryColor,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  )),

                if (_selectedSubjects.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: UnifiedDesignSystem.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            UnifiedDesignSystem.primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المواد المختارة (${_selectedSubjects.length}):',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: UnifiedDesignSystem.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _selectedSubjects
                              .map(
                                (subject) => Chip(
                                  label: Text(
                                    subject,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor:
                                      UnifiedDesignSystem.primaryColor,
                                  labelStyle:
                                      const TextStyle(color: Colors.white),
                                  deleteIcon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  onDeleted: () {
                                    setState(() {
                                      _selectedSubjects.remove(subject);
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 30),

        // زر الإرسال
        Consumer<StudentObservationReportProvider>(
          builder: (context, provider, child) {
            return ElevatedButton(
              onPressed: provider.isCreating ? null : _createReport,
              style: ElevatedButton.styleFrom(
                backgroundColor: UnifiedDesignSystem.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: provider.isCreating
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'جاري الإرسال...',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    )
                  : const Text(
                      'إرسال الطلب إلى المعلمين',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            );
          },
        ),

        const SizedBox(height: 20),

        // ملاحظة
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.blue[700],
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'سيتم إرسال إشعار لجميع المعلمين الذين يدرسون المواد المختارة لإضافة ملاحظاتهم عن الطالب.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// بناء حقول الطريقة الجديدة (اختيار حسب المعلمين)
  Widget _buildTeacherBasedFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // اختيار المراحل التعليمية (متعدد)
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.school,
                      color: UnifiedDesignSystem.primaryColor,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'المراحل التعليمية',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'اختر المراحل التعليمية (يمكن اختيار أكثر من مرحلة)',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: EducationLevel.values.map((level) {
                    final isSelected = _selectedEducationLevels.contains(level);
                    return FilterChip(
                      label: Text(_getEducationLevelName(level)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedEducationLevels.add(level);
                          } else {
                            _selectedEducationLevels.remove(level);
                          }
                          // إعادة تعيين الصفوف والمعلمين عند تغيير المراحل
                          _selectedGrades.clear();
                          _availableTeachers.clear();
                          _selectedTeacherIds.clear();
                        });
                      },
                      backgroundColor: Colors.grey[200],
                      selectedColor: UnifiedDesignSystem.primaryColor
                          .withValues(alpha: 0.2),
                      checkmarkColor: UnifiedDesignSystem.primaryColor,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // اختيار الصفوف (متعدد)
        if (_selectedEducationLevels.isNotEmpty) ...[
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.class_,
                        color: UnifiedDesignSystem.primaryColor,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'الصفوف',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'اختر الصفوف (يمكن اختيار أكثر من صف)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        _getAvailableGradesForSelectedLevels().map((grade) {
                      final isSelected = _selectedGrades.contains(grade);
                      return FilterChip(
                        label: Text(_getGradeNameForNewMethod(grade)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedGrades.add(grade);
                            } else {
                              _selectedGrades.remove(grade);
                            }
                            // إعادة تعيين المعلمين عند تغيير الصفوف
                            _availableTeachers.clear();
                            _selectedTeacherIds.clear();
                          });
                        },
                        backgroundColor: Colors.grey[200],
                        selectedColor: UnifiedDesignSystem.primaryColor
                            .withValues(alpha: 0.2),
                        checkmarkColor: UnifiedDesignSystem.primaryColor,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // اختيار الفصل (اختياري)
        if (_selectedGrades.isNotEmpty) ...[
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.meeting_room,
                        color: UnifiedDesignSystem.primaryColor,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'الفصل (اختياري)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'اختر الفصل إذا كنت تريد تحديد فصل معين',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSectionForNewMethod,
                    decoration: const InputDecoration(
                      labelText: 'الفصل',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.meeting_room),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('غير محدد'),
                      ),
                      ...['أ', 'ب', 'ج', 'د', 'هـ'].map((section) {
                        return DropdownMenuItem<String>(
                          value: section,
                          child: Text(section),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedSectionForNewMethod = value;
                        // إعادة تعيين المعلمين عند تغيير الفصل
                        _availableTeachers.clear();
                        _selectedTeacherIds.clear();
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // زر البحث عن المعلمين
        if (_selectedEducationLevels.isNotEmpty &&
            _selectedGrades.isNotEmpty) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoadingTeachers ? null : _loadAvailableTeachers,
              icon: _isLoadingTeachers
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Text(
                  _isLoadingTeachers ? 'جاري البحث...' : 'البحث عن المعلمين'),
              style: ElevatedButton.styleFrom(
                backgroundColor: UnifiedDesignSystem.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // عرض المعلمين المتاحين
        if (_availableTeachers.isNotEmpty) ...[
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.people,
                        color: UnifiedDesignSystem.primaryColor,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'المعلمون المتاحون',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'تم العثور على ${_availableTeachers.length} معلم/معلمة',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...(_availableTeachers.map((teacher) {
                    final isSelected = _selectedTeacherIds.contains(teacher.id);
                    final selectedSubjects =
                        _selectedSubjectsByTeacher[teacher.id] ?? [];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          CheckboxListTile(
                            value: isSelected,
                            onChanged: (selected) {
                              setState(() {
                                if (selected == true) {
                                  _selectedTeacherIds.add(teacher.id);
                                  // تهيئة المواد المختارة بجميع مواد المعلم
                                  if (!_selectedSubjectsByTeacher
                                      .containsKey(teacher.id)) {
                                    _selectedSubjectsByTeacher[teacher.id] =
                                        List.from(teacher.subjects);
                                  }
                                } else {
                                  _selectedTeacherIds.remove(teacher.id);
                                  _selectedSubjectsByTeacher.remove(teacher.id);
                                }
                              });
                            },
                            title: Text(
                              teacher.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('المواد: ${teacher.subjects.join(', ')}'),
                                Text(
                                    'المراحل والصفوف: ${teacher.levelsAndGradesDescription}'),
                              ],
                            ),
                            activeColor: UnifiedDesignSystem.primaryColor,
                          ),
                          // عرض اختيار المواد إذا كان المعلم مختاراً
                          if (isSelected && teacher.subjects.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'اختر المواد:',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: teacher.subjects.map((subject) {
                                      final isSubjectSelected =
                                          selectedSubjects.contains(subject);
                                      return FilterChip(
                                        label: Text(subject),
                                        selected: isSubjectSelected,
                                        onSelected: (selected) {
                                          setState(() {
                                            if (selected) {
                                              selectedSubjects.add(subject);
                                            } else {
                                              selectedSubjects.remove(subject);
                                            }
                                            _selectedSubjectsByTeacher[
                                                teacher.id] = selectedSubjects;
                                          });
                                        },
                                        backgroundColor: Colors.grey[200],
                                        selectedColor:
                                            UnifiedDesignSystem.primaryColor,
                                        labelStyle: TextStyle(
                                          color: isSubjectSelected
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList()),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// الحصول على الصفوف المتاحة للمراحل المختارة
  List<int> _getAvailableGradesForSelectedLevels() {
    final List<int> grades = [];
    for (final EducationLevel level in _selectedEducationLevels) {
      switch (level) {
        case EducationLevel.middle:
          grades.addAll([1, 2, 3]);
          break;
        case EducationLevel.high:
          grades.addAll([1, 2, 3]);
          break;
      }
    }
    return grades.toSet().toList()..sort();
  }

  /// الحصول على اسم الصف للطريقة الجديدة
  String _getGradeNameForNewMethod(int grade) {
    // تحديد المرحلة بناءً على الصف والمراحل المختارة
    if (_selectedEducationLevels.contains(EducationLevel.middle) &&
        grade <= 3) {
      return '${_getGradeNameInArabic(grade)} متوسط';
    } else if (_selectedEducationLevels.contains(EducationLevel.high) &&
        grade <= 3) {
      return '${_getGradeNameInArabic(grade)} ثانوي';
    }
    return 'الصف $grade';
  }

  /// الحصول على اسم المرحلة التعليمية
  String _getEducationLevelName(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return 'متوسط';
      case EducationLevel.high:
        return 'ثانوي';
    }
  }

  /// بناء حقول معلومات صف وفصل الطالب
  Widget _buildStudentClassInfo() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.class_,
                  color: Colors.green[700],
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'معلومات صف الطالب',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'حدد المرحلة والصف والفصل الخاص بالطالب',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),

            // المرحلة التعليمية للطالب
            DropdownButtonFormField<EducationLevel>(
              initialValue: _studentEducationLevel,
              decoration: const InputDecoration(
                labelText: 'المرحلة التعليمية للطالب',
                prefixIcon: Icon(Icons.school),
                border: OutlineInputBorder(),
              ),
              items: EducationLevel.values.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(_getEducationLevelName(level)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _studentEducationLevel = value;
                  _studentGrade = null; // إعادة تعيين الصف
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'يرجى اختيار المرحلة التعليمية للطالب';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // صف الطالب
            DropdownButtonFormField<int>(
              initialValue: _studentGrade,
              decoration: const InputDecoration(
                labelText: 'صف الطالب',
                prefixIcon: Icon(Icons.grade),
                border: OutlineInputBorder(),
              ),
              items: _studentEducationLevel != null
                  ? [1, 2, 3].map((grade) {
                      return DropdownMenuItem(
                        value: grade,
                        child: Text(_studentEducationLevel != null
                            ? _getGradeName(grade, _studentEducationLevel!)
                            : 'الصف $grade'),
                      );
                    }).toList()
                  : [],
              onChanged: _studentEducationLevel != null
                  ? (value) {
                      setState(() {
                        _studentGrade = value;
                      });
                    }
                  : null,
              validator: (value) {
                if (value == null) {
                  return 'يرجى اختيار صف الطالب';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // فصل الطالب
            DropdownButtonFormField<String>(
              initialValue: _studentSection,
              decoration: const InputDecoration(
                labelText: 'فصل الطالب',
                prefixIcon: Icon(Icons.meeting_room),
                border: OutlineInputBorder(),
              ),
              items: ['أ', 'ب', 'ج', 'د', 'هـ'].map((section) {
                return DropdownMenuItem(
                  value: section,
                  child: Text(section),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _studentSection = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى اختيار فصل الطالب';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
