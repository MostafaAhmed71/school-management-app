import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/weekly_plan_model.dart';
import '../../models/teacher_schedule_model.dart' as schedule_model;
import '../../providers/auth_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../providers/teacher_setup_provider.dart';
import '../../services/weekly_plan_service.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/app_logger.dart';

enum ConflictDialogResult { cancel, edit, replace }

class EnhancedCreateWeeklyPlanScreen extends StatefulWidget {
  const EnhancedCreateWeeklyPlanScreen({super.key});

  @override
  State<EnhancedCreateWeeklyPlanScreen> createState() =>
      _EnhancedCreateWeeklyPlanScreenState();
}

class _EnhancedCreateWeeklyPlanScreenState
    extends State<EnhancedCreateWeeklyPlanScreen> {
  final _formKey = GlobalKey<FormState>();

  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSection;
  int? _selectedWeek;

  schedule_model.TeacherScheduleModel? _selectedSchedule;
  final List<WeeklyPlanEntry> _entries = [];
  bool _isLoading = false;

  // متحكمات النص لمواضيع الدروس
  final Map<String, TextEditingController> _topicControllers = {};

  @override
  void initState() {
    super.initState();
    _loadTeacherData();
  }

  Future<void> _loadTeacherData() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      await context.read<TeacherSetupProvider>().loadTeacherSetup(user.id);
    }
  }

  @override
  void dispose() {
    // تنظيف متحكمات النص
    for (final controller in _topicControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // إخفاء الكيبورد عند النقر خارج الحقول
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // إضافة هذا الإعداد لحل مشكلة الكيبورد
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text(
            'إنشاء خطة أسبوعية',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: UnifiedDesignSystem.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Consumer<TeacherSetupProvider>(
          builder: (context, setupProvider, child) {
            if (setupProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!setupProvider.hasSetup || !setupProvider.isSetupComplete) {
              return _buildNoSetupWidget();
            }

            return _buildMainContent(setupProvider);
          },
        ),
      ),
    );
  }

  Widget _buildNoSetupWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning,
              size: 80,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              'يجب إكمال إعداد الملف التعليمي أولاً',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.orange,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'لاستخدام هذه الميزة، يرجى إكمال إعداد الملف التعليمي والجداول الدراسية',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(TeacherSetupProvider setupProvider) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // معلومات الخطة - Modern Design
            _buildModernPlanInfoSection(setupProvider),

            // الجدول الدراسي
            if (_selectedSchedule != null) ...[
              const SizedBox(height: 24),
              _buildModernScheduleSection(setupProvider),
              const SizedBox(height: 24),

              // زر الحفظ - Modern Design
              _buildModernSaveButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModernPlanInfoSection(TeacherSetupProvider setupProvider) {
    final schedules = setupProvider.schedules;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: UnifiedDesignSystem.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: UnifiedDesignSystem.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'معلومات الخطة',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // اختيار الجدول الدراسي
          const Row(
            children: [
              Icon(
                Icons.calendar_view_week_outlined,
                color: UnifiedDesignSystem.primaryColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'الجدول الدراسي',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<schedule_model.TeacherScheduleModel>(
            initialValue: _selectedSchedule,
            decoration: InputDecoration(
              hintText: 'اختر الجدول الدراسي',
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
            items: schedules.map((schedule) {
              return DropdownMenuItem<schedule_model.TeacherScheduleModel>(
                value: schedule,
                child: Text(
                  schedule.displayName,
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
              );
            }).toList(),
            onChanged: (schedule) {
              setState(() {
                _selectedSchedule = schedule;
                if (schedule != null) {
                  _selectedLevel = schedule.educationLevel;
                  _selectedGrade = schedule.grade;
                  _selectedSection = schedule.section;
                  _initializeEntriesFromSchedule(schedule, setupProvider);
                }
              });
            },
            validator: (value) {
              if (value == null) {
                return 'يرجى اختيار الجدول الدراسي';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // رقم الأسبوع
          const Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: UnifiedDesignSystem.primaryColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'رقم الأسبوع',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedWeek,
            decoration: InputDecoration(
              hintText: 'اختر رقم الأسبوع',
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
            items: List.generate(20, (index) => index + 1).map((week) {
              return DropdownMenuItem<int>(
                value: week,
                child: Text(
                  'الأسبوع $week',
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
              );
            }).toList(),
            onChanged: (week) {
              setState(() {
                _selectedWeek = week;
              });
            },
            validator: (value) {
              if (value == null) {
                return 'يرجى اختيار رقم الأسبوع';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModernScheduleSection(TeacherSetupProvider setupProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: UnifiedDesignSystem.warningColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.calendar_view_week_outlined,
                color: UnifiedDesignSystem.warningColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'الجدول الأسبوعي',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'أدخل مواضيع الدروس لكل حصة يدوياً',
          style: TextStyle(
            fontSize: 14,
            color: UnifiedDesignSystem.textSecondary,
            fontFamily: 'Cairo',
          ),
        ),
        const SizedBox(height: 20),
        // استبدال ListView بـ Column لتجنب مشاكل التمرير المتداخل
        ...WeekDay.values.map((day) {
          return _buildModernDayCard(day, setupProvider);
        }),
      ],
    );
  }

  Widget _buildModernDayCard(WeekDay day, TeacherSetupProvider setupProvider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: UnifiedDesignSystem.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // رأس اليوم - Modern Design
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  UnifiedDesignSystem.primaryColor,
                  UnifiedDesignSystem.primaryColor.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Text(
              _getWeekDayArabic(day),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // الحصص
          ...List.generate(6, (index) {
            final period = index + 1;
            return _buildModernPeriodRow(day, period, setupProvider);
          }),
        ],
      ),
    );
  }

  Widget _buildModernPeriodRow(
      WeekDay day, int period, TeacherSetupProvider setupProvider) {
    // تحويل WeekDay إلى schedule_model.WeekDay
    final scheduleDay = schedule_model.WeekDay.values.firstWhere(
      (d) => d.name == day.name,
      orElse: () => schedule_model.WeekDay.sunday,
    );

    // الحصول على الحصة من الجدول الأساسي
    final schedulePeriod = _selectedSchedule?.getPeriod(scheduleDay, period);

    if (schedulePeriod == null || schedulePeriod.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: UnifiedDesignSystem.dividerColor,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$period',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'فارغة',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      );
    }

    // البحث عن الحصة في قائمة الخطة
    final entryIndex = _entries.indexWhere(
      (e) => e.day == day && e.period == period,
    );
    final entry = entryIndex != -1 ? _entries[entryIndex] : null;

    // إنشاء مفتاح فريد للحصة
    final periodKey = '${day.name}_$period';

    // إنشاء متحكم النص إذا لم يكن موجوداً
    if (!_topicControllers.containsKey(periodKey)) {
      _topicControllers[periodKey] = TextEditingController(
        text: entry?.lessonTopic ?? '',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: UnifiedDesignSystem.dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // رقم الحصة
          Container(
            width: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$period',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: UnifiedDesignSystem.primaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // المادة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: UnifiedDesignSystem.warningColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              schedulePeriod.subject,
              style: const TextStyle(
                fontSize: 13,
                color: UnifiedDesignSystem.warningColor,
                fontWeight: FontWeight.w600,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          const SizedBox(width: 12),

          // إدخال موضوع الدرس
          Expanded(
            child: TextFormField(
              controller: _topicControllers[periodKey],
              decoration: InputDecoration(
                hintText: 'موضوع الدرس',
                hintStyle: TextStyle(
                  color: Colors.grey[500],
                  fontFamily: 'Cairo',
                  fontSize: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: UnifiedDesignSystem.backgroundColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                isDense: true,
              ),
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'Cairo',
              ),
              scrollPadding: const EdgeInsets.all(20.0),
              textInputAction: TextInputAction.next,
              onChanged: (topic) {
                setState(() {
                  if (entryIndex != -1) {
                    _entries[entryIndex] = _entries[entryIndex].copyWith(
                      lessonTopic: topic,
                    );
                  } else if (topic.isNotEmpty) {
                    _entries.add(WeeklyPlanEntry(
                      day: day,
                      period: period,
                      subject: schedulePeriod.subject,
                      lessonTopic: topic,
                    ));
                  }
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _savePlan,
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
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'حفظ الخطة الأسبوعية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
      ),
    );
  }

  void _initializeEntriesFromSchedule(
      schedule_model.TeacherScheduleModel schedule,
      TeacherSetupProvider setupProvider) {
    _entries.clear();

    // إنشاء حصص فارغة بناءً على الجدول الدراسي
    for (final schedulePeriod in schedule.periods) {
      if (!schedulePeriod.isEmpty) {
        // تحويل schedule_model.WeekDay إلى WeekDay
        final weekDay = WeekDay.values.firstWhere(
          (d) => d.name == schedulePeriod.day.name,
          orElse: () => WeekDay.sunday,
        );

        _entries.add(WeeklyPlanEntry(
          day: weekDay,
          period: schedulePeriod.period,
          subject: schedulePeriod.subject,
          lessonTopic: '', // سيتم اختياره من القائمة
        ));
      }
    }
  }

  Future<void> _savePlan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // التحقق من وجود حصص مع مواضيع دروس
    final validEntries =
        _entries.where((entry) => entry.lessonTopic.isNotEmpty).toList();

    if (validEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار موضوع درس واحد على الأقل'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = context.read<AuthProvider>().currentUser!;
      final weeklyPlanProvider = context.read<WeeklyPlanProvider>();

      final plan = WeeklyPlanModel(
        id: '',
        teacherId: user.id,
        teacherName: user.name,
        educationLevel: _selectedLevel!,
        grade: _selectedGrade!,
        section: _selectedSection!,
        weekNumber: _selectedWeek!,
        entries: validEntries,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // فحص التعارضات أولاً
      final conflictResult = await weeklyPlanProvider.checkForConflicts(plan);

      bool replaceConflicts = false;
      if (conflictResult.hasConflicts) {
        // إظهار حوار التعارضات
        final dialogResult = await _showConflictDialog(conflictResult);
        if (dialogResult == ConflictDialogResult.cancel) {
          return; // المستخدم ألغى العملية
        } else if (dialogResult == ConflictDialogResult.edit) {
          return; // المستخدم يريد تعديل الحصص
        } else if (dialogResult == ConflictDialogResult.replace) {
          replaceConflicts = true; // المستخدم يريد استبدال الحصص
        }
      }

      final success = await weeklyPlanProvider.createWeeklyPlan(plan,
          replaceConflicts: replaceConflicts);

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          final successMessage = replaceConflicts
              ? 'تم حفظ الخطة الأسبوعية بنجاح مع استبدال الحصص المتعارضة!'
              : 'تم حفظ الخطة الأسبوعية بنجاح!';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(successMessage),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
        } else {
          // عرض رسالة الخطأ من Provider
          final errorMessage =
              weeklyPlanProvider.errorMessage ?? 'حدث خطأ غير معروف';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.error('خطأ في حفظ الخطة الأسبوعية: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ في الحفظ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getWeekDayArabic(WeekDay day) {
    switch (day) {
      case WeekDay.sunday:
        return 'الأحد';
      case WeekDay.monday:
        return 'الاثنين';
      case WeekDay.tuesday:
        return 'الثلاثاء';
      case WeekDay.wednesday:
        return 'الأربعاء';
      case WeekDay.thursday:
        return 'الخميس';
    }
  }

  Future<ConflictDialogResult> _showConflictDialog(
      ConflictCheckResult conflictResult) async {
    return await showDialog<ConflictDialogResult>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 28),
                  SizedBox(width: 8),
                  Text('تعارض في الجدول الدراسي'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'تم العثور على تعارضات في الحصص التالية:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ...conflictResult.conflicts.map((conflict) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            border: Border.all(color: Colors.red.shade200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${conflict.dayArabic} - الحصة ${conflict.period}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('المادة: ${conflict.subject}'),
                              Text('موضوع الدرس: ${conflict.lessonTopic}'),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'محجوزة للمعلم:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(conflict.conflictingTeacherName),
                                    Text(
                                        'المادة: ${conflict.conflictingSubject}'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 16),
                    const Text(
                      'ماذا تريد أن تفعل؟',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ConflictDialogResult.cancel),
                  child: const Text('إلغاء'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ConflictDialogResult.edit),
                  child: const Text('تعديل الحصص'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ConflictDialogResult.replace),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('استبدال الحصص القديمة'),
                ),
              ],
            );
          },
        ) ??
        ConflictDialogResult.cancel;
  }
}
