import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/teacher_setup_model.dart';
import '../../models/lesson_topics_model.dart';
import '../../models/teacher_schedule_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/teacher_setup_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_logger.dart';
import '../dashboard/teacher_dashboard.dart';

class TeacherScheduleSetupScreen extends StatefulWidget {
  final TeacherSetupModel setup;
  final List<LessonTopicsModel> lessonTopics;

  const TeacherScheduleSetupScreen({
    super.key,
    required this.setup,
    required this.lessonTopics,
  });

  @override
  State<TeacherScheduleSetupScreen> createState() =>
      _TeacherScheduleSetupScreenState();
}

class _TeacherScheduleSetupScreenState
    extends State<TeacherScheduleSetupScreen> {
  final TeacherSetupService _setupService = TeacherSetupService.instance;
  final PageController _pageController = PageController();

  int _currentClassIndex = 0;
  bool _isLoading = false;

  // الجداول الدراسية لكل فصل
  final Map<String, List<SchedulePeriod>> _schedulesByClass = {};

  // معلومات التعارض
  final Map<String, List<ConflictInfo>> _conflictsByPeriod = {};

  @override
  void initState() {
    super.initState();
    _initializeSchedules();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _initializeSchedules() {
    // إنشاء جدول فارغ لكل فصل
    for (final classInfo in widget.setup.allClasses) {
      final periods = <SchedulePeriod>[];

      // إنشاء 30 حصة (6 حصص × 5 أيام)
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

      _schedulesByClass[classInfo.key] = periods;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء الجدول الدراسي'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // مؤشر التقدم
          _buildProgressIndicator(),

          // تبويبات الفصول
          _buildClassTabs(),

          // محتوى الجدول
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentClassIndex = index;
                });
              },
              itemCount: widget.setup.allClasses.length,
              itemBuilder: (context, index) {
                final classInfo = widget.setup.allClasses[index];
                return _buildScheduleGrid(classInfo);
              },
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
        children: List.generate(3, (index) {
          final isActive = index <= 2; // المرحلة الثالثة
          final isCompleted = index < 2;

          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.primaryColor
                    : isActive
                        ? AppTheme.primaryColor.withOpacity(0.5)
                        : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildClassTabs() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.setup.allClasses.length,
        itemBuilder: (context, index) {
          final classInfo = widget.setup.allClasses[index];
          final isSelected = index == _currentClassIndex;

          return GestureDetector(
            onTap: () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  classInfo.displayName,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScheduleGrid(ClassInfo classInfo) {
    final periods = _schedulesByClass[classInfo.key] ?? [];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'جدول ${classInfo.displayName}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                border: TableBorder.all(color: Colors.grey[300]!),
                columnWidths: const {
                  0: FixedColumnWidth(80),
                  1: FlexColumnWidth(),
                  2: FlexColumnWidth(),
                  3: FlexColumnWidth(),
                  4: FlexColumnWidth(),
                  5: FlexColumnWidth(),
                },
                children: [
                  // رأس الجدول
                  TableRow(
                    decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1)),
                    children: [
                      _buildTableHeader('الحصة'),
                      _buildTableHeader('الأحد'),
                      _buildTableHeader('الاثنين'),
                      _buildTableHeader('الثلاثاء'),
                      _buildTableHeader('الأربعاء'),
                      _buildTableHeader('الخميس'),
                    ],
                  ),

                  // صفوف الحصص
                  ...List.generate(6, (periodIndex) {
                    final periodNumber = periodIndex + 1;

                    return TableRow(
                      children: [
                        _buildTableHeader('$periodNumber'),
                        ...WeekDay.values.map((day) {
                          final period = periods.firstWhere(
                            (p) => p.day == day && p.period == periodNumber,
                            orElse: () => SchedulePeriod(
                              day: day,
                              period: periodNumber,
                              subject: '',
                              isEmpty: true,
                            ),
                          );

                          return _buildPeriodCell(classInfo, period);
                        }),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildPeriodCell(ClassInfo classInfo, SchedulePeriod period) {
    final periodKey =
        '${classInfo.key}_${period.day.toString().split('.').last}_${period.period}';
    final conflicts = _conflictsByPeriod[periodKey] ?? [];
    final hasConflict = conflicts.isNotEmpty;

    return GestureDetector(
      onTap: () => _showPeriodDialog(classInfo, period),
      child: Container(
        height: 60,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: period.isEmpty
              ? Colors.grey[50]
              : hasConflict
                  ? Colors.red[50]
                  : AppTheme.primaryColor.withOpacity(0.1),
          border: hasConflict ? Border.all(color: Colors.red, width: 2) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!period.isEmpty) ...[
              Text(
                period.subject,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: hasConflict ? Colors.red : AppTheme.primaryColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (hasConflict) ...[
                const SizedBox(height: 2),
                const Icon(
                  Icons.warning,
                  size: 12,
                  color: Colors.red,
                ),
              ],
            ] else ...[
              Icon(
                Icons.add,
                size: 16,
                color: Colors.grey[400],
              ),
              Text(
                'فارغة',
                style: TextStyle(
                  fontSize: 8,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
              child: const Text('السابق'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveAndComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('حفظ وإنهاء'),
            ),
          ),
        ],
      ),
    );
  }

  void _showPeriodDialog(ClassInfo classInfo, SchedulePeriod period) {
    showDialog(
      context: context,
      builder: (context) => _PeriodEditDialog(
        classInfo: classInfo,
        period: period,
        availableSubjects: widget.setup.subjects,
        onSave: (newPeriod) => _updatePeriod(classInfo, newPeriod),
        onDelete: () => _deletePeriod(classInfo, period),
      ),
    );
  }

  void _updatePeriod(ClassInfo classInfo, SchedulePeriod newPeriod) {
    setState(() {
      final periods = _schedulesByClass[classInfo.key]!;
      final index = periods.indexWhere(
        (p) => p.day == newPeriod.day && p.period == newPeriod.period,
      );

      if (index != -1) {
        periods[index] = newPeriod;
      }
    });

    // التحقق من التعارض
    _checkConflicts(classInfo, newPeriod);
  }

  void _deletePeriod(ClassInfo classInfo, SchedulePeriod period) {
    setState(() {
      final periods = _schedulesByClass[classInfo.key]!;
      final index = periods.indexWhere(
        (p) => p.day == period.day && p.period == period.period,
      );

      if (index != -1) {
        periods[index] = SchedulePeriod(
          day: period.day,
          period: period.period,
          subject: '',
          isEmpty: true,
        );
      }
    });
  }

  Future<void> _checkConflicts(
      ClassInfo classInfo, SchedulePeriod period) async {
    if (period.isEmpty) return;

    try {
      final schedule = TeacherScheduleModel(
        id: '',
        teacherId: widget.setup.teacherId,
        teacherName: widget.setup.teacherName,
        educationLevel: classInfo.educationLevel,
        grade: classInfo.grade,
        section: classInfo.section,
        periods: _schedulesByClass[classInfo.key]!,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final conflicts = await _setupService.checkScheduleConflicts(schedule);

      setState(() {
        final periodKey =
            '${classInfo.key}_${period.day.toString().split('.').last}_${period.period}';
        _conflictsByPeriod[periodKey] = conflicts
            .where(
              (c) => c.day == period.day && c.period == period.period,
            )
            .toList();
      });
    } catch (e) {
      AppLogger.error('خطأ في التحقق من التعارض: $e');
    }
  }

  Future<void> _saveAndComplete() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = context.read<AuthProvider>().currentUser;
      if (user == null) return;

      // حفظ إعدادات المعلم
      await _setupService.saveTeacherSetup(widget.setup);

      // حفظ مواضيع الدروس
      for (final lessonTopic in widget.lessonTopics) {
        await _setupService.saveLessonTopics(lessonTopic);
      }

      // حفظ الجداول الدراسية
      for (final classInfo in widget.setup.allClasses) {
        final periods = _schedulesByClass[classInfo.key]!;
        final schedule = TeacherScheduleModel(
          id: '',
          teacherId: widget.setup.teacherId,
          teacherName: widget.setup.teacherName,
          educationLevel: classInfo.educationLevel,
          grade: classInfo.grade,
          section: classInfo.section,
          periods: periods,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _setupService.saveSchedule(schedule);
      }

      // تحديث حالة إكمال الإعداد
      await _setupService.markSetupComplete(widget.setup.teacherId);

      // العودة للوحة التحكم
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const TeacherDashboard()),
          (route) => false,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إكمال إعداد الملف التعليمي بنجاح!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      AppLogger.error('خطأ في حفظ الإعداد: $e');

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
}

// حوار تعديل الحصة
class _PeriodEditDialog extends StatefulWidget {
  final ClassInfo classInfo;
  final SchedulePeriod period;
  final List<String> availableSubjects;
  final Function(SchedulePeriod) onSave;
  final VoidCallback onDelete;

  const _PeriodEditDialog({
    required this.classInfo,
    required this.period,
    required this.availableSubjects,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<_PeriodEditDialog> createState() => _PeriodEditDialogState();
}

class _PeriodEditDialogState extends State<_PeriodEditDialog> {
  String? _selectedSubject;

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.period.isEmpty ? null : widget.period.subject;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        '${widget.period.day.arabicName} - الحصة ${widget.period.period}',
        style: const TextStyle(fontSize: 16),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.classInfo.displayName,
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
        if (!widget.period.isEmpty)
          TextButton(
            onPressed: () {
              widget.onDelete();
              Navigator.of(context).pop();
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
              day: widget.period.day,
              period: widget.period.period,
              subject: _selectedSubject ?? '',
              isEmpty: _selectedSubject == null || _selectedSubject!.isEmpty,
            );

            widget.onSave(newPeriod);
            Navigator.of(context).pop();
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
