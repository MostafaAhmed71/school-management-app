import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/homework_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../providers/sections_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
// تم إزالة enhanced_text_field.dart واستبداله بحقول نص عادية محسنة

class CreateHomeworkScreen extends StatefulWidget {
  const CreateHomeworkScreen({super.key});

  @override
  State<CreateHomeworkScreen> createState() => _CreateHomeworkScreenState();
}

class _CreateHomeworkScreenState extends State<CreateHomeworkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lessonTopicController = TextEditingController();
  final _pageNumberController = TextEditingController();
  final _homeworkTextController = TextEditingController();

  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSubject;
  final List<String> _selectedSections = [];
  DateTime _selectedDate = DateTime.now();

  List<String> _availableSubjects = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadSections();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload subjects when returning to this screen
    _loadSubjects();
  }

  @override
  void dispose() {
    _lessonTopicController.dispose();
    _pageNumberController.dispose();
    _homeworkTextController.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);
    await subjectProvider.loadSubjects();
    setState(() {
      _updateAvailableSubjects();
    });
  }

  Future<void> _loadSections() async {
    final sectionsProvider =
        Provider.of<SectionsProvider>(context, listen: false);
    await sectionsProvider.loadSections();

    // تنظيف الفصول المكررة إذا وجدت
    await sectionsProvider.cleanDuplicateSections();
  }

  void _updateAvailableSubjects() {
    if (_selectedLevel == null) {
      _availableSubjects = [];
      return;
    }

    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);

    List<String> subjects;
    if (_selectedGrade != null) {
      // تصفية المواد حسب المرحلة والصف
      subjects = subjectProvider.subjects
          .where((s) =>
              s.educationLevel == _selectedLevel &&
              s.grades.contains(_selectedGrade) &&
              s.isActive)
          .map((s) => s.name)
          .toSet()
          .toList();
    } else {
      // تصفية المواد حسب المرحلة فقط
      subjects = subjectProvider.subjects
          .where((s) => s.educationLevel == _selectedLevel && s.isActive)
          .map((s) => s.name)
          .toSet()
          .toList();
    }

    subjects.sort();
    _availableSubjects = subjects;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'إنشاء واجب جديد',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      // إضافة resizeToAvoidBottomInset لحل مشكلة الكيبورد
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        // إخفاء الكيبورد عند النقر خارج الحقول
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Modern Form Fields
                _buildModernFormField(
                  label: 'المرحلة التعليمية',
                  icon: Icons.school_outlined,
                  child: DropdownButtonFormField<EducationLevel>(
                    initialValue: _selectedLevel,
                    decoration: InputDecoration(
                      hintText: 'اختر المرحلة',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontFamily: 'Cairo',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: UnifiedDesignSystem.backgroundColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    items: EducationLevel.values.map((level) {
                      return DropdownMenuItem(
                        value: level,
                        child: Text(
                          Helpers.getEducationLevelArabic(level),
                          style: const TextStyle(fontFamily: 'Cairo'),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedLevel = value;
                        _selectedGrade = null;
                        _selectedSubject = null;
                        _updateAvailableSubjects();
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'يرجى اختيار المرحلة التعليمية';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                _buildModernFormField(
                  label: 'الصف',
                  icon: Icons.class_outlined,
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedGrade,
                    decoration: InputDecoration(
                      hintText: 'اختر الصف',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontFamily: 'Cairo',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: UnifiedDesignSystem.backgroundColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    items: _selectedLevel != null
                        ? Helpers.getGradesForLevel(_selectedLevel!)
                            .map((grade) {
                            return DropdownMenuItem(
                              value: grade,
                              child: Text(
                                Helpers.getGradeArabic(grade, _selectedLevel!),
                                style: const TextStyle(fontFamily: 'Cairo'),
                              ),
                            );
                          }).toList()
                        : [],
                    onChanged: (value) {
                      setState(() {
                        _selectedGrade = value;
                        _selectedSubject = null;
                        _updateAvailableSubjects();
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'يرجى اختيار الصف';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                _buildModernFormField(
                  label: 'المادة',
                  icon: Icons.book_outlined,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSubject,
                    decoration: InputDecoration(
                      hintText: 'اختر المادة',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontFamily: 'Cairo',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: UnifiedDesignSystem.backgroundColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    items: _availableSubjects.map((subject) {
                      return DropdownMenuItem(
                        value: subject,
                        child: Text(
                          subject,
                          style: const TextStyle(fontFamily: 'Cairo'),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSubject = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى اختيار المادة';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Sections - Modern Design
                const Row(
                  children: [
                    Icon(
                      Icons.group_outlined,
                      color: UnifiedDesignSystem.primaryColor,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'الفصول',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Consumer<SectionsProvider>(
                  builder: (context, sectionsProvider, child) {
                    final sections = sectionsProvider.getSectionNames();

                    if (sectionsProvider.isLoading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (sections.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_outlined,
                              color: Colors.orange[700],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'لم يقم المدير بإنشاء فصول بعد. يرجى التواصل مع المدير لإضافة الفصول.',
                                style: TextStyle(
                                  color: Colors.orange[700],
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: sections.map((section) {
                        final isSelected = _selectedSections.contains(section);
                        return FilterChip(
                          label: Text(
                            section,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSections.add(section);
                              } else {
                                _selectedSections.remove(section);
                              }
                            });
                          },
                          selectedColor: UnifiedDesignSystem.primaryColor,
                          checkmarkColor: Colors.white,
                          backgroundColor: UnifiedDesignSystem.backgroundColor,
                          side: BorderSide(
                            color: isSelected
                                ? UnifiedDesignSystem.primaryColor
                                : UnifiedDesignSystem.dividerColor,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                if (_selectedSections.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 16,
                          color: Colors.red[400],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'يرجى اختيار فصل واحد على الأقل',
                          style: TextStyle(
                            color: Colors.red[400],
                            fontSize: 13,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),

                // Date - Modern Design
                _buildModernFormField(
                  label: 'التاريخ',
                  icon: Icons.calendar_today_outlined,
                  child: InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() {
                          _selectedDate = date;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: UnifiedDesignSystem.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: UnifiedDesignSystem.primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            Helpers.formatDate(_selectedDate),
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Lesson Topic - Modern Design
                _buildModernFormField(
                  label: 'موضوع الدرس',
                  icon: Icons.topic_outlined,
                  child: TextFormField(
                    controller: _lessonTopicController,
                    decoration: InputDecoration(
                      hintText: 'مثال: الجملة الاسمية والفعلية',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontFamily: 'Cairo',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      fontFamily: 'Cairo',
                    ),
                    maxLines: 2,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال موضوع الدرس';
                      }
                      if (value.trim().length < 3) {
                        return 'يجب أن يكون موضوع الدرس أكثر وضوحاً';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Page Number - Modern Design
                _buildModernFormField(
                  label: 'رقم الصفحة (اختياري)',
                  icon: Icons.bookmark_outline,
                  child: TextFormField(
                    controller: _pageNumberController,
                    decoration: InputDecoration(
                      hintText: 'أدخل رقم الصفحة (إذا كان متوفراً)',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontFamily: 'Cairo',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: UnifiedDesignSystem.backgroundColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    validator: Helpers.validatePageNumber,
                  ),
                ),
                const SizedBox(height: 20),

                // Homework Text - Modern Design
                const Row(
                  children: [
                    Icon(
                      Icons.edit_note_outlined,
                      color: UnifiedDesignSystem.primaryColor,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'نص الواجب',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: UnifiedDesignSystem.dividerColor,
                      width: 1,
                    ),
                    color: Colors.white,
                  ),
                  child: TextFormField(
                    controller: _homeworkTextController,
                    decoration: InputDecoration(
                      hintText: 'أدخل تفاصيل الواجب المطلوب من الطلاب...',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontFamily: 'Cairo',
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(20),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      fontFamily: 'Cairo',
                    ),
                    maxLines: 6,
                    minLines: 4,
                    textInputAction: TextInputAction.newline,
                    keyboardType: TextInputType.multiline,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال نص الواجب';
                      }
                      if (value.trim().length < 10) {
                        return 'يجب أن يكون نص الواجب أكثر تفصيلاً (10 أحرف على الأقل)';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button - Modern Design
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitHomework,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: UnifiedDesignSystem.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'إنشاء الواجب',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                  ),
                ),

                SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitHomework() async {
    if (!_formKey.currentState!.validate() || _selectedSections.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final homeworkProvider =
          Provider.of<HomeworkProvider>(context, listen: false);
      final user = authProvider.currentUser;

      if (user == null) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في المصادقة');
        }
        return;
      }

      final homework = HomeworkModel(
        id: '',
        teacherId: user.id,
        teacherName: user.name,
        educationLevel: _selectedLevel!,
        grade: _selectedGrade!,
        sections: _selectedSections,
        subject: _selectedSubject!,
        lessonTopic: _lessonTopicController.text.trim(),
        pageNumber: _pageNumberController.text.trim().isEmpty
            ? null
            : int.tryParse(_pageNumberController.text.trim()),
        homeworkText: _homeworkTextController.text.trim(),
        type: HomeworkType.grammar, // قيمة افتراضية
        date: _selectedDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final success = await homeworkProvider.createHomework(homework);

      if (mounted) {
        if (success) {
          Helpers.showSuccessSnackBar(context, 'تم إنشاء الواجب بنجاح');
          Navigator.of(context).pop();
        } else {
          final errorMessage = homeworkProvider.errorMessage ?? 'خطأ غير معروف';
          Helpers.showErrorSnackBar(context, errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في إنشاء الواجب: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildModernFormField({
    required String label,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: UnifiedDesignSystem.primaryColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
