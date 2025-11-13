import 'package:share_plus/share_plus.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/aggregated_homework_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import '../utils/helpers.dart';
import 'professional_homework_export_service.dart';
import 'weekly_plan_image_export.dart';
import 'professional_weekly_plan_export_service.dart';

class ExportService {
  static ExportService? _instance;
  static ExportService get instance => _instance ??= ExportService._();

  ExportService._();

  // Export homework templates using actual template images
  Future<List<String>> exportHomeworkTemplates(
    List<HomeworkModel> homeworks, {
    bool saveToGallery = true,
    bool shareFiles = false,
  }) async {
    try {
      final exportedFiles = <String>[];

      // Group homeworks by grade and section for templates
      final groupedHomeworks = _groupHomeworksForTemplates(homeworks);

      for (final entry in groupedHomeworks.entries) {
        final templateKey = entry.key;
        final templateHomeworks =
            entry.value.take(6).toList(); // حد أقصى 6 واجبات

        if (templateHomeworks.isNotEmpty) {
          // تحويل إلى AggregatedHomework واستخدام ProfessionalHomeworkExportService
          final aggregatedHomework = AggregatedHomework(
            classKey: templateKey,
            educationLevel: templateHomeworks.first.educationLevel,
            grade: templateHomeworks.first.grade,
            section: templateHomeworks.first.sectionsText,
            aggregationDate: templateHomeworks.first.date,
            homeworks: templateHomeworks,
          );

          await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
            aggregatedHomework,
          );

          exportedFiles.add('homework_$templateKey.png');

          // تأخير قصير بين التصديرات
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      // Share files if requested
      if (shareFiles && exportedFiles.isNotEmpty) {
        await _shareFiles(exportedFiles);
      }

      return exportedFiles;
    } catch (e) {
      throw Exception('خطأ في تصدير قوالب الواجبات: $e');
    }
  }

  // Export weekly plan using web weekly plan export service
  Future<String> exportWeeklyPlan(
    WeeklyPlanModel plan, {
    bool saveToGallery = true,
    bool shareFile = false,
  }) async {
    try {
      // استخدام خدمة تصدير الخطط الأسبوعية للويب
      await WeeklyPlanImageExport.saveAndShareWeeklyPlan(
        weeklyPlans: [plan],
        schoolName: 'المدرسة',
        academicYear: '${DateTime.now().year}',
        teacherName: plan.teacherName,
        subject: '',
        grade: plan.grade,
        section: plan.section,
        week: plan.weekNumber,
      );

      final filename = 'weekly_plan_${plan.id}.png';
      return filename;
    } catch (e) {
      throw Exception('خطأ في تصدير الخطة الأسبوعية: $e');
    }
  }

  // Export aggregated weekly plan using professional service
  Future<String> exportAggregatedWeeklyPlan(
    AggregatedWeeklyPlan aggregatedPlan, {
    bool saveToGallery = true,
    bool shareFile = false,
  }) async {
    try {
      // استخدام الخدمة الاحترافية الجديدة
      await ProfessionalWeeklyPlanExportService.exportWeeklyPlanProfessionally(
        aggregatedPlan,
      );

      final filename =
          'weekly_plan_professional_${aggregatedPlan.classKey}_week_${aggregatedPlan.weekNumber}.png';
      return filename;
    } catch (e) {
      throw Exception('خطأ في تصدير الخطة الأسبوعية الاحترافية: $e');
    }
  }

  // Group homeworks for template creation
  Map<String, List<HomeworkModel>> _groupHomeworksForTemplates(
    List<HomeworkModel> homeworks,
  ) {
    final grouped = <String, List<HomeworkModel>>{};

    for (final homework in homeworks) {
      for (final section in homework.sections) {
        final key =
            '${homework.educationLevelArabic}_${homework.grade}$section';

        if (!grouped.containsKey(key)) {
          grouped[key] = [];
        }

        grouped[key]!.add(homework);
      }
    }

    return grouped;
  }

  // Share files
  Future<void> _shareFiles(List<String> filePaths) async {
    try {
      final xFiles = filePaths.map((path) => XFile(path)).toList();
      await Share.shareXFiles(
        xFiles,
        text: 'تم تصدير الملفات من تطبيق إدارة الواجبات والخطة الأسبوعية',
      );
    } catch (e) {
      throw Exception('خطأ في مشاركة الملفات: $e');
    }
  }

  // Export single homework as template
  Future<void> exportSingleHomework(HomeworkModel homework) async {
    try {
      // تحويل الواجب الواحد إلى AggregatedHomework
      final aggregatedHomework = AggregatedHomework(
        classKey:
            '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)}_${homework.sectionsText}',
        educationLevel: homework.educationLevel,
        grade: homework.grade,
        section: homework.sectionsText,
        aggregationDate: homework.date,
        homeworks: [homework],
      );

      await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
        aggregatedHomework,
      );
    } catch (e) {
      throw Exception('خطأ في تصدير الواجب: $e');
    }
  }

  // Export homework professionally with enhanced layout
  Future<void> exportHomeworksProfessionally(
    AggregatedHomework aggregatedHomework,
  ) async {
    try {
      await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
        aggregatedHomework,
      );
    } catch (e) {
      throw Exception('خطأ في التصدير الاحترافي للواجبات: $e');
    }
  }

  // Check template availability
  Future<Map<String, bool>> checkTemplateAvailability() async {
    return {
      'homework_template': true, // القالب متوفر في assets
      'weekly_plan_template': true, // القالب متوفر في assets
    };
  }

  // Get template info
  Map<String, dynamic> getTemplateInfo(String templateType) {
    switch (templateType) {
      case 'homework':
        return {
          'path': 'assets/templates/homework temp.jpeg',
          'width': 794,
          'height': 1123,
        };
      case 'weekly_plan':
        return {
          'path': 'assets/templates/plane temp.jpeg',
          'width': 794,
          'height': 1123,
        };
      default:
        return {};
    }
  }
}
