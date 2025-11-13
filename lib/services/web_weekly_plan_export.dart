import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';

/// خدمة تصدير الخطط الأسبوعية للويب
class WebWeeklyPlanExport {
  /// تصدير الخطة الأسبوعية كصورة للويب
  static Future<void> exportAsImage({
    required List<WeeklyPlanModel> weeklyPlans,
    required String schoolName,
    required String academicYear,
    String? teacherName,
    String? subject,
    int? grade,
    String? section,
    int? week,
  }) async {
    try {
      // إنشاء canvas
      final canvas = html.CanvasElement(width: 800, height: 1200);
      final ctx = canvas.context2D;

      // خلفية بيضاء
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, 800, 1200);

      // رسم الهيدر
      await _drawHeader(
          ctx, schoolName, academicYear, teacherName, grade, section, week);

      // رسم الجدول
      await _drawWeeklyPlanTable(ctx, weeklyPlans);

      // تحويل إلى blob وتحميل
      canvas.toBlob().then((blob) {
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute('download', _generateFileName(grade, section, week))
          ..click();
        html.Url.revokeObjectUrl(url);
      });
    } catch (e) {
      throw Exception('خطأ في تصدير الخطة الأسبوعية: $e');
    }
  }

  /// رسم الهيدر
  static Future<void> _drawHeader(
    html.CanvasRenderingContext2D ctx,
    String schoolName,
    String academicYear,
    String? teacherName,
    int? grade,
    String? section,
    int? week,
  ) async {
    // عنوان المدرسة
    ctx.font = 'bold 24px Arial';
    ctx.fillStyle = '#1976D2';
    ctx.textAlign = 'center';
    ctx.fillText(schoolName, 400, 40);

    // العام الدراسي
    ctx.font = '18px Arial';
    ctx.fillStyle = '#424242';
    ctx.fillText('العام الدراسي: $academicYear', 400, 70);

    // معلومات الصف والقسم
    if (grade != null && section != null) {
      // نحتاج لتحديد المرحلة التعليمية بناءً على رقم الصف
      final educationLevel = _getEducationLevelFromGrade(grade);
      final gradeText = _getGradeArabic(grade, educationLevel);
      ctx.fillText('الخطة الدراسية صف $gradeText - القسم: $section', 400, 100);
    }

    // رقم الأسبوع
    if (week != null) {
      final weekText = _getArabicWeekText(week);
      ctx.fillText(weekText, 400, 130);
    }

    // اسم المعلم
    if (teacherName != null) {
      ctx.fillText('المعلم: $teacherName', 400, 160);
    }
  }

  /// رسم جدول الخطة الأسبوعية
  static Future<void> _drawWeeklyPlanTable(
    html.CanvasRenderingContext2D ctx,
    List<WeeklyPlanModel> weeklyPlans,
  ) async {
    const double startY = 200;
    const double cellWidth = 120;
    const double cellHeight = 40;
    const int periodsCount = 6;

    // رسم رؤوس الأعمدة (الأيام)
    final days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'];

    ctx.font = 'bold 14px Arial';
    ctx.fillStyle = '#1976D2';
    ctx.textAlign = 'center';

    // رسم خلية "الحصة"
    ctx.strokeRect(20, startY, cellWidth, cellHeight);
    ctx.fillText('الحصة', 20 + cellWidth / 2, startY + cellHeight / 2 + 5);

    // رسم أسماء الأيام
    for (int i = 0; i < days.length; i++) {
      final x = 20 + (i + 1) * cellWidth;
      ctx.strokeRect(x, startY, cellWidth, cellHeight);
      ctx.fillText(days[i], x + cellWidth / 2, startY + cellHeight / 2 + 5);
    }

    // رسم الحصص
    ctx.font = '12px Arial';
    ctx.fillStyle = '#000000';

    for (int period = 1; period <= periodsCount; period++) {
      final y = startY + period * cellHeight;

      // رسم رقم الحصة
      ctx.strokeRect(20, y, cellWidth, cellHeight);
      ctx.fillText('الحصة $period', 20 + cellWidth / 2, y + cellHeight / 2 + 5);

      // رسم محتوى كل يوم
      for (int dayIndex = 0; dayIndex < days.length; dayIndex++) {
        final x = 20 + (dayIndex + 1) * cellWidth;
        ctx.strokeRect(x, y, cellWidth, cellHeight);

        // البحث عن المحتوى المناسب
        final content = _findContentForCell(weeklyPlans, dayIndex, period);
        if (content.isNotEmpty) {
          // تقسيم النص إذا كان طويلاً
          final lines = _wrapText(content, cellWidth - 10);
          for (int lineIndex = 0;
              lineIndex < lines.length && lineIndex < 2;
              lineIndex++) {
            ctx.fillText(
              lines[lineIndex],
              x + cellWidth / 2,
              y + 15 + (lineIndex * 12),
            );
          }
        }
      }
    }
  }

  /// البحث عن محتوى الخلية
  static String _findContentForCell(
    List<WeeklyPlanModel> weeklyPlans,
    int dayIndex,
    int period,
  ) {
    // تحويل dayIndex إلى WeekDay من النموذج الصحيح
    final weekDayValues = [
      WeekDay.sunday,
      WeekDay.monday,
      WeekDay.tuesday,
      WeekDay.wednesday,
      WeekDay.thursday,
    ];

    if (dayIndex >= weekDayValues.length) return '';
    final day = weekDayValues[dayIndex];

    for (final plan in weeklyPlans) {
      for (final entry in plan.entries) {
        if (entry.day == day && entry.period == period) {
          return '${entry.subject}\n${entry.lessonTopic}';
        }
      }
    }
    return '';
  }

  /// تقسيم النص ليناسب العرض المحدد
  static List<String> _wrapText(String text, double maxWidth) {
    final words = text.split(' ');
    final lines = <String>[];
    String currentLine = '';

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      if (testLine.length * 8 <= maxWidth) {
        // تقدير تقريبي لعرض النص
        currentLine = testLine;
      } else {
        if (currentLine.isNotEmpty) {
          lines.add(currentLine);
          currentLine = word;
        } else {
          lines.add(word);
        }
      }
    }

    if (currentLine.isNotEmpty) {
      lines.add(currentLine);
    }

    return lines;
  }

  /// إنشاء اسم الملف
  static String _generateFileName(int? grade, String? section, int? week) {
    final parts = <String>['خطة_أسبوعية'];

    if (grade != null) {
      final educationLevel = _getEducationLevelFromGrade(grade);
      final gradeText = _getGradeArabic(grade, educationLevel);
      parts.add(gradeText.replaceAll(' ', '_'));
    }

    if (section != null) {
      parts.add('قسم_$section');
    }

    if (week != null) {
      final weekText = _getArabicWeekText(week);
      parts.add(weekText.replaceAll(' ', '_'));
    }

    parts.add(DateTime.now().millisecondsSinceEpoch.toString());

    return '${parts.join('_')}.png';
  }

  /// تحديد المرحلة التعليمية بناءً على رقم الصف
  static EducationLevel _getEducationLevelFromGrade(int grade) {
    if (grade >= 1 && grade <= 3) {
      return EducationLevel.middle;
    } else {
      return EducationLevel.high;
    }
  }

  /// الحصول على اسم الصف بالعربية
  static String _getGradeArabic(int grade, EducationLevel educationLevel) {
    // تحديد اسم الصف حسب الرقم
    String gradeText;
    switch (grade) {
      case 1:
        gradeText = 'أول';
        break;
      case 2:
        gradeText = 'ثاني';
        break;
      case 3:
        gradeText = 'ثالث';
        break;
      case 4:
        gradeText = 'رابع';
        break;
      case 5:
        gradeText = 'خامس';
        break;
      case 6:
        gradeText = 'سادس';
        break;
      default:
        gradeText = 'الصف $grade';
    }

    // تحديد المرحلة التعليمية
    String levelText;
    switch (educationLevel) {
      case EducationLevel.middle:
        levelText = 'متوسط';
        break;
      case EducationLevel.high:
        levelText = 'ثانوي';
        break;
    }

    return '$gradeText $levelText';
  }

  /// تحويل رقم الأسبوع إلى نص عربي
  static String _getArabicWeekText(int week) {
    const arabicNumbers = [
      'الأول',
      'الثاني',
      'الثالث',
      'الرابع',
      'الخامس',
      'السادس',
      'السابع',
      'الثامن',
      'التاسع',
      'العاشر',
      'الحادي عشر',
      'الثاني عشر',
      'الثالث عشر',
      'الرابع عشر',
      'الخامس عشر',
      'السادس عشر',
      'السابع عشر',
      'الثامن عشر',
      'التاسع عشر',
      'العشرون',
    ];

    if (week >= 1 && week <= arabicNumbers.length) {
      return 'الأسبوع ${arabicNumbers[week - 1]}';
    }
    return 'الأسبوع $week';
  }
}

// تم حذف تعداد WeekDay المحلي لاستخدام الموجود في النموذج
