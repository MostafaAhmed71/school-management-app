import 'dart:convert';
import 'dart:html' as html;
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import 'app_logger.dart';

class SimpleExportHelper {
  // Export homeworks as JSON file
  static void exportHomeworksAsJson(List<HomeworkModel> homeworks) {
    try {
      // Convert homeworks to JSON
      final jsonData = homeworks
          .map((homework) => {
                'id': homework.id,
                'teacherName': homework.teacherName,
                'educationLevel': homework.educationLevelArabic,
                'grade': homework.grade,
                'sections': homework.sections.join(', '),
                'subject': homework.subject,
                'lessonTopic': homework.lessonTopic,
                'pageNumber': homework.pageNumber,
                'homeworkText': homework.homeworkText,
              })
          .toList();

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);

      // Create and download file
      final bytes = utf8.encode(jsonString);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrl(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download',
            'homeworks_${DateTime.now().millisecondsSinceEpoch}.json')
        ..click();

      html.Url.revokeObjectUrl(url);

      AppLogger.debug('تم تصدير ${homeworks.length} واجب كملف JSON');
    } catch (e) {
      AppLogger.debug('خطأ في تصدير الواجبات: $e');
      throw Exception('خطأ في تصدير الواجبات: $e');
    }
  }

  // Export weekly plans as JSON file
  static void exportWeeklyPlansAsJson(List<WeeklyPlanModel> plans) {
    try {
      // Convert plans to JSON
      final jsonData = plans
          .map((plan) => {
                'id': plan.id,
                'teacherName': plan.teacherName,
                'educationLevel': plan.educationLevelArabic,
                'grade': plan.grade,
                'section': plan.section,
                'weekNumber': plan.weekNumber,
                'entries': plan.entries
                    .map((entry) => {
                          'day': entry.dayArabic,
                          'period': entry.period,
                          'subject': entry.subject,
                          'lessonTopic': entry.lessonTopic,
                        })
                    .toList(),
              })
          .toList();

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);

      // Create and download file
      final bytes = utf8.encode(jsonString);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrl(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download',
            'weekly_plans_${DateTime.now().millisecondsSinceEpoch}.json')
        ..click();

      html.Url.revokeObjectUrl(url);

      AppLogger.debug('تم تصدير ${plans.length} خطة أسبوعية كملف JSON');
    } catch (e) {
      AppLogger.debug('خطأ في تصدير الخطط الأسبوعية: $e');
      throw Exception('خطأ في تصدير الخطط الأسبوعية: $e');
    }
  }

  // Export homeworks as CSV file
  static void exportHomeworksAsCsv(List<HomeworkModel> homeworks) {
    try {
      // Create CSV content
      final csvLines = <String>[];

      // Header
      csvLines.add(
          'المعلم,المرحلة,الصف,الفصول,المادة,موضوع الدرس,رقم الصفحة,نص الواجب,التاريخ');

      // Data rows
      for (final homework in homeworks) {
        final row = [
          homework.teacherName,
          homework.educationLevelArabic,
          homework.grade.toString(),
          homework.sections.join(' - '),
          homework.subject,
          homework.lessonTopic,
          homework.pageNumber.toString(),
          homework.homeworkText,
          '${homework.date.day}/${homework.date.month}/${homework.date.year}',
        ].map((field) => '"${field.replaceAll('"', '""')}"').join(',');

        csvLines.add(row);
      }

      final csvContent = csvLines.join('\n');

      // Create and download file
      final bytes =
          utf8.encode('\uFEFF$csvContent'); // Add BOM for Arabic support
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrl(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download',
            'homeworks_${DateTime.now().millisecondsSinceEpoch}.csv')
        ..click();

      html.Url.revokeObjectUrl(url);

      AppLogger.debug('تم تصدير ${homeworks.length} واجب كملف CSV');
    } catch (e) {
      AppLogger.debug('خطأ في تصدير الواجبات: $e');
      throw Exception('خطأ في تصدير الواجبات: $e');
    }
  }
}
