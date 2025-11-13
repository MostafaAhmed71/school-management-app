import 'dart:convert';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/aggregated_homework_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import 'improved_template_export_service.dart';

/// خدمة تصدير محسنة - wrapper للخدمة المحسنة
class EnhancedTemplateExportService {
  /// تصدير الواجبات المجمعة مع القالب
  static Future<void> exportAggregatedHomeworkTemplate(
    AggregatedHomework aggregatedHomework,
  ) async {
    return ImprovedTemplateExportService.exportAggregatedHomeworksWithSplit(
      aggregatedHomework,
    );
  }

  /// تصدير الخطط الأسبوعية المجمعة مع القالب
  static Future<void> exportAggregatedWeeklyPlanTemplate(
    AggregatedWeeklyPlan aggregatedWeeklyPlan,
  ) async {
    return ImprovedTemplateExportService.exportAggregatedWeeklyPlanAsTable(
      aggregatedWeeklyPlan,
    );
  }

  /// تصدير واجب واحد مع القالب
  static Future<void> exportHomeworkWithTemplate(
    HomeworkModel homework,
  ) async {
    // تحويل الواجب الواحد إلى مجموعة مجمعة
    final classKey =
        '${homework.educationLevel.name}_${homework.grade}_${homework.sections.first}';
    final aggregated = AggregatedHomework(
      classKey: classKey,
      educationLevel: homework.educationLevel,
      grade: homework.grade,
      section: homework.sections.first,
      homeworks: [homework],
      aggregationDate: DateTime.now(),
    );

    return exportAggregatedHomeworkTemplate(aggregated);
  }

  /// تصدير خطة أسبوعية واحدة مع القالب
  static Future<void> exportWeeklyPlanWithTemplate(
    WeeklyPlanModel weeklyPlan,
  ) async {
    // تحويل الخطة الواحدة إلى مجموعة مجمعة
    final classKey =
        '${weeklyPlan.educationLevel.name}_${weeklyPlan.grade}_${weeklyPlan.section}';

    // إنشاء جدول من entries الخطة
    final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule = {};
    for (final entry in weeklyPlan.entries) {
      if (!schedule.containsKey(entry.day)) {
        schedule[entry.day] = {};
      }
      schedule[entry.day]![entry.period] = entry;
    }

    final aggregated = AggregatedWeeklyPlan(
      classKey: classKey,
      educationLevel: weeklyPlan.educationLevel,
      grade: weeklyPlan.grade,
      section: weeklyPlan.section,
      weekNumber: weeklyPlan.weekNumber,
      schedule: schedule,
      sourcePlans: [weeklyPlan],
      aggregationDate: DateTime.now(),
    );

    return exportAggregatedWeeklyPlanTemplate(aggregated);
  }

  /// إنشاء معاينة للواجب
  static Future<String> createHomeworkPreview(
    HomeworkModel homework,
  ) async {
    // إنشاء معاينة بسيطة للواجب
    // يمكن تطوير هذا لاحقاً لإنشاء صورة فعلية
    return 'data:text/plain;base64,${_encodeBase64('معاينة الواجب: ${homework.subject}')}';
  }

  /// إنشاء معاينة للخطة الأسبوعية
  static Future<String> createWeeklyPlanPreview(
    WeeklyPlanModel weeklyPlan,
  ) async {
    // إنشاء معاينة بسيطة للخطة الأسبوعية
    // يمكن تطوير هذا لاحقاً لإنشاء صورة فعلية
    return 'data:text/plain;base64,${_encodeBase64('معاينة الخطة الأسبوعية: الأسبوع ${weeklyPlan.weekNumber}')}';
  }

  /// تشفير النص إلى Base64 مع دعم النصوص العربية
  static String _encodeBase64(String text) {
    try {
      // استخدام utf8.encode لضمان التعامل الصحيح مع النصوص العربية
      final bytes = utf8.encode(text);
      return base64.encode(bytes);
    } catch (e) {
      // في حالة فشل التشفير، إرجاع نص بديل
      return base64.encode(utf8.encode('Preview not available'));
    }
  }
}
