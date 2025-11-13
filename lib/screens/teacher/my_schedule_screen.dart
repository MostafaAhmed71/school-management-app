import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/teacher_schedule_model.dart';
import '../../models/teacher_setup_model.dart';
import '../../providers/teacher_setup_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/professional_schedule_table.dart';

class MyScheduleScreen extends StatefulWidget {
  const MyScheduleScreen({super.key});

  @override
  State<MyScheduleScreen> createState() => _MyScheduleScreenState();
}

class _MyScheduleScreenState extends State<MyScheduleScreen> {
  int _selectedScheduleIndex = 0;
  bool _isLoading = false;
  bool _isMobileViewForced = true; // العرض الافتراضي هو القائمة

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      await context.read<TeacherSetupProvider>().loadTeacherSetup(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.schedule, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'جدولي الدراسي',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryColor,
                AppTheme.primaryColor.withValues(alpha: 0.8),
              ],
            ),
          ),
        ),
        actions: [
          // زر التبديل بين عرض القائمة والجدول
          Consumer<TeacherSetupProvider>(
            builder: (context, provider, child) {
              if (provider.schedules.isNotEmpty) {
                return IconButton(
                  onPressed: () {
                    setState(() {
                      _isMobileViewForced = !_isMobileViewForced;
                    });
                  },
                  icon: Icon(
                    _isMobileViewForced ? Icons.table_chart : Icons.view_list,
                    color: Colors.white,
                  ),
                  tooltip: _isMobileViewForced ? 'عرض الجدول' : 'عرض القائمة',
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: _showAddScheduleDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('جدول جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<TeacherSetupProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!provider.hasSetup) {
            return _buildNoSetupWidget();
          }

          final schedules = provider.schedules;
          if (schedules.isEmpty) {
            return _buildEmptySchedulesWidget();
          }

          return Column(
            children: [
              // تبويبات الجداول
              _buildScheduleTabs(schedules),

              // محتوى الجدول المحدد
              Expanded(
                child: _buildScheduleContent(schedules[_selectedScheduleIndex]),
              ),
            ],
          );
        },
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
            Icon(
              Icons.schedule,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لم يتم إعداد الملف التعليمي بعد',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'يرجى إكمال إعداد الملف التعليمي أولاً',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // الانتقال لشاشة الإعداد
                // Navigator.of(context).pushNamed('/teacher-setup');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('بدء الإعداد'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySchedulesWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد جداول دراسية',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ بإنشاء جدولك الدراسي الأول',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddScheduleDialog,
              icon: const Icon(Icons.add),
              label: const Text('إنشاء جدول جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleTabs(List<TeacherScheduleModel> schedules) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: schedules.asMap().entries.map((entry) {
            final index = entry.key;
            final schedule = entry.value;
            final isSelected = index == _selectedScheduleIndex;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedScheduleIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppTheme.primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.class_,
                      size: 16,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      schedule.displayName,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildScheduleContent(TeacherScheduleModel schedule) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // معلومات الجدول
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey[50]!,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.schedule,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule.displayName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildInfoChip(
                            icon: Icons.book,
                            label: '${schedule.allSubjects.length} مادة',
                            color: Colors.blue,
                          ),
                          _buildInfoChip(
                            icon: Icons.access_time,
                            label:
                                '${schedule.periods.where((p) => !p.isEmpty).length} حصة',
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleScheduleAction(value, schedule),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('تعديل'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: Row(
                        children: [
                          Icon(Icons.copy, size: 16),
                          SizedBox(width: 8),
                          Text('نسخ'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text('حذف', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // الجدول الدراسي
          Expanded(
            child: _buildProfessionalScheduleTable(schedule),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalScheduleTable(TeacherScheduleModel schedule) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final shouldUseMobileView = _isMobileViewForced || isMobile;

        if (shouldUseMobileView) {
          return _buildMobileScheduleView(schedule);
        } else {
          return _buildDesktopScheduleTable(schedule);
        }
      },
    );
  }

  Widget _buildDesktopScheduleTable(TeacherScheduleModel schedule) {
    // تحويل بيانات الجدول إلى تنسيق المكون الجديد
    final Map<WeekDay, Map<int, ScheduleEntry>> scheduleData = {};

    for (final day in WeekDay.values) {
      scheduleData[day] = {};
      for (int period = 1; period <= 6; period++) {
        final schedulePeriod = schedule.getPeriod(day, period);
        if (schedulePeriod != null && !schedulePeriod.isEmpty) {
          scheduleData[day]![period] =
              ScheduleEntry.fromSchedulePeriod(schedulePeriod);
        }
      }
    }

    return ProfessionalScheduleTable(
      schedule: scheduleData,
      title: schedule.displayName,
      isEditable: true,
      primaryColor: AppTheme.primaryColor,
      onCellTap: (day, period, entry) {
        final schedulePeriod = schedule.getPeriod(day, period);
        _showEditPeriodDialog(schedule, day, period, schedulePeriod);
      },
    );
  }

  Widget _buildMobileScheduleView(TeacherScheduleModel schedule) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // عنوان الجدول
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withValues(alpha: 0.8)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_view_week,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    schedule.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // الجدول بتصميم محمول
          Expanded(
            child: _buildMobileScheduleList(schedule),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileScheduleList(TeacherScheduleModel schedule) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: WeekDay.values.length,
      itemBuilder: (context, dayIndex) {
        final day = WeekDay.values[dayIndex];
        final dayPeriods = <SchedulePeriod>[];

        // جمع حصص اليوم
        for (int period = 1; period <= 6; period++) {
          final schedulePeriod = schedule.getPeriod(day, period);
          if (schedulePeriod != null) {
            dayPeriods.add(schedulePeriod);
          }
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان اليوم
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      day.arabicName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              // حصص اليوم
              ...dayPeriods
                  .map((period) => _buildMobilePeriodTile(schedule, period)),

              // إضافة مؤشر إذا لم تكن هناك حصص
              if (dayPeriods
                  .where((p) => !p.isEmpty && p.subject.isNotEmpty)
                  .isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.grey[400],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'لا توجد حصص في هذا اليوم',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMobilePeriodTile(
      TeacherScheduleModel schedule, SchedulePeriod period) {
    final isEmpty = period.isEmpty || period.subject.isEmpty;

    return InkWell(
      onTap: () =>
          _showEditPeriodDialog(schedule, period.day, period.period, period),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey[200]!,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // رقم الحصة
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isEmpty
                    ? Colors.grey[100]
                    : AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isEmpty
                      ? Colors.grey[300]!
                      : AppTheme.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(
                  '${period.period}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isEmpty ? Colors.grey[600] : AppTheme.primaryColor,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // محتوى الحصة
            Expanded(
              child: isEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'حصة فارغة',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Text(
                          'اضغط للإضافة',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          period.subject,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الحصة ${period.period}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
            ),

            // أيقونة التعديل
            Icon(
              isEmpty ? Icons.add_circle_outline : Icons.edit_outlined,
              color: isEmpty ? Colors.grey[400] : AppTheme.primaryColor,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clearAllPeriods(TeacherScheduleModel schedule) async {
    try {
      final provider = context.read<TeacherSetupProvider>();

      // إنشاء حصص فارغة
      final emptyPeriods = <SchedulePeriod>[];
      for (final day in WeekDay.values) {
        for (int period = 1; period <= 6; period++) {
          emptyPeriods.add(SchedulePeriod(
            day: day,
            period: period,
            subject: '',
            isEmpty: true,
          ));
        }
      }

      final updatedSchedule = schedule.copyWith(periods: emptyPeriods);
      await provider.saveSchedule(updatedSchedule);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم مسح جميع الحصص بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في مسح الحصص: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _handleScheduleAction(String action, TeacherScheduleModel schedule) {
    switch (action) {
      case 'edit':
        _showEditScheduleDialog(schedule);
        break;
      case 'duplicate':
        _duplicateSchedule(schedule);
        break;
      case 'delete':
        _showDeleteConfirmation(schedule);
        break;
    }
  }

  void _showAddScheduleDialog() {
    final provider = context.read<TeacherSetupProvider>();
    final setup = provider.teacherSetup;

    if (setup == null) return;

    showDialog(
      context: context,
      builder: (context) => _AddScheduleDialog(
        availableClasses: setup.allClasses,
        existingSchedules: provider.schedules,
        onAdd: (classInfo) => _createNewSchedule(classInfo),
      ),
    );
  }

  void _showEditPeriodDialog(
    TeacherScheduleModel schedule,
    WeekDay day,
    int periodNumber,
    SchedulePeriod? period,
  ) {
    final provider = context.read<TeacherSetupProvider>();
    final setup = provider.teacherSetup;

    if (setup == null) return;

    // دمج المواد من مصدرين:
    // 1. المواد الأساسية من setup.subjects
    // 2. المواد المضافة في "موادي" من lessonTopics
    final allSubjects = <String>{};

    // إضافة المواد الأساسية
    allSubjects.addAll(setup.subjects);

    // إضافة المواد من "موادي" للفصل المحدد
    final classLessonTopics = provider.lessonTopics.where((lt) {
      return lt.educationLevel == schedule.educationLevel &&
          lt.grade == schedule.grade &&
          lt.section == schedule.section &&
          lt.isActive;
    });

    for (final lessonTopic in classLessonTopics) {
      allSubjects.add(lessonTopic.subject);
    }

    // تحويل إلى قائمة مرتبة
    final sortedSubjects = allSubjects.toList()..sort();

    showDialog(
      context: context,
      builder: (context) => _EditPeriodDialog(
        schedule: schedule,
        day: day,
        periodNumber: periodNumber,
        currentPeriod: period,
        availableSubjects: sortedSubjects,
        onSave: (newPeriod) => _updatePeriod(schedule, newPeriod),
        onDelete: () => _deletePeriod(schedule, day, periodNumber),
      ),
    );
  }

  void _showEditScheduleDialog(TeacherScheduleModel schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل معلومات الجدول'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'جدول: ${schedule.displayName}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'يمكنك تعديل الحصص الفردية بالنقر عليها في الجدول.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'أو استخدم الخيارات التالية:',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearAllPeriods(schedule);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('مسح جميع الحصص'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(TeacherScheduleModel schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف جدول ${schedule.displayName}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteSchedule(schedule);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Future<void> _createNewSchedule(ClassInfo classInfo) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = context.read<AuthProvider>().currentUser!;
      final provider = context.read<TeacherSetupProvider>();

      // إنشاء جدول فارغ
      final periods = <SchedulePeriod>[];
      for (final day in WeekDay.values) {
        for (int period = 1; period <= 6; period++) {
          periods.add(SchedulePeriod(
            day: day,
            period: period,
            subject: '',
            isEmpty: true,
          ));
        }
      }

      final schedule = TeacherScheduleModel(
        id: '',
        teacherId: user.id,
        teacherName: user.name,
        educationLevel: classInfo.educationLevel,
        grade: classInfo.grade,
        section: classInfo.section,
        periods: periods,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await provider.saveSchedule(schedule);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء الجدول بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في إنشاء الجدول: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updatePeriod(
      TeacherScheduleModel schedule, SchedulePeriod newPeriod) async {
    try {
      final provider = context.read<TeacherSetupProvider>();

      // تحديث الحصة في الجدول
      final updatedPeriods = schedule.periods.map((p) {
        if (p.day == newPeriod.day && p.period == newPeriod.period) {
          return newPeriod;
        }
        return p;
      }).toList();

      final updatedSchedule = schedule.copyWith(periods: updatedPeriods);
      await provider.saveSchedule(updatedSchedule);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث الحصة بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحديث الحصة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deletePeriod(
      TeacherScheduleModel schedule, WeekDay day, int periodNumber) async {
    final emptyPeriod = SchedulePeriod(
      day: day,
      period: periodNumber,
      subject: '',
      isEmpty: true,
    );

    await _updatePeriod(schedule, emptyPeriod);
  }

  Future<void> _duplicateSchedule(TeacherScheduleModel schedule) async {
    final provider = context.read<TeacherSetupProvider>();
    final setup = provider.teacherSetup;

    if (setup == null) return;

    // الحصول على الفصول المتاحة (غير المستخدمة)
    final availableClasses = setup.allClasses.where((classInfo) {
      return !provider.schedules.any(
          (existingSchedule) => existingSchedule.classKey == classInfo.key);
    }).toList();

    if (availableClasses.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('جميع الفصول لديها جداول بالفعل'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // عرض حوار اختيار الفصل الجديد
    final selectedClass = await showDialog<ClassInfo>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نسخ الجدول'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('نسخ جدول: ${schedule.displayName}'),
            const SizedBox(height: 16),
            const Text('اختر الفصل الجديد:'),
            const SizedBox(height: 8),
            DropdownButtonFormField<ClassInfo>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: availableClasses.map((classInfo) {
                return DropdownMenuItem<ClassInfo>(
                  value: classInfo,
                  child: Text(classInfo.displayName),
                );
              }).toList(),
              onChanged: (value) => Navigator.of(context).pop(value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );

    if (selectedClass == null) return;

    try {
      final user = context.read<AuthProvider>().currentUser!;

      // إنشاء جدول جديد بنفس الحصص
      final newSchedule = TeacherScheduleModel(
        id: '',
        teacherId: user.id,
        teacherName: user.name,
        educationLevel: selectedClass.educationLevel,
        grade: selectedClass.grade,
        section: selectedClass.section,
        periods: schedule.periods
            .map((period) => SchedulePeriod(
                  day: period.day,
                  period: period.period,
                  subject: period.subject,
                  isEmpty: period.isEmpty,
                ))
            .toList(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await provider.saveSchedule(newSchedule);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم نسخ الجدول بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في نسخ الجدول: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteSchedule(TeacherScheduleModel schedule) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      await provider.deleteSchedule(schedule.id);

      // إعادة تعيين الفهرس المحدد إذا لزم الأمر
      if (_selectedScheduleIndex >= provider.schedules.length) {
        setState(() {
          _selectedScheduleIndex = 0;
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف الجدول بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في حذف الجدول: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// حوار إضافة جدول جديد
class _AddScheduleDialog extends StatefulWidget {
  final List<ClassInfo> availableClasses;
  final List<TeacherScheduleModel> existingSchedules;
  final Function(ClassInfo) onAdd;

  const _AddScheduleDialog({
    required this.availableClasses,
    required this.existingSchedules,
    required this.onAdd,
  });

  @override
  State<_AddScheduleDialog> createState() => _AddScheduleDialogState();
}

class _AddScheduleDialogState extends State<_AddScheduleDialog> {
  ClassInfo? _selectedClass;

  @override
  Widget build(BuildContext context) {
    // الفصول المتاحة (غير المستخدمة)
    final availableClasses = widget.availableClasses.where((classInfo) {
      return !widget.existingSchedules
          .any((schedule) => schedule.classKey == classInfo.key);
    }).toList();

    return AlertDialog(
      title: const Text('إضافة جدول جديد'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (availableClasses.isEmpty) ...[
            const Text('جميع الفصول لديها جداول بالفعل'),
          ] else ...[
            const Text('اختر الفصل:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<ClassInfo>(
              initialValue: _selectedClass,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: availableClasses.map((classInfo) {
                return DropdownMenuItem<ClassInfo>(
                  value: classInfo,
                  child: Text(classInfo.displayName),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedClass = value;
                });
              },
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        if (availableClasses.isNotEmpty)
          ElevatedButton(
            onPressed: _selectedClass != null
                ? () {
                    Navigator.of(context).pop();
                    widget.onAdd(_selectedClass!);
                  }
                : null,
            child: const Text('إضافة'),
          ),
      ],
    );
  }
}

// حوار تعديل الحصة
class _EditPeriodDialog extends StatefulWidget {
  final TeacherScheduleModel schedule;
  final WeekDay day;
  final int periodNumber;
  final SchedulePeriod? currentPeriod;
  final List<String> availableSubjects;
  final Function(SchedulePeriod) onSave;
  final VoidCallback onDelete;

  const _EditPeriodDialog({
    required this.schedule,
    required this.day,
    required this.periodNumber,
    required this.currentPeriod,
    required this.availableSubjects,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<_EditPeriodDialog> createState() => _EditPeriodDialogState();
}

class _EditPeriodDialogState extends State<_EditPeriodDialog> {
  String? _selectedSubject;

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.currentPeriod?.isEmpty == false
        ? widget.currentPeriod!.subject
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        '${widget.day.arabicName} - الحصة ${widget.periodNumber}',
        style: const TextStyle(fontSize: 16),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.schedule.displayName,
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedSubject,
            decoration: const InputDecoration(
              labelText: 'المادة',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('فارغة'),
              ),
              ...widget.availableSubjects.map((subject) {
                return DropdownMenuItem<String>(
                  value: subject,
                  child: Text(subject),
                );
              }),
            ],
            onChanged: (value) {
              setState(() {
                _selectedSubject = value;
              });
            },
          ),
        ],
      ),
      actions: [
        if (widget.currentPeriod?.isEmpty == false)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onDelete();
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            final newPeriod = SchedulePeriod(
              day: widget.day,
              period: widget.periodNumber,
              subject: _selectedSubject ?? '',
              isEmpty: _selectedSubject == null || _selectedSubject!.isEmpty,
            );

            Navigator.of(context).pop();
            widget.onSave(newPeriod);
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
