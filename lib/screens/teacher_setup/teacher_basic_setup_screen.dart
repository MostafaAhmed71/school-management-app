import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/teacher_setup_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../providers/teacher_setup_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/modern_ui_components.dart';
import 'teacher_schedule_setup_screen.dart';

class TeacherBasicSetupScreen extends StatefulWidget {
  const TeacherBasicSetupScreen({super.key});

  @override
  State<TeacherBasicSetupScreen> createState() =>
      _TeacherBasicSetupScreenState();
}

class _TeacherBasicSetupScreenState extends State<TeacherBasicSetupScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // بيانات الإعداد
  final Set<EducationLevel> _selectedLevels = {};
  final Map<EducationLevel, Set<int>> _selectedGradesByLevel = {};
  final Map<String, Set<String>> _selectedSectionsByGrade =
      {}; // مفتاح: level_grade، قيمة: فصول
  final Set<String> _selectedSubjects = {};

  // الصفوف المتاحة لكل مرحلة
  final Map<EducationLevel, List<int>> _availableGrades = {
    EducationLevel.middle: [1, 2, 3],
    EducationLevel.high: [1, 2, 3],
  };

  // الفصول المتاحة
  final List<String> _availableSections = ['أ', 'ب', 'ج', 'د'];

  @override
  void initState() {
    super.initState();
    // تحميل المواد عند بدء الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final subjectProvider =
          Provider.of<SubjectsManagementProvider>(context, listen: false);
      subjectProvider.loadSubjects();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعداد الملف التعليمي'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // مؤشر التقدم
          _buildProgressIndicator(),

          // محتوى الصفحات
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                _buildWelcomePage(),
                _buildEducationLevelsPage(),
                _buildGradesPage(),
                _buildSectionsPage(),
                _buildSubjectsPage(),
              ],
            ),
          ),

          // أزرار التنقل
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: List.generate(5, (index) {
          final isActive = index <= _currentPage;
          final isCompleted = index < _currentPage;

          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 4 ? 8 : 0),
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.primaryColor
                    : isActive
                        ? AppTheme.primaryColor.withValues(alpha: 0.5)
                        : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.school,
            size: 100,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(height: 32),
          Text(
            'مرحباً بك في إعداد ملفك التعليمي',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'سنقوم معاً بإعداد ملفك التعليمي الشامل الذي يتضمن:\n\n'
            '• المراحل والصفوف التي تدرسها\n'
            '• الفصول والمواد الدراسية\n'
            '• مواضيع الدروس لكل مادة\n'
            '• الجدول الدراسي الأسبوعي\n\n'
            'هذا الإعداد سيساعدك في إنشاء الخطط الأسبوعية والواجبات بسهولة أكبر.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ModernCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'يمكنك تعديل هذه الإعدادات لاحقاً من لوحة التحكم',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryColor,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationLevelsPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر المراحل التعليمية',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك اختيار أكثر من مرحلة',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              children: EducationLevel.values.map((level) {
                final isSelected = _selectedLevels.contains(level);
                final levelName = Helpers.getEducationLevelArabic(level);

                return ModernCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? AppTheme.primaryColor : Colors.grey,
                    ),
                    title: Text(
                      levelName,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? AppTheme.primaryColor : null,
                      ),
                    ),
                    subtitle: Text(_getLevelDescription(level)),
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedLevels.remove(level);
                          _selectedGradesByLevel.remove(level);
                        } else {
                          _selectedLevels.add(level);
                          _selectedGradesByLevel[level] = {};
                        }
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر الصفوف لكل مرحلة',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك اختيار أكثر من صف في كل مرحلة',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              children: _selectedLevels.map((level) {
                return _buildLevelGradesSection(level);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelGradesSection(EducationLevel level) {
    final levelName = Helpers.getEducationLevelArabic(level);
    final availableGrades = _availableGrades[level] ?? [];
    final selectedGrades = _selectedGradesByLevel[level] ?? {};

    return ModernCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              levelName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableGrades.map((grade) {
                final isSelected = selectedGrades.contains(grade);

                return FilterChip(
                  label: Text('الصف $grade'),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedGradesByLevel[level]!.add(grade);
                      } else {
                        _selectedGradesByLevel[level]!.remove(grade);
                      }
                    });
                  },
                  selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                  checkmarkColor: AppTheme.primaryColor,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionsPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر الفصول لكل صف',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك اختيار فصول مختلفة لكل صف',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              children: _buildGradeSectionsWidgets(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGradeSectionsWidgets() {
    final widgets = <Widget>[];

    for (final level in _selectedLevels) {
      final grades = _selectedGradesByLevel[level] ?? {};
      for (final grade in grades) {
        widgets.add(_buildGradeSectionsCard(level, grade));
      }
    }

    return widgets;
  }

  Widget _buildGradeSectionsCard(EducationLevel level, int grade) {
    final levelName = Helpers.getEducationLevelArabic(level);
    final gradeKey = '${level.toString().split('.').last}_$grade';
    final selectedSections = _selectedSectionsByGrade[gradeKey] ?? {};

    return ModernCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$levelName - الصف $grade',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableSections.map((section) {
                final isSelected = selectedSections.contains(section);

                return FilterChip(
                  label: Text('فصل $section'),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (!_selectedSectionsByGrade.containsKey(gradeKey)) {
                        _selectedSectionsByGrade[gradeKey] = <String>{};
                      }

                      if (selected) {
                        _selectedSectionsByGrade[gradeKey]!.add(section);
                      } else {
                        _selectedSectionsByGrade[gradeKey]!.remove(section);
                      }
                    });
                  },
                  selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                  checkmarkColor: AppTheme.primaryColor,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectsPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر المواد التي تدرسها',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك اختيار أكثر من مادة',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Consumer<SubjectsManagementProvider>(
              builder: (context, subjectProvider, child) {
                if (subjectProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (subjectProvider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          subjectProvider.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.red[600],
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => subjectProvider.loadSubjects(),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }

                // فلترة المواد حسب المراحل التعليمية المختارة
                final allSubjects = subjectProvider.activeSubjects;
                final filteredSubjects = allSubjects.where((subject) {
                  return _selectedLevels.contains(subject.educationLevel);
                }).toList();

                if (filteredSubjects.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.subject,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _selectedLevels.isEmpty
                              ? 'يرجى اختيار المراحل التعليمية أولاً'
                              : 'لا توجد مواد متاحة للمراحل المختارة',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredSubjects.length,
                  itemBuilder: (context, index) {
                    final subject = filteredSubjects[index];
                    final isSelected = _selectedSubjects.contains(subject.name);

                    return ModernCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color:
                              isSelected ? AppTheme.primaryColor : Colors.grey,
                        ),
                        title: Text(
                          subject.name,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected ? AppTheme.primaryColor : null,
                          ),
                        ),
                        subtitle: Text(
                          'للمرحلة ${Helpers.getEducationLevelArabic(subject.educationLevel)}',
                        ),
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedSubjects.remove(subject.name);
                            } else {
                              _selectedSubjects.add(subject.name);
                            }
                          });
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _goToPreviousPage,
                child: const Text('السابق'),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _canProceed() ? _goToNextPage : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(_currentPage == 4 ? 'التالي' : 'التالي'),
            ),
          ),
        ],
      ),
    );
  }

  String _getLevelDescription(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return 'الصفوف 1-3';
      case EducationLevel.high:
        return 'الصفوف 1-3';
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return true; // صفحة الترحيب
      case 1:
        return _selectedLevels.isNotEmpty;
      case 2:
        return _selectedGradesByLevel.values.any((grades) => grades.isNotEmpty);
      case 3:
        return _selectedSectionsByGrade.values
            .any((sections) => sections.isNotEmpty);
      case 4:
        return _selectedSubjects.isNotEmpty;
      default:
        return false;
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToNextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _proceedToNextScreen();
    }
  }

  Future<void> _proceedToNextScreen() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    try {
      // إنشاء نموذج الإعداد (بدون تحديد isSetupComplete لأن الجدول لم يتم إدخاله بعد)
      final setup = TeacherSetupModel(
        id: user.id,
        teacherId: user.id,
        teacherName: user.name,
        educationLevels: _selectedLevels.toList(),
        gradesByLevel: _selectedGradesByLevel.map(
          (level, grades) => MapEntry(level, grades.toList()),
        ),
        sectionsByGrade: _selectedSectionsByGrade.map(
          (gradeKey, sections) => MapEntry(gradeKey, sections.toList()),
        ),
        subjects: _selectedSubjects.toList(),
        isSetupComplete:
            false, // لم يتم إكمال الإعداد بعد - يحتاج لإدخال الجدول
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // حفظ الإعداد الأولي
      final setupProvider = context.read<TeacherSetupProvider>();
      await setupProvider.saveTeacherSetup(setup);

      if (mounted) {
        // الانتقال لشاشة إعداد الجدول الدراسي
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => TeacherScheduleSetupScreen(
              setup: setup,
              lessonTopics: const [], // سيتم إنشاؤها في شاشة الجدول
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حفظ الإعدادات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
