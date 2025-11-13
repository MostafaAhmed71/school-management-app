import 'package:flutter/material.dart';
import '../../models/aggregated_homework_model.dart';
import '../../services/professional_homework_export_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

/// شاشة معاينة قوالب الواجبات المجمعة
class HomeworkTemplatePreview extends StatelessWidget {
  final List<AggregatedHomework> templates;
  final VoidCallback onRefresh;
  final Function(AggregatedHomework)? onExportSingle;

  const HomeworkTemplatePreview({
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
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'لا توجد قوالب واجبات متاحة',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'تأكد من وجود واجبات للتاريخ المحدد',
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
                    onPressed: templates.any((t) => t.hasHomeworks)
                        ? () => _exportAllTemplates(context, templates)
                        : null,
                    icon: const Icon(Icons.file_download),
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
                return _HomeworkTemplateCard(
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
    AggregatedHomework template,
  ) async {
    try {
      if (!template.hasHomeworks) {
        Helpers.showErrorSnackBar(
            context, 'لا توجد واجبات في هذا القالب للتصدير');
        return;
      }

      Helpers.showLoadingDialog(context,
          'جاري تصدير قالب ${template.displayName} بالتنسيق الاحترافي...');

      // تصدير جميع واجبات الفصل في قالب احترافي واحد باستخدام الخدمة المحددة
      await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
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
    AggregatedHomework template,
  ) {
    if (!template.hasHomeworks) {
      Helpers.showErrorSnackBar(
          context, 'لا توجد واجبات في هذا القالب للمعاينة');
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
                  const Icon(Icons.assignment, color: Colors.blue),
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
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'عدد الواجبات: ${template.homeworks.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'التاريخ: ${Helpers.formatDate(template.aggregationDate)}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // قائمة الواجبات
              Expanded(
                child: ListView.builder(
                  itemCount: template.homeworks.length,
                  itemBuilder: (context, index) {
                    final homework = template.homeworks[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(homework.subject),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('المعلم: ${homework.teacherName}'),
                            Text('الموضوع: ${homework.lessonTopic}'),
                            Text(homework.pageNumber != null
                                ? 'الصفحة: ${homework.pageNumber}'
                                : 'الصفحة: غير محدد'),
                            Text(
                              'الواجب: ${homework.homeworkText}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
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

  /// تصدير جميع القوالب
  Future<void> _exportAllTemplates(
    BuildContext context,
    List<AggregatedHomework> templates,
  ) async {
    try {
      final templatesWithData = templates.where((t) => t.hasHomeworks).toList();
      if (templatesWithData.isEmpty) {
        Helpers.showErrorSnackBar(
            context, 'لا توجد قوالب تحتوي على واجبات للتصدير');
        return;
      }

      Helpers.showLoadingDialog(context, 'جاري تصدير جميع القوالب...');

      for (final template in templatesWithData) {
        if (onExportSingle != null) {
          await onExportSingle!(template);
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (context.mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير ${templatesWithData.length} قالب بنجاح',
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
    List<AggregatedHomework> templates,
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
                    'معاينة جميع قوالب الواجبات',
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
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(template.displayName),
                        subtitle: Text('${template.homeworks.length} واجب'),
                        trailing: IconButton(
                          icon: const Icon(Icons.visibility),
                          onPressed: () => _previewTemplate(context, template),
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

/// بطاقة قالب الواجبات
class _HomeworkTemplateCard extends StatelessWidget {
  final AggregatedHomework template;
  final VoidCallback onExport;
  final VoidCallback onPreview;
  final Function(AggregatedHomework)? onExportSingle;

  const _HomeworkTemplateCard({
    required this.template,
    required this.onExport,
    required this.onPreview,
    this.onExportSingle,
  });

  @override
  Widget build(BuildContext context) {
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
                    Icons.assignment,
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
                        'عدد الواجبات: ${template.homeworks.length}',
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
                        backgroundColor: Colors.blue.withValues(alpha: 0.1),
                        foregroundColor: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // زر التصدير المحسن
                    if (onExportSingle != null && template.hasHomeworks)
                      IconButton(
                        icon: const Icon(Icons.file_download),
                        onPressed: () => onExportSingle!(template),
                        tooltip: 'تصدير محسن',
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

            // معلومات الواجبات
            if (template.homeworks.isNotEmpty) ...[
              const Text(
                'المواد:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _getUniqueSubjects(template.homeworks)
                    .map((subject) => Chip(
                          label: Text(subject),
                          backgroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.1),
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
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    Helpers.formatDate(template.aggregationDate),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.person, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${_getUniqueTeachers(template.homeworks).length} معلم',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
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

  List<String> _getUniqueSubjects(List<dynamic> homeworks) {
    return homeworks.map((hw) => hw.subject as String).toSet().toList();
  }

  List<String> _getUniqueTeachers(List<dynamic> homeworks) {
    return homeworks.map((hw) => hw.teacherName as String).toSet().toList();
  }
}
