import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/parent_observation_request_model.dart';
import '../../models/user_model.dart';
import '../../providers/parent_observation_request_provider.dart';
import '../../providers/subject_provider.dart';
import '../../models/subject_model.dart';
import '../../utils/unified_design_system.dart';

class ParentObservationRequestScreen extends StatefulWidget {
  const ParentObservationRequestScreen({super.key});

  @override
  State<ParentObservationRequestScreen> createState() =>
      _ParentObservationRequestScreenState();
}

class _ParentObservationRequestScreenState
    extends State<ParentObservationRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentNameController = TextEditingController();
  final _parentPhoneController = TextEditingController();

  final List<_StudentFormData> _students = [];

  bool _isSubmitting = false;

  /// إعادة تحميل المواد
  Future<void> _reloadSubjects() async {
    try {
      final provider = Provider.of<SubjectProvider>(context, listen: false);
      await provider.loadSubjects();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إعادة تحميل المواد: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _addStudent();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadSubjectsOnce();
    });
  }

  /// تحميل المواد مرة واحدة عند بدء الشاشة
  Future<void> _loadSubjectsOnce() async {
    try {
      print('🔄 ParentObservationRequestScreen: بدء تحميل المواد في initState');
      final provider = Provider.of<SubjectProvider>(context, listen: false);
      print('✅ SubjectProvider تم الحصول عليه');
      print('📊 المواد الحالية قبل التحميل: ${provider.subjects.length}');

      // استخدام loadSubjects فقط لأنه يعمل بدون مصادقة
      print('🔄 استدعاء loadSubjects...');
      await provider.loadSubjects();
      print('✅ loadSubjects اكتمل');
      print('📊 المواد بعد loadSubjects: ${provider.subjects.length}');

      // إعادة بناء الشاشة للتأكد من تحديث Consumer
      if (mounted) {
        setState(() {});
      }
    } catch (e, stackTrace) {
      print('❌ خطأ في initState: $e');
      print('📚 Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل المواد: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _parentNameController.dispose();
    _parentPhoneController.dispose();
    for (final student in _students) {
      student.nameController.dispose();
    }
    super.dispose();
  }

  void _addStudent() {
    setState(() {
      _students.add(_StudentFormData());
    });
  }

  void _removeStudent(int index) {
    if (_students.length > 1) {
      setState(() {
        _students[index].nameController.dispose();
        _students.removeAt(index);
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    bool hasValidStudent = false;
    for (final student in _students) {
      if (student.nameController.text.trim().isNotEmpty &&
          student.selectedSubjects.isNotEmpty &&
          student.selectedEducationLevel != null &&
          student.selectedGrade != null) {
        hasValidStudent = true;
        break;
      }
    }

    if (!hasValidStudent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب إضافة طالب واحد على الأقل مع اختيار المواد'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final List<StudentRequestInfo> studentsInfo = [];

      for (int i = 0; i < _students.length; i++) {
        final student = _students[i];
        if (student.nameController.text.trim().isNotEmpty) {
          // Validate student fields
          if (student.selectedEducationLevel == null ||
              student.selectedGrade == null ||
              student.selectedSubjects.isEmpty) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'الرجاء إكمال بيانات الطالب رقم ${i + 1} (المرحلة/الصف/المواد)'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            setState(() {
              _isSubmitting = false;
            });
            return;
          }

          studentsInfo.add(
            StudentRequestInfo(
              studentName: student.nameController.text.trim(),
              educationLevel: student.selectedEducationLevel!,
              grade: student.selectedGrade!,
              section: '',
              requestedSubjects: student.selectedSubjects,
            ),
          );
        }
      }

      final provider = Provider.of<ParentObservationRequestProvider>(
        context,
        listen: false,
      );

      final success = await provider.submitRequest(
        parentName: _parentNameController.text.trim(),
        parentPhone: _parentPhoneController.text.trim(),
        students: studentsInfo,
      );

      if (success && mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('تم الإرسال بنجاح'),
            content: const Text(
              'تم إرسال طلبكم بنجاح. سيتم التواصل معكم عبر الواتساب بعد إكمال التقرير.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _clearForm();
                },
                child: const Text('حسناً'),
              ),
            ],
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'حدث خطأ في إرسال الطلب'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _clearForm() {
    _parentNameController.clear();
    _parentPhoneController.clear();
    setState(() {
      _students.clear();
      _addStudent();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'طلب تقرير ملاحظات الطالب',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIntroCard(),
              const SizedBox(height: 20),
              _buildParentInfoCard(),
              const SizedBox(height: 20),
              _buildStudentsSection(),
              const SizedBox(height: 30),
              _buildSubmitButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntroCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: UnifiedDesignSystem.primaryColor,
            ),
            SizedBox(height: 12),
            Text(
              'مرحباً بكم',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'يمكنكم طلب تقرير ملاحظات الطالب من خلال تعبئة النموذج أدناه. سيتم إرسال التقرير لكم عبر الواتساب بعد إكماله من قبل المعلمين.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParentInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'بيانات ولي الأمر',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _parentNameController,
              decoration: const InputDecoration(
                labelText: 'اسم ولي الأمر *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال الاسم';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _parentPhoneController,
              decoration: const InputDecoration(
                labelText: 'رقم الواتساب *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
                hintText: '05xxxxxxxx',
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال رقم الواتساب';
                }
                if (!RegExp(r'^05[0-9]{8}$').hasMatch(value.trim())) {
                  return 'الرجاء إدخال رقم صحيح (يبدأ بـ 05 ويتكون من 10 أرقام)';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'بيانات الطلاب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addStudent,
              icon: const Icon(Icons.add),
              label: const Text('إضافة طالب'),
              style: ElevatedButton.styleFrom(
                backgroundColor: UnifiedDesignSystem.accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(_students.length, (index) {
          return _buildStudentCard(index);
        }),
      ],
    );
  }

  Widget _buildStudentCard(int index) {
    final student = _students[index];

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الطالب ${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_students.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeStudent(index),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: student.nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الطالب *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.school),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال اسم الطالب';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildEducationLevelDropdown(student),
            const SizedBox(height: 12),
            _buildGradeDropdown(student),
            const SizedBox(height: 8),
            const Text(
              'ملاحظة: سيقوم فريق المدرسة بتحديد الفصل المناسب عند معالجة الطلب.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            _buildSubjectsCheckboxes(student),
          ],
        ),
      ),
    );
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

  Widget _buildEducationLevelDropdown(_StudentFormData student) {
    return DropdownButtonFormField<EducationLevel>(
      initialValue: student.selectedEducationLevel,
      decoration: const InputDecoration(
        labelText: 'المرحلة التعليمية *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.school_outlined),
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
        if (value != null) {
          setState(() {
            student.selectedEducationLevel = value;
            student.selectedGrade = null;
            student.selectedSubjects.clear();
          });
          // إعادة تحميل المواد عند تغيير المرحلة
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await _reloadSubjects();
          });
        }
      },
    );
  }

  Widget _buildGradeDropdown(_StudentFormData student) {
    final subjectProvider = Provider.of<SubjectProvider>(context);
    final grades = student.selectedEducationLevel != null
        ? subjectProvider.getAvailableGrades(student.selectedEducationLevel!)
        : <int>[];

    // التأكد من أن القيمة المحددة موجودة في القائمة
    final selectedGrade =
        student.selectedGrade != null && grades.contains(student.selectedGrade)
            ? student.selectedGrade
            : null;

    return DropdownButtonFormField<int>(
      initialValue: selectedGrade,
      decoration: const InputDecoration(
        labelText: 'الصف *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.class_),
      ),
      items: grades.map((grade) {
        return DropdownMenuItem(
            value: grade,
            child: Text(_getGradeName(grade,
                student.selectedEducationLevel ?? EducationLevel.middle)));
      }).toList(),
      onChanged: student.selectedEducationLevel != null
          ? (value) {
              setState(() {
                student.selectedGrade = value;
                student.selectedSubjects.clear();
              });
              // إعادة تحميل المواد عند تغيير الصف
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await _reloadSubjects();
              });
            }
          : null,
    );
  }

  Widget _buildSubjectsCheckboxes(_StudentFormData student) {
    return Consumer<SubjectProvider>(
      builder: (context, subjectProvider, _) {
        // معلومات تشخيصية عند كل إعادة بناء
        debugPrint(
            '🔄 Consumer rebuild - المواد المحملة: ${subjectProvider.subjects.length}');
        debugPrint('   - isLoading: ${subjectProvider.isLoading}');
        debugPrint('   - errorMessage: ${subjectProvider.errorMessage}');

        // Build available subjects based on selected education level AND grade
        List<SubjectModel> availableSubjects = [];
        if (student.selectedEducationLevel != null) {
          // عرض جميع المواد المتاحة لولي الأمر حسب المرحلة والصف
          // بدون قيود على الأسماء - فقط المواد التي تم تفعيلها في إدارة المواد

          // معلومات تشخيصية
          final allSubjects = subjectProvider.subjects;
          debugPrint('📚 جميع المواد في Provider: ${allSubjects.length}');

          final subjectsByLevel = allSubjects
              .where((s) => s.educationLevel == student.selectedEducationLevel)
              .toList();
          debugPrint(
              '📚 المواد في المرحلة ${student.selectedEducationLevel}: ${subjectsByLevel.length}');

          final activeSubjects =
              subjectsByLevel.where((s) => s.isActive).toList();
          debugPrint('✅ المواد النشطة: ${activeSubjects.length}');

          final availableForParents =
              activeSubjects.where((s) => s.isAvailableForParents).toList();
          debugPrint(
              '👨‍👩‍👧 المواد المتاحة لولي الأمر: ${availableForParents.length}');

          // التصفية النهائية
          availableSubjects = availableForParents
              .where((s) =>
                  // تصفية حسب الصف إذا كان محدداً
                  (student.selectedGrade == null ||
                      s.isAvailableForGrade(student.selectedGrade!)))
              .toList();

          // ترتيب المواد حسب الاسم
          availableSubjects.sort((a, b) => a.name.compareTo(b.name));

          debugPrint(
              '✅ المواد المتاحة بعد التصفية: ${availableSubjects.length}');

          // طباعة معلومات تشخيصية مفصلة
          if (allSubjects.isEmpty) {
            debugPrint('⚠️ لا توجد مواد محملة في Provider!');
          } else {
            debugPrint('📋 تفاصيل المواد المحملة:');
            for (final s in allSubjects) {
              debugPrint(
                  '   - ${s.name} | المرحلة: ${s.educationLevel} | نشطة: ${s.isActive} | متاحة لولي الأمر: ${s.isAvailableForParents} | الصفوف: ${s.grades.join(", ")}');
            }
          }
        }

        if (subjectProvider.isLoading) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                SizedBox(
                    width: 24, height: 24, child: CircularProgressIndicator()),
                SizedBox(width: 12),
                Text('جاري تحميل المواد...'),
              ],
            ),
          );
        }

        if (availableSubjects.isEmpty) {
          // If education level not selected, ask to choose it first
          if (student.selectedEducationLevel == null) {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('اختر المرحلة لعرض المواد المتاحة'),
            );
          }

          // If grade not selected, ask to choose it
          if (student.selectedGrade == null) {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('اختر الصف لعرض المواد المتاحة'),
            );
          }

          // Education level and grade selected but no provider subjects and fallback also empty (unlikely)
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'لا توجد مواد متاحة حالياً',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () async {
                    await _reloadSubjects();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة تحميل المواد'),
                ),
                const SizedBox(height: 4),
                const Text(
                  'إذا استمرت المشكلة، تأكد من إضافة المواد عبر لوحة الإدارة.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المواد المطلوبة *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: availableSubjects.map((subject) {
                  final isSelected =
                      student.selectedSubjects.contains(subject.name);
                  return CheckboxListTile(
                    title: Text(subject.name),
                    value: isSelected,
                    onChanged: (value) {
                      // Enforce a maximum of 6 selected subjects per student
                      if (value == true &&
                          student.selectedSubjects.length >= 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('لا يمكن اختيار أكثر من 6 مواد'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setState(() {
                        if (value == true) {
                          student.selectedSubjects.add(subject.name);
                        } else {
                          student.selectedSubjects.remove(subject.name);
                        }
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitRequest,
      style: ElevatedButton.styleFrom(
        backgroundColor: UnifiedDesignSystem.primaryColor,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: _isSubmitting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : const Text(
              'إرسال الطلب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
    );
  }
}

class _StudentFormData {
  final TextEditingController nameController = TextEditingController();
  EducationLevel? selectedEducationLevel;
  int? selectedGrade;
  List<String> selectedSubjects = [];
}
