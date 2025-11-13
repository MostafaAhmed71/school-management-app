import 'package:flutter/material.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/aggregated_homework_model.dart';
import '../models/aggregated_weekly_plan_model.dart';

import '../services/professional_homework_export_service.dart';
import '../services/professional_weekly_plan_export_service.dart';
import '../utils/app_theme.dart';

/// Widget لمعاينة القوالب مع البيانات الفعلية
class TemplatePreviewWidget extends StatefulWidget {
  final HomeworkModel? homework;
  final WeeklyPlanModel? weeklyPlan;
  final String title;

  const TemplatePreviewWidget({
    super.key,
    this.homework,
    this.weeklyPlan,
    required this.title,
  }) : assert(homework != null || weeklyPlan != null,
            'يجب تمرير إما homework أو weeklyPlan');

  @override
  State<TemplatePreviewWidget> createState() => _TemplatePreviewWidgetState();
}

class _TemplatePreviewWidgetState extends State<TemplatePreviewWidget> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generatePreview();
  }

  Future<void> _generatePreview() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // بدلاً من إنشاء صورة معاينة، نعرض معاينة نصية مبسطة
      await Future.delayed(const Duration(milliseconds: 500)); // محاكاة تحميل

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'خطأ في إنشاء المعاينة: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // رأس الحوار
            Row(
              children: [
                Expanded(
                  child: Text(
                    'معاينة ${widget.title}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const Divider(),

            // محتوى المعاينة
            Expanded(
              child: _buildPreviewContent(),
            ),

            const SizedBox(height: 16),

            // أزرار الحوار
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _generatePreview,
                    icon: const Icon(Icons.refresh),
                    label: const Text('تحديث المعاينة'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _exportTemplate,
                    icon: const Icon(Icons.download),
                    label: const Text('تصدير'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('جاري إعداد المعاينة...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _generatePreview,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    // عرض معاينة نصية بسيطة
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.shade50,
      ),
      child: Column(
        children: [
          Icon(
            widget.homework != null ? Icons.assignment : Icons.table_chart,
            size: 64,
            color: Colors.blue,
          ),
          const SizedBox(height: 16),
          Text(
            widget.homework != null
                ? 'معاينة الواجب'
                : 'معاينة الخطة الأسبوعية',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (widget.homework != null) ...[
            _buildHomeworkInfo(),
          ] else if (widget.weeklyPlan != null) ...[
            _buildWeeklyPlanInfo(),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.info, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'استخدم زر "تصدير" للحصول على القالب النهائي بالتنسيق الاحترافي',
                    style: TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeworkInfo() {
    if (widget.homework == null) return const SizedBox();

    final homework = widget.homework!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow('المادة', homework.subject),
        _buildInfoRow('موضوع الدرس', homework.lessonTopic),
        _buildInfoRow('رقم الصفحة', homework.pageNumber.toString()),
        _buildInfoRow('المعلم', homework.teacherName),
        _buildInfoRow('التاريخ', homework.formattedDate),
      ],
    );
  }

  Widget _buildWeeklyPlanInfo() {
    if (widget.weeklyPlan == null) return const SizedBox();

    final plan = widget.weeklyPlan!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow('المرحلة', plan.educationLevelArabic),
        _buildInfoRow('الصف والفصل', '${plan.grade} ${plan.section}'),
        _buildInfoRow('رقم الأسبوع', plan.weekNumber.toString()),
        _buildInfoRow('عدد الحصص', plan.entries.length.toString()),
        _buildInfoRow('المعلم', plan.teacherName),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportTemplate() async {
    try {
      if (widget.homework != null) {
        // تحويل الواجب الواحد إلى AggregatedHomework للتصدير الاحترافي
        final aggregated = AggregatedHomework(
          classKey:
              '${widget.homework!.educationLevelArabic}_${widget.homework!.grade}_${widget.homework!.sectionsText}',
          educationLevel: widget.homework!.educationLevel,
          grade: widget.homework!.grade,
          section: widget.homework!.sectionsText,
          aggregationDate: widget.homework!.date,
          homeworks: [widget.homework!],
        );

        await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
            aggregated);
      } else if (widget.weeklyPlan != null) {
        // تحويل الخطة الواحدة إلى AggregatedWeeklyPlan للتصدير الاحترافي
        final classKey =
            '${widget.weeklyPlan!.educationLevelArabic}_${widget.weeklyPlan!.grade}_${widget.weeklyPlan!.section}';

        final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule = {};
        for (final entry in widget.weeklyPlan!.entries) {
          if (!schedule.containsKey(entry.day)) {
            schedule[entry.day] = {};
          }
          schedule[entry.day]![entry.period] = entry;
        }

        final aggregated = AggregatedWeeklyPlan(
          classKey: classKey,
          educationLevel: widget.weeklyPlan!.educationLevel,
          grade: widget.weeklyPlan!.grade,
          section: widget.weeklyPlan!.section,
          weekNumber: widget.weeklyPlan!.weekNumber,
          schedule: schedule,
          sourcePlans: [widget.weeklyPlan!],
          aggregationDate: DateTime.now(),
        );

        await ProfessionalWeeklyPlanExportService
            .exportWeeklyPlanProfessionally(aggregated);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تصدير القالب الاحترافي بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تصدير القالب الاحترافي: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// حوار معاينة متعدد الواجبات
class MultiHomeworkTemplatePreview extends StatefulWidget {
  final List<HomeworkModel> homeworks;
  final String title;

  const MultiHomeworkTemplatePreview({
    super.key,
    required this.homeworks,
    required this.title,
  });

  @override
  State<MultiHomeworkTemplatePreview> createState() =>
      _MultiHomeworkTemplatePreviewState();
}

class _MultiHomeworkTemplatePreviewState
    extends State<MultiHomeworkTemplatePreview> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.homeworks.isEmpty) {
      return const Dialog(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info, size: 48, color: Colors.blue),
              SizedBox(height: 16),
              Text('لا توجد واجبات للمعاينة'),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: null,
                child: Text('إغلاق'),
              ),
            ],
          ),
        ),
      );
    }

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // رأس الحوار مع التنقل
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.title} (${_currentIndex + 1} من ${widget.homeworks.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (widget.homeworks.length > 1) ...[
                  IconButton(
                    onPressed: _currentIndex > 0 ? _previousHomework : null,
                    icon: const Icon(Icons.arrow_back_ios),
                  ),
                  IconButton(
                    onPressed: _currentIndex < widget.homeworks.length - 1
                        ? _nextHomework
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios),
                  ),
                ],
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const Divider(),

            // معاينة الواجب الحالي
            Expanded(
              child: TemplatePreviewWidget(
                homework: widget.homeworks[_currentIndex],
                title: 'الواجب ${_currentIndex + 1}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _previousHomework() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _nextHomework() {
    if (_currentIndex < widget.homeworks.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }
}
