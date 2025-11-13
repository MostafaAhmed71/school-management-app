import 'dart:async';
import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../utils/helpers.dart';
import 'web_template_loader.dart';

class TemplateImageExportService {
  static const String homeworkTemplatePath =
      'assets/templates/homework temp.jpeg';
  static const String weeklyPlanTemplatePath =
      'assets/templates/plane temp.jpeg';

  // مجلد التصدير الافتراضي
  static const String exportDirectory = 'school_management_exports';

  // Export homework using template
  static Future<void> exportHomeworkAsImage(HomeworkModel homework) async {
    try {
      // Load template image
      final templateImage = await _loadImage(homeworkTemplatePath);

      // Create canvas with template size
      final canvas = html.CanvasElement(
          width: templateImage.width, height: templateImage.height);
      final ctx = canvas.context2D;

      // Draw template as background
      ctx.drawImage(templateImage, 0, 0);

      // Add homework content on top of template
      await _drawHomeworkOnTemplate(
          ctx, homework, templateImage.width, templateImage.height);

      // Generate filename with date and subject
      final filename = _generateHomeworkFilename(homework);

      // Download as image
      _downloadCanvasAsImage(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير الواجب: $e');
    }
  }

  // Export weekly plan using template
  static Future<void> exportWeeklyPlanAsImage(WeeklyPlanModel plan) async {
    try {
      // Load template image
      final templateImage = await _loadImage(weeklyPlanTemplatePath);

      // Create canvas with template size
      final canvas = html.CanvasElement(
          width: templateImage.width, height: templateImage.height);
      final ctx = canvas.context2D;

      // Draw template as background
      ctx.drawImage(templateImage, 0, 0);

      // Add plan content on top of template
      await _drawWeeklyPlanOnTemplate(
          ctx, plan, templateImage.width, templateImage.height);

      // Generate filename with week number and teacher
      final filename = _generateWeeklyPlanFilename(plan);

      // Download as image
      _downloadCanvasAsImage(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير الخطة الأسبوعية: $e');
    }
  }

  // Export multiple homeworks
  static Future<List<String>> exportHomeworksAsImages(
      List<HomeworkModel> homeworks) async {
    final exportedFiles = <String>[];

    for (final homework in homeworks) {
      try {
        await exportHomeworkAsImage(homework);
        final filename = _generateHomeworkFilename(homework);
        exportedFiles.add(filename);
      } catch (e) {
        // Log error but continue with other homeworks
        continue;
      }
    }

    return exportedFiles;
  }

  // Export multiple weekly plans
  static Future<List<String>> exportWeeklyPlansAsImages(
      List<WeeklyPlanModel> plans) async {
    final exportedFiles = <String>[];

    for (final plan in plans) {
      try {
        await exportWeeklyPlanAsImage(plan);
        final filename = _generateWeeklyPlanFilename(plan);
        exportedFiles.add(filename);
      } catch (e) {
        // Log error but continue with other plans
        continue;
      }
    }

    return exportedFiles;
  }

  // Load image from assets
  static Future<html.ImageElement> _loadImage(String path) async {
    // ignore: return_of_invalid_type
    return WebTemplateLoader.loadTemplateImageWithRetry(path);
  }

  // Draw homework content on template
  static Future<void> _drawHomeworkOnTemplate(html.CanvasRenderingContext2D ctx,
      HomeworkModel homework, int templateWidth, int templateHeight) async {
    // Set text properties for Arabic
    ctx.textAlign = 'right';
    ctx.textBaseline = 'top';

    // Calculate positions based on template size
    final rightMargin = templateWidth * 0.9;

    // Subject (usually at the top)
    ctx.fillStyle = '#000000';
    ctx.font = 'bold ${templateHeight * 0.04}px Arial';
    ctx.fillText(homework.subject, rightMargin, templateHeight * 0.15);

    // Teacher name
    ctx.font = '${templateHeight * 0.03}px Arial';
    ctx.fillText(
        'المعلم: ${homework.teacherName}', rightMargin, templateHeight * 0.25);

    // Education level and grade
    ctx.fillText(
        'الصف: ${Helpers.getGradeArabic(homework.grade, homework.educationLevel)}',
        rightMargin,
        templateHeight * 0.3);

    // Sections
    ctx.fillText('الفصول: ${homework.sections.join(' - ')}', rightMargin,
        templateHeight * 0.4);

    // Lesson topic
    ctx.fillText('موضوع الدرس: ${homework.lessonTopic}', rightMargin,
        templateHeight * 0.45);

    // Page number
    final pageText = homework.pageNumber != null
        ? 'رقم الصفحة: ${homework.pageNumber}'
        : 'رقم الصفحة: غير محدد';
    ctx.fillText(pageText, rightMargin, templateHeight * 0.5);

    // Homework text (main content area)
    ctx.font = '${templateHeight * 0.025}px Arial';
    final homeworkTextY = templateHeight * 0.6;
    final maxWidth = templateWidth * 0.8;

    _drawMultilineText(ctx, homework.homeworkText, rightMargin, homeworkTextY,
        maxWidth, templateHeight * 0.035);

    // Date (usually at bottom)
    ctx.font = '${templateHeight * 0.025}px Arial';
    ctx.fillText(
        'التاريخ: ${homework.date.day}/${homework.date.month}/${homework.date.year}',
        rightMargin,
        templateHeight * 0.9);
  }

  // Draw weekly plan content on template
  static Future<void> _drawWeeklyPlanOnTemplate(
      html.CanvasRenderingContext2D ctx,
      WeeklyPlanModel plan,
      int templateWidth,
      int templateHeight) async {
    // Set text properties for Arabic
    ctx.textAlign = 'right';
    ctx.textBaseline = 'top';

    final rightMargin = templateWidth * 0.9;

    // Week number and basic info
    ctx.fillStyle = '#000000';
    ctx.font = 'bold ${templateHeight * 0.04}px Arial';
    ctx.fillText(
        'الأسبوع ${plan.weekNumber}', rightMargin, templateHeight * 0.15);

    // Teacher and class info
    ctx.font = '${templateHeight * 0.03}px Arial';
    ctx.fillText(
        'المعلم: ${plan.teacherName}', rightMargin, templateHeight * 0.25);
    ctx.fillText('المرحلة: ${plan.educationLevelArabic}', rightMargin,
        templateHeight * 0.3);
    ctx.fillText('الصف: ${plan.grade} - الفصل: ${plan.section}', rightMargin,
        templateHeight * 0.35);

    // Plan entries (schedule)
    double currentY = templateHeight * 0.45;
    final entryHeight = templateHeight * 0.06;

    ctx.font = '${templateHeight * 0.025}px Arial';

    for (final entry in plan.entries) {
      // Day and period
      ctx.fillText(
          '${entry.dayArabic} - الحصة ${entry.period}', rightMargin, currentY);

      // Subject and topic
      ctx.fillText('${entry.subject}: ${entry.lessonTopic}', rightMargin,
          currentY + entryHeight * 0.5);

      currentY += entryHeight;

      // Don't overflow the template
      if (currentY > templateHeight * 0.85) break;
    }
  }

  // Helper method to draw multiline text
  static void _drawMultilineText(html.CanvasRenderingContext2D ctx, String text,
      double x, double y, double maxWidth, double lineHeight) {
    final words = text.split(' ');
    String line = '';
    double currentY = y;

    for (final word in words) {
      final testLine = line.isEmpty ? word : '$line $word';
      final metrics = ctx.measureText(testLine);

      if (metrics != null && metrics.width > maxWidth && line.isNotEmpty) {
        ctx.fillText(line, x, currentY);
        line = word;
        currentY += lineHeight;
      } else {
        line = testLine;
      }
    }

    if (line.isNotEmpty) {
      ctx.fillText(line, x, currentY);
    }
  }

  // Download canvas as image
  static void _downloadCanvasAsImage(
      html.CanvasElement canvas, String filename) {
    final dataUrl = canvas.toDataUrl('image/png');

    html.AnchorElement(href: dataUrl)
      ..setAttribute('download', filename)
      ..click();
  }

  // Generate homework filename
  static String _generateHomeworkFilename(HomeworkModel homework) {
    final date = homework.date;
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final subjectClean = homework.subject
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    final gradeClean = homework.grade
        .toString()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');

    return 'واجب_${subjectClean}_${gradeClean}_$dateStr.png';
  }

  // Generate weekly plan filename
  static String _generateWeeklyPlanFilename(WeeklyPlanModel plan) {
    final teacherClean = plan.teacherName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    final gradeClean = plan.grade
        .toString()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    final sectionClean =
        plan.section.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');

    return 'خطة_أسبوعية_الأسبوع${plan.weekNumber}_${teacherClean}_${gradeClean}_$sectionClean.png';
  }
}
