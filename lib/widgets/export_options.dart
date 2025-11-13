import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/homework_provider.dart';
import '../providers/weekly_plan_provider.dart';
import '../services/export_service.dart';
import '../services/weekly_plan_export_service.dart';
import '../models/user_model.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/aggregated_homework_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class ExportOptions extends StatefulWidget {
  const ExportOptions({super.key});

  @override
  State<ExportOptions> createState() => _ExportOptionsState();
}

class _ExportOptionsState extends State<ExportOptions> {
  String _selectedExportType = 'homework';
  EducationLevel? _selectedLevel;
  DateTime? _selectedDate;
  int? _selectedGrade;
  String? _selectedSection;
  int? _selectedWeek;

  @override
  void initState() {
    super.initState();
    _initializeDefaults();
  }

  void _initializeDefaults() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user?.role == UserRole.deputy && user?.educationLevel != null) {
      _selectedLevel = user!.educationLevel!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                const Text(
                  'خيارات التصدير',
                  style: AppTheme.subHeadingStyle,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Export Type Selection
            Text(
              'نوع التصدير',
              style:
                  AppTheme.captionStyle.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildExportTypeCard(
                    'homework',
                    'الواجبات',
                    Icons.assignment,
                    _selectedExportType == 'homework',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildExportTypeCard(
                    'weekly_plan',
                    'الخطط الأسبوعية',
                    Icons.calendar_view_week,
                    _selectedExportType == 'weekly_plan',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Education Level Selection
            Text(
              'المرحلة التعليمية',
              style:
                  AppTheme.captionStyle.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                final user = authProvider.currentUser;

                // تحديد المراحل المتاحة حسب دور المستخدم
                List<EducationLevel> availableLevels;
                if (user?.role == UserRole.deputy &&
                    user?.educationLevel != null) {
                  // الوكيل يرى مرحلته فقط
                  availableLevels = [user!.educationLevel!];
                } else if (user?.role == UserRole.principal) {
                  // المدير يرى جميع المراحل
                  availableLevels = EducationLevel.values;
                } else {
                  // المعلم لا يحتاج لهذا الخيار
                  availableLevels = [];
                }

                return DropdownButtonFormField<EducationLevel>(
                  initialValue: _selectedLevel,
                  decoration: InputDecoration(
                    hintText: user?.role == UserRole.deputy
                        ? Helpers.getEducationLevelArabic(user!.educationLevel!)
                        : 'جميع المراحل',
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: availableLevels.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(Helpers.getEducationLevelArabic(level)),
                    );
                  }).toList(),
                  onChanged: user?.role == UserRole.deputy
                      ? null // تعطيل التغيير للوكيل
                      : (value) {
                          setState(() {
                            _selectedLevel = value;
                            _selectedGrade =
                                null; // Reset grade when level changes
                          });
                        },
                );
              },
            ),
            const SizedBox(height: 16),

            // Grade and Section Selection (when education level is selected)
            if (_selectedLevel != null) ...[
              Row(
                children: [
                  // Grade Selection
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الصف (اختياري)',
                          style: AppTheme.captionStyle
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          initialValue: _selectedGrade,
                          decoration: const InputDecoration(
                            hintText: 'جميع الصفوف',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          items:
                              _getGradesForLevel(_selectedLevel!).map((grade) {
                            return DropdownMenuItem(
                              value: grade,
                              child: Text(Helpers.getGradeArabic(
                                  grade, _selectedLevel!)),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedGrade = value;
                              _selectedSection =
                                  null; // Reset section when grade changes
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Section Selection
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الفصل (اختياري)',
                          style: AppTheme.captionStyle
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSection,
                          decoration: const InputDecoration(
                            hintText: 'جميع الفصول',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          items: AppConstants.defaultSections.map((section) {
                            return DropdownMenuItem(
                              value: section,
                              child: Text('فصل $section'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSection = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Date Selection
            Text(
              'التاريخ (اختياري)',
              style:
                  AppTheme.captionStyle.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.grey[600]),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate != null
                          ? Helpers.formatDate(_selectedDate!)
                          : 'جميع التواريخ',
                      style: TextStyle(
                        color: _selectedDate != null
                            ? Colors.black
                            : Colors.grey[600],
                      ),
                    ),
                    const Spacer(),
                    if (_selectedDate != null)
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _selectedDate = null;
                          });
                        },
                        icon: const Icon(Icons.clear, size: 20),
                      ),
                  ],
                ),
              ),
            ),

            // Week Selection (for weekly plans)
            if (_selectedExportType == 'weekly_plan') ...[
              const SizedBox(height: 16),
              Text(
                'الأسبوع (اختياري)',
                style:
                    AppTheme.captionStyle.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _selectedWeek,
                decoration: const InputDecoration(
                  hintText: 'جميع الأسابيع',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: AppConstants.academicWeeks.map((week) {
                  return DropdownMenuItem(
                    value: week,
                    child: Text('الأسبوع $week'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedWeek = value;
                  });
                },
              ),
            ],

            // Export Button
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _exportProfessionally,
                icon: const Icon(Icons.download),
                label: const Text('تصدير'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Diagnostic Button (for weekly plans)
            if (_selectedExportType == 'weekly_plan') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _diagnoseWeeklyPlans,
                  icon: const Icon(Icons.bug_report, color: Colors.orange),
                  label: const Text('تشخيص الخطط الأسبوعية',
                      style: TextStyle(color: Colors.orange)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                  ),
                ),
              ),
            ],

            // Add bottom padding for safe area
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildExportTypeCard(
      String type, String title, IconData icon, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedExportType = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color:
              isSelected ? AppTheme.primaryColor.withValues(alpha: 0.1) : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? AppTheme.primaryColor : Colors.grey[600],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? AppTheme.primaryColor : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  /// تصدير الواجبات بشكل احترافي
  Future<void> _exportProfessionally() async {
    if (_selectedExportType == 'homework') {
      await _exportHomeworksProfessionally();
    } else {
      await _exportWeeklyPlansProfessionally();
    }
  }

  Future<void> _exportHomeworksProfessionally() async {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);

    try {
      // رسالة تحميل مخصصة حسب الاختيار
      String loadingMessage = 'جاري التصدير الاحترافي';
      if (_selectedSection != null) {
        loadingMessage += ' للفصل $_selectedSection';
      }
      loadingMessage += '...';

      Helpers.showLoadingDialog(context, loadingMessage);

      // الحصول على الواجبات حسب المرشحات
      final homeworks = await homeworkProvider.getHomeworksForExport(
        educationLevel: _selectedLevel,
        grade: _selectedGrade,
        section: _selectedSection,
        date: _selectedDate,
      );

      print('🔍 تم جلب ${homeworks.length} واجب للتصدير');
      if (_selectedSection != null) {
        print('   📌 الفصل المحدد: $_selectedSection');
      }

      if (!mounted) return;
      Helpers.hideLoadingDialog(context);

      if (homeworks.isEmpty) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'لا توجد واجبات للتصدير');
        }
        return;
      }

      // تجميع الواجبات حسب الفصل
      final groupedHomeworks = <String, List<HomeworkModel>>{};
      for (final homework in homeworks) {
        // إذا تم تحديد فصل معين، تصدير ذلك الفصل فقط
        if (_selectedSection != null) {
          // التحقق من أن الواجب يحتوي على الفصل المحدد
          if (homework.sections.contains(_selectedSection)) {
            final key =
                '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)}_$_selectedSection';
            groupedHomeworks.putIfAbsent(key, () => []).add(homework);
            print(
                '   ✅ تمت إضافة واجب ${homework.subject} للفصل $_selectedSection');
          } else {
            print(
                '   ⚠️ تم تجاهل واجب ${homework.subject} (لا يحتوي على الفصل $_selectedSection)');
          }
        } else {
          // إذا لم يتم تحديد فصل، تصدير جميع الفصول
          for (final section in homework.sections) {
            final key =
                '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)}_$section';
            groupedHomeworks.putIfAbsent(key, () => []).add(homework);
            print('   ✅ تمت إضافة واجب ${homework.subject} للفصل $section');
          }
        }
      }

      print('📊 إجمالي المجموعات المُجمعة: ${groupedHomeworks.length}');
      for (final entry in groupedHomeworks.entries) {
        print('   📋 ${entry.key}: ${entry.value.length} واجب');
      }

      // تصدير كل مجموعة بشكل احترافي
      int exportedCount = 0;
      for (final entry in groupedHomeworks.entries) {
        final classHomeworks = entry.value.take(6).toList(); // حد أقصى 6 واجبات

        if (classHomeworks.isNotEmpty) {
          // استخراج الفصل من المفتاح (آخر جزء بعد الشرطة السفلية)
          final sectionFromKey = entry.key.split('_').last;
          final aggregatedHomework = AggregatedHomework(
            classKey: entry.key,
            educationLevel: classHomeworks.first.educationLevel,
            grade: classHomeworks.first.grade,
            section: sectionFromKey,
            aggregationDate: _selectedDate ?? DateTime.now(),
            homeworks: classHomeworks,
          );

          await ExportService.instance
              .exportHomeworksProfessionally(aggregatedHomework);
          exportedCount++;

          // تأخير قصير بين التصديرات
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (mounted) {
        String message;
        if (_selectedSection != null) {
          message =
              'تم التصدير الاحترافي للفصل $_selectedSection بنجاح! يمكنك إغلاق الشاشة أو تصدير المزيد';
        } else {
          message =
              'تم التصدير الاحترافي لـ $exportedCount فصل بنجاح! يمكنك إغلاق الشاشة أو تصدير المزيد';
        }
        Helpers.showSuccessSnackBar(context, message);
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في التصدير: $e');
      }
    }
  }

  Future<void> _exportWeeklyPlansProfessionally() async {
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);

    try {
      Helpers.showLoadingDialog(context, 'جاري تصدير الخطط الأسبوعية...');

      // الحصول على الخطط الأسبوعية حسب المرشحات
      final plans = await weeklyPlanProvider.getWeeklyPlansForExport(
        educationLevel: _selectedLevel,
        grade: _selectedGrade,
        section: _selectedSection,
        weekNumber: _selectedWeek,
      );

      if (!mounted) return;
      Helpers.hideLoadingDialog(context);

      if (plans.isEmpty) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'لا توجد خطط أسبوعية للتصدير');
        }
        return;
      }

      // تجميع الخطط حسب الفصل والأسبوع
      final groupedPlans = <String, List<WeeklyPlanModel>>{};
      for (final plan in plans) {
        final key =
            '${Helpers.getGradeArabic(plan.grade, plan.educationLevel)}_${plan.section}_${plan.weekNumber}';
        groupedPlans.putIfAbsent(key, () => []).add(plan);
      }

      // تصدير كل مجموعة
      int exportedCount = 0;
      for (final entry in groupedPlans.entries) {
        final classPlan = entry.value;

        if (classPlan.isNotEmpty) {
          final keyParts = entry.key.split('_');
          final sectionFromKey = keyParts[keyParts.length - 2]; // الفصل
          final weekFromKey = int.parse(keyParts.last); // الأسبوع

          // إنشاء خطة مجمعة
          final aggregatedPlan = AggregatedWeeklyPlan(
            classKey: entry.key,
            educationLevel: classPlan.first.educationLevel,
            grade: classPlan.first.grade,
            section: sectionFromKey,
            weekNumber: weekFromKey,
            schedule: _buildScheduleFromPlans(classPlan),
            sourcePlans: classPlan,
            aggregationDate: DateTime.now(),
          );

          // تصدير الخطة
          await WeeklyPlanExportService.exportWeeklyPlan(aggregatedPlan);
          exportedCount++;

          // تأخير قصير بين التصديرات
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (mounted) {
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير $exportedCount خطة أسبوعية بنجاح! يمكنك إغلاق الشاشة أو تصدير المزيد',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير الخطط الأسبوعية: $e');
      }
    }
  }

  /// الحصول على قائمة الصفوف حسب المرحلة التعليمية
  List<int> _getGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return [1, 2, 3];
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  /// بناء الجدول الزمني من الخطط
  Map<WeekDay, Map<int, WeeklyPlanEntry>> _buildScheduleFromPlans(
      List<WeeklyPlanModel> plans) {
    final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule = {};

    // تهيئة الجدول
    for (final day in WeekDay.values) {
      schedule[day] = {};
      for (int period = 1; period <= 6; period++) {
        schedule[day]![period] = WeeklyPlanEntry(
          day: day,
          period: period,
          subject: '',
          lessonTopic: '',
        );
      }
    }

    // ملء الجدول من الخطط
    for (final plan in plans) {
      for (final entry in plan.entries) {
        schedule[entry.day]![entry.period] = entry;
      }
    }

    return schedule;
  }

  /// تشخيص الخطط الأسبوعية
  Future<void> _diagnoseWeeklyPlans() async {
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);

    try {
      Helpers.showLoadingDialog(context, 'جاري تشخيص الخطط الأسبوعية...');

      // استدعاء دالة التشخيص
      await weeklyPlanProvider.diagnoseWeeklyPlans();

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
          context,
          'تم التشخيص بنجاح! تحقق من وحدة التحكم للتفاصيل',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في التشخيص: $e');
      }
    }
  }
}
