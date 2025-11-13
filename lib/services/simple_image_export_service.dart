import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';

class SimpleImageExportService {
  static const int canvasWidth = 800;
  static const int canvasHeight = 1200;

  // Export homework as image
  static Future<void> exportHomeworkAsImage(HomeworkModel homework) async {
    try {
      final canvas =
          html.CanvasElement(width: canvasWidth, height: canvasHeight);
      final ctx = canvas.context2D;

      // Set background
      ctx.fillStyle = '#ffffff';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);

      // Draw homework content
      await _drawHomeworkContent(ctx, homework);

      // Download as image
      _downloadCanvasAsImage(canvas, 'homework_${homework.id}.png');
    } catch (e) {
      print('خطأ في تصدير الواجب كصورة: $e');
      throw Exception('خطأ في تصدير الواجب كصورة: $e');
    }
  }

  // Export weekly plan as image
  static Future<void> exportWeeklyPlanAsImage(WeeklyPlanModel plan) async {
    try {
      final canvas =
          html.CanvasElement(width: canvasWidth, height: canvasHeight);
      final ctx = canvas.context2D;

      // Set background
      ctx.fillStyle = '#ffffff';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);

      // Draw plan content
      await _drawWeeklyPlanContent(ctx, plan);

      // Download as image
      _downloadCanvasAsImage(canvas, 'weekly_plan_${plan.id}.png');
    } catch (e) {
      print('خطأ في تصدير الخطة الأسبوعية كصورة: $e');
      throw Exception('خطأ في تصدير الخطة الأسبوعية كصورة: $e');
    }
  }

  // Export multiple homeworks
  static Future<List<String>> exportHomeworksAsImages(
      List<HomeworkModel> homeworks) async {
    final exportedFiles = <String>[];

    for (final homework in homeworks) {
      try {
        await exportHomeworkAsImage(homework);
        exportedFiles.add('homework_${homework.id}.png');
      } catch (e) {
        print('خطأ في تصدير الواجب ${homework.id}: $e');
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
        exportedFiles.add('weekly_plan_${plan.id}.png');
      } catch (e) {
        print('خطأ في تصدير الخطة ${plan.id}: $e');
      }
    }

    return exportedFiles;
  }

  // Draw homework content on canvas
  static Future<void> _drawHomeworkContent(
      html.CanvasRenderingContext2D ctx, HomeworkModel homework) async {
    int y = 60;

    // Header background
    ctx.fillStyle = '#2196F3';
    ctx.fillRect(40, 40, canvasWidth - 80, 120);

    // Header text
    ctx.fillStyle = '#ffffff';
    ctx.font = 'bold 32px Arial';
    ctx.textAlign = 'center';
    ctx.fillText('واجب منزلي', canvasWidth / 2, 90);

    ctx.font = '24px Arial';
    ctx.fillText(homework.subject, canvasWidth / 2, 130);

    y = 200;

    // Content
    ctx.fillStyle = '#333333';
    ctx.font = 'bold 18px Arial';
    ctx.textAlign = 'right';

    // Teacher info
    ctx.fillText('المعلم: ${homework.teacherName}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText(
        'المرحلة: ${homework.educationLevelArabic}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText('الصف: الصف ${homework.grade}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText(
        'الفصول: ${homework.sections.join(' - ')}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText('موضوع الدرس: ${homework.lessonTopic}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText('رقم الصفحة: ${homework.pageNumber}', canvasWidth - 60, y);
    y += 60;

    // Homework text box
    ctx.strokeStyle = '#cccccc';
    ctx.lineWidth = 2;
    ctx.strokeRect(60, y, canvasWidth - 120, 200);

    ctx.fillStyle = '#f5f5f5';
    ctx.fillRect(60, y, canvasWidth - 120, 200);

    // Homework text header
    ctx.fillStyle = '#2196F3';
    ctx.font = 'bold 20px Arial';
    ctx.fillText('الواجب المطلوب:', canvasWidth - 80, y + 30);

    // Homework text content
    ctx.fillStyle = '#333333';
    ctx.font = '18px Arial';
    _drawMultilineText(ctx, homework.homeworkText, canvasWidth - 80, y + 70,
        canvasWidth - 140, 18);

    // Date
    y = canvasHeight - 80;
    ctx.fillStyle = '#e3f2fd';
    ctx.fillRect(60, y, canvasWidth - 120, 50);

    ctx.fillStyle = '#333333';
    ctx.font = '16px Arial';
    ctx.textAlign = 'center';
    ctx.fillText(
        'التاريخ: ${homework.date.day}/${homework.date.month}/${homework.date.year}',
        canvasWidth / 2,
        y + 30);
  }

  // Draw weekly plan content on canvas
  static Future<void> _drawWeeklyPlanContent(
      html.CanvasRenderingContext2D ctx, WeeklyPlanModel plan) async {
    int y = 60;

    // Header background
    ctx.fillStyle = '#2196F3';
    ctx.fillRect(40, 40, canvasWidth - 80, 120);

    // Header text
    ctx.fillStyle = '#ffffff';
    ctx.font = 'bold 32px Arial';
    ctx.textAlign = 'center';
    ctx.fillText('الخطة الأسبوعية', canvasWidth / 2, 90);

    ctx.font = '24px Arial';
    ctx.fillText('الأسبوع ${plan.weekNumber}', canvasWidth / 2, 130);

    y = 200;

    // Plan info
    ctx.fillStyle = '#333333';
    ctx.font = 'bold 18px Arial';
    ctx.textAlign = 'right';

    ctx.fillText('المعلم: ${plan.teacherName}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText('المرحلة: ${plan.educationLevelArabic}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText('الصف: الصف ${plan.grade}', canvasWidth - 60, y);
    y += 40;

    ctx.fillText('الفصل: ${plan.section}', canvasWidth - 60, y);
    y += 60;

    // Entries header
    ctx.fillStyle = '#2196F3';
    ctx.font = 'bold 20px Arial';
    ctx.fillText('جدول الحصص:', canvasWidth - 80, y);
    y += 40;

    // Draw entries
    for (final entry in plan.entries) {
      // Entry box
      ctx.strokeStyle = '#e0e0e0';
      ctx.lineWidth = 1;
      ctx.strokeRect(60, y, canvasWidth - 120, 60);

      ctx.fillStyle = '#ffffff';
      ctx.fillRect(60, y, canvasWidth - 120, 60);

      // Day badge
      ctx.fillStyle = '#2196F3';
      ctx.fillRect(70, y + 10, 80, 40);

      ctx.fillStyle = '#ffffff';
      ctx.font = 'bold 12px Arial';
      ctx.textAlign = 'center';
      ctx.fillText(entry.dayArabic, 110, y + 35);

      // Period badge
      ctx.fillStyle = '#bbdefb';
      ctx.fillRect(160, y + 10, 60, 40);

      ctx.fillStyle = '#333333';
      ctx.fillText('ح${entry.period}', 190, y + 35);

      // Subject and topic
      ctx.fillStyle = '#333333';
      ctx.font = 'bold 14px Arial';
      ctx.textAlign = 'right';
      ctx.fillText(entry.subject, canvasWidth - 80, y + 25);

      ctx.font = '12px Arial';
      ctx.fillStyle = '#666666';
      ctx.fillText(entry.lessonTopic, canvasWidth - 80, y + 45);

      y += 70;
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
    // Convert canvas to data URL
    final dataUrl = canvas.toDataUrl('image/png');

    // Create download link
    final anchor = html.AnchorElement(href: dataUrl)
      ..setAttribute('download', filename)
      ..click();
  }
}
