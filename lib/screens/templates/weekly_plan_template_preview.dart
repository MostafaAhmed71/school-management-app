import 'package:flutter/material.dart';
import '../../models/aggregated_weekly_plan_model.dart';
import '../../services/professional_weekly_plan_export_service.dart';
import '../../models/weekly_plan_model.dart';
import '../../widgets/template_preview_widget.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

/// شاشة معاينة قوالب الخطط الأسبوعية المجمعة
class WeeklyPlanTemplatePreview extends StatelessWidget {
  final List<AggregatedWeeklyPlan> templates;
  final VoidCallback onRefresh;
  final Function(AggregatedWeeklyPlan)? onExportSingle;

  const WeeklyPlanTemplatePreview({
    super.key,
    required this.templates,
    required this.onRefresh,
    this.onExportSingle,
  });

  @override
  Widget build(BuildContext context) {
    if (templates.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_chart_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'لا توجد قوالب خطط أسبوعية متاحة',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'تأكد من وجود خطط للأسبوع المحدد',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: Column(
        children: [
          // أزرار التحكم العلوية
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: templates.isNotEmpty
                        ? () => _exportAllTemplates(context, templates)
                        : null,
                    icon: const Icon(Icons.table_chart),
                    label: const Text('تصدير الكل'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: templates.isNotEmpty
                        ? () => _previewAllTemplates(context, templates)
                        : null,
                    icon: const Icon(Icons.visibility),
                    label: const Text('معاينة الكل'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // قائمة القوالب
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: templates.length,
              itemBuilder: (context, index) {
                final template = templates[index];
                return _WeeklyPlanTemplateCard(
                  template: template,
                  onExportSingle: onExportSingle,
                  onExport: () => _exportTemplate(context, template),
                  onPreview: () => _previewTemplate(context, template),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportTemplate(
    BuildContext context,
    AggregatedWeeklyPlan template,
  ) async {
    try {
      Helpers.showLoadingDialog(context,
          'جاري تصدير قالب ${template.displayName} بالتنسيق الاحترافي...');

      // تصدير الجدول المجمع للفصل باستخدام الخدمة الاحترافية
      await ProfessionalWeeklyPlanExportService.exportWeeklyPlanProfessionally(
        template,
      );

      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير قالب ${template.displayName} الاحترافي بنجاح',
        );
      }
    } catch (e) {
      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير القالب الاحترافي: $e');
      }
    }
  }

  void _previewTemplate(
    BuildContext context,
    AggregatedWeeklyPlan template,
  ) {
    final totalEntries = template.schedule.values
        .fold<int>(0, (sum, daySchedule) => sum + daySchedule.length);

    if (totalEntries == 0) {
      Helpers.showErrorSnackBar(context, 'لا توجد حصص في هذه الخطة للمعاينة');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // العنوان
              Row(
                children: [
                  const Icon(Icons.table_chart, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'معاينة: ${template.displayName}',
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

              // معلومات القالب
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'عدد الحصص: $totalEntries',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'رقم الأسبوع: ${template.weekNumber}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'عدد الخطط المصدرية: ${template.sourcePlans.length}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // جدول الحصص
              Expanded(
                child: SingleChildScrollView(
                  child: Table(
                    border: TableBorder.all(color: Colors.grey),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1),
                      2: FlexColumnWidth(2),
                      3: FlexColumnWidth(3),
                    },
                    children: [
                      // رأس الجدول
                      const TableRow(
                        decoration: BoxDecoration(color: Colors.blue),
                        children: [
                          TableCell(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text('اليوم',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text('الحصة',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text('المادة',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text('موضوع الدرس',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center),
                            ),
                          ),
                        ],
                      ),

                      // بيانات الجدول
                      ...WeekDay.values.expand((day) {
                        final daySchedule = template.schedule[day] ?? {};
                        final dayName = _getDayName(day);

                        return List.generate(6, (periodIndex) {
                          final period = periodIndex + 1;
                          final entry = daySchedule[period];

                          return TableRow(
                            children: [
                              TableCell(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    period == 1 ? dayName : '',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    _getPeriodArabic(period),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    entry?.subject ?? '',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    entry?.lessonTopic ?? '',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          );
                        });
                      }),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // أزرار الإجراءات
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      label: const Text('إغلاق'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _exportTemplate(context, template);
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('تصدير'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDayName(WeekDay day) {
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

  String _getPeriodArabic(int period) {
    switch (period) {
      case 1:
        return 'الأولى';
      case 2:
        return 'الثانية';
      case 3:
        return 'الثالثة';
      case 4:
        return 'الرابعة';
      case 5:
        return 'الخامسة';
      case 6:
        return 'السادسة';
      default:
        return '$period';
    }
  }

  /// تصدير جميع القوالب
  Future<void> _exportAllTemplates(
    BuildContext context,
    List<AggregatedWeeklyPlan> templates,
  ) async {
    try {
      if (templates.isEmpty) {
        Helpers.showErrorSnackBar(context, 'لا توجد قوالب للتصدير');
        return;
      }

      Helpers.showLoadingDialog(context, 'جاري تصدير جميع القوالب...');

      for (final template in templates) {
        if (onExportSingle != null) {
          await onExportSingle!(template);
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير ${templates.length} قالب بنجاح',
        );
      }
    } catch (e) {
      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير القوالب: $e');
      }
    }
  }

  /// معاينة جميع القوالب
  void _previewAllTemplates(
    BuildContext context,
    List<AggregatedWeeklyPlan> templates,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    'معاينة جميع قوالب الخطط الأسبوعية',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: templates.length,
                  itemBuilder: (context, index) {
                    final template = templates[index];
                    final totalEntries = template.schedule.values.fold<int>(
                        0, (sum, daySchedule) => sum + daySchedule.length);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(template.displayName),
                        subtitle: Text(
                            '$totalEntries حصة - الأسبوع ${template.weekNumber}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.visibility),
                          onPressed: () {
                            Navigator.of(context).pop(); // إغلاق dialog الحالي
                            _previewTemplate(context, template);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// بطاقة قالب الخطة الأسبوعية
class _WeeklyPlanTemplateCard extends StatelessWidget {
  final AggregatedWeeklyPlan template;
  final VoidCallback onExport;
  final VoidCallback onPreview;
  final Function(AggregatedWeeklyPlan)? onExportSingle;

  const _WeeklyPlanTemplateCard({
    required this.template,
    required this.onExport,
    required this.onPreview,
    this.onExportSingle,
  });

  @override
  Widget build(BuildContext context) {
    final conflicts = template.getConflicts();
    final totalEntries = template.schedule.values
        .fold<int>(0, (sum, daySchedule) => sum + daySchedule.length);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس البطاقة
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.table_chart,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.displayName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'عدد الحصص: $totalEntries',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // زر المعاينة
                    IconButton(
                      icon: const Icon(Icons.visibility),
                      onPressed: onPreview,
                      tooltip: 'معاينة',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.blue.withOpacity(0.1),
                        foregroundColor: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // زر التصدير المحسن
                    if (onExportSingle != null)
                      IconButton(
                        icon: const Icon(Icons.table_chart),
                        onPressed: () => onExportSingle!(template),
                        tooltip: 'تصدير جدول محسن',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.green.withValues(alpha: 0.1),
                          foregroundColor: Colors.green,
                        ),
                      ),
                    const SizedBox(width: 8),
                    // قائمة خيارات إضافية
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'export_old':
                            onExport();
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'export_old',
                          child: Row(
                            children: [
                              Icon(Icons.download),
                              SizedBox(width: 8),
                              Text('تصدير (قديم)'),
                            ],
                          ),
                        ),
                      ],
                      child: const Icon(Icons.more_vert),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // معلومات الخطة
            if (totalEntries > 0) ...[
              const Text(
                'المواد:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _getUniqueSubjects(template.schedule)
                    .map((subject) => Chip(
                          label: Text(subject),
                          backgroundColor:
                              AppTheme.primaryColor.withOpacity(0.1),
                          labelStyle: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontSize: 12,
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),

              // معلومات إضافية
              Row(
                children: [
                  Icon(Icons.source, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${template.sourcePlans.length} خطة مصدرية',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  if (conflicts.isNotEmpty) ...[
                    const SizedBox(width: 16),
                    Icon(Icons.warning, size: 16, color: Colors.orange[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${conflicts.length} تعارض',
                      style: TextStyle(color: Colors.orange[600], fontSize: 12),
                    ),
                  ],
                ],
              ),
            ],

            const SizedBox(height: 16),

            // أزرار الإجراءات
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPreview,
                    icon: const Icon(Icons.visibility),
                    label: const Text('معاينة'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onExport,
                    icon: const Icon(Icons.download),
                    label: const Text('تصدير'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getUniqueSubjects(
      Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule) {
    final Set<String> subjects = {};
    for (final daySchedule in schedule.values) {
      for (final entry in daySchedule.values) {
        subjects.add(entry.subject);
      }
    }
    return subjects.toList();
  }

  /// تصدير جميع القوالب
  Future<void> _exportAllTemplates(
    BuildContext context,
    List<AggregatedWeeklyPlan> templates,
  ) async {
    try {
      if (templates.isEmpty) {
        Helpers.showErrorSnackBar(context, 'لا توجد قوالب للتصدير');
        return;
      }

      Helpers.showLoadingDialog(context, 'جاري تصدير جميع القوالب...');

      for (final template in templates) {
        if (onExportSingle != null) {
          await onExportSingle!(template);
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير ${templates.length} قالب بنجاح',
        );
      }
    } catch (e) {
      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير القوالب: $e');
      }
    }
  }

  /// معاينة جميع القوالب
  void _previewAllTemplates(
    BuildContext context,
    List<AggregatedWeeklyPlan> templates,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    'معاينة جميع قوالب الخطط الأسبوعية',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: templates.length,
                  itemBuilder: (listContext, index) {
                    final template = templates[index];
                    final totalEntries = template.schedule.values.fold<int>(
                        0, (sum, daySchedule) => sum + daySchedule.length);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(template.displayName),
                        subtitle: Text(
                            '$totalEntries حصة - الأسبوع ${template.weekNumber}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.visibility),
                          onPressed: () {
                            Navigator.of(dialogContext)
                                .pop(); // إغلاق dialog الحالي
                            // عرض معاينة القالب مباشرة
                            showDialog(
                              context: context,
                              builder: (context) => TemplatePreviewWidget(
                                weeklyPlan: template.sourcePlans.first,
                                title: template.displayName,
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
