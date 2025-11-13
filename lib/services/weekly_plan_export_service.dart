import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import 'dart:math' as math;
import '../models/weekly_plan_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import '../models/user_model.dart';

import 'web_template_loader.dart';

class WeeklyPlanExportService {
  static const String fontFamily = 'Cairo, Arial, sans-serif';

  // إعدادات القالب - مطابقة للصورة المرفقة
  static const int templateWidth = 794;
  static const int templateHeight = 1123;

  // مواضع النصوص في الهيدر
  static const double classInfoX = 400; // موضع معلومات الصف
  static const double classInfoY = 180; // الخطة الدراسية لصف
  static const double weekInfoY = 220; // الأسبوع

  // إعدادات الجدول - مطابقة للتصميم في الصورة
  static const double tableStartX = 70; // بداية الجدول من اليسار
  static const double tableStartY = 250; // بداية الجدول من الأعلى
  static const double tableWidth = 650; // عرض الجدول الكامل
  static const double tableHeight = 750; // ارتفاع الجدول الكامل

  // أعمدة الجدول (من اليمين لليسار)
  static const double dayColumnWidth = 80; // عمود اليوم
  static const double periodColumnWidth = 80; // عمود الحصة
  static const double subjectColumnWidth = 120; // عمود المادة
  static const double lessonColumnWidth = 370; // عمود الدرس

  // ارتفاع الصفوف
  static const double headerRowHeight = 40; // ارتفاع صف العناوين
  static const double dataRowHeight = 25; // ارتفاع صفوف البيانات

  // إعدادات الخطوط
  static const double headerFontSize = 16;
  static const double dataFontSize = 14;
  static const double titleFontSize = 20;
  static const double weekFontSize = 18;

  // الألوان
  static const String headerBackgroundColor = '#B8D4E3'; // لون خلفية العناوين
  static const String dayBackgroundColor = '#B8D4E3'; // لون خلفية أعمدة الأيام
  static const String borderColor = '#000000'; // لون الحدود
  static const String textColor = '#000000'; // لون النص

  /// تصدير الخطة الأسبوعية للفصل مع التصميم الجديد
  static Future<void> exportWeeklyPlan(
      AggregatedWeeklyPlan aggregatedPlan) async {
    try {
      final canvas =
          html.CanvasElement(width: templateWidth, height: templateHeight);
      final ctx = canvas.context2D;

      // تحميل القالب كخلفية
      await _loadAndDrawTemplate(ctx);

      // كتابة معلومات الصف والأسبوع
      _writeClassAndWeekInfo(ctx, aggregatedPlan);

      // رسم الجدول الأسبوعي
      _drawWeeklyScheduleTable(ctx, aggregatedPlan);

      // تحميل الملف
      final dataUrl = canvas.toDataUrl('image/png');
      final anchor = html.AnchorElement(href: dataUrl);
      anchor.download =
          'خطة_أسبوعية_${aggregatedPlan.classKey}_الأسبوع_${aggregatedPlan.weekNumber}.png';
      anchor.click();
    } catch (e) {
      // تم إزالة print statement لتحسين الأداء
      throw Exception('فشل في تصدير الخطة الأسبوعية: $e');
    }
  }

  /// تحميل ورسم القالب كخلفية
  static Future<void> _loadAndDrawTemplate(
      html.CanvasRenderingContext2D ctx) async {
    try {
      final templateImage = await WebTemplateLoader.loadTemplateImageWithRetry(
        'assets/templates/plane temp.jpeg',
      );
      ctx.drawImageScaled(
        templateImage,
        0,
        0,
        templateWidth.toDouble(),
        templateHeight.toDouble(),
      );
    } catch (e) {
      // في حالة حدوث خطأ، نرسم خلفية بيضاء
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, templateWidth, templateHeight);
    }
  }

  /// كتابة معلومات الصف والأسبوع
  static void _writeClassAndWeekInfo(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    // إعداد الخط للنصوص
    ctx.fillStyle = textColor;
    ctx.textAlign = 'right';

    // كتابة معلومات الصف
    ctx.font = 'bold ${titleFontSize}px $fontFamily';
    final gradeArabic =
        _getGradeArabic(aggregatedPlan.grade, aggregatedPlan.educationLevel);
    final classInfo =
        'الخطة الدراسية صف $gradeArabic / ${aggregatedPlan.section}';
    ctx.fillText(classInfo, classInfoX, classInfoY);

    // كتابة رقم الأسبوع
    ctx.font = 'bold ${weekFontSize}px $fontFamily';
    final weekText = _getArabicWeekText(aggregatedPlan.weekNumber);
    ctx.fillText(weekText, classInfoX, weekInfoY);
  }

  /// رسم الجدول الأسبوعي الكامل مطابق للتصميم في الصورة
  static void _drawWeeklyScheduleTable(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    // رسم هيكل الجدول
    _drawTableStructure(ctx);

    // رسم عناوين الأعمدة
    _drawTableHeaders(ctx);

    // رسم بيانات الجدول
    _drawTableData(ctx, aggregatedPlan);
  }

  /// رسم هيكل الجدول (الحدود والخلايا)
  static void _drawTableStructure(html.CanvasRenderingContext2D ctx) {
    ctx.strokeStyle = borderColor;
    ctx.lineWidth = 1;

    // رسم الحدود الخارجية للجدول
    ctx.strokeRect(tableStartX, tableStartY, tableWidth, tableHeight);

    // رسم الخطوط العمودية (أعمدة)
    double currentX = tableStartX;

    // خط بعد عمود اليوم
    currentX += dayColumnWidth;
    ctx.beginPath();
    ctx.moveTo(currentX, tableStartY);
    ctx.lineTo(currentX, tableStartY + tableHeight);
    ctx.stroke();

    // خط بعد عمود الحصة
    currentX += periodColumnWidth;
    ctx.beginPath();
    ctx.moveTo(currentX, tableStartY);
    ctx.lineTo(currentX, tableStartY + tableHeight);
    ctx.stroke();

    // خط بعد عمود المادة
    currentX += subjectColumnWidth;
    ctx.beginPath();
    ctx.moveTo(currentX, tableStartY);
    ctx.lineTo(currentX, tableStartY + tableHeight);
    ctx.stroke();

    // رسم الخطوط الأفقية
    // خط تحت العناوين
    ctx.beginPath();
    ctx.moveTo(tableStartX, tableStartY + headerRowHeight);
    ctx.lineTo(tableStartX + tableWidth, tableStartY + headerRowHeight);
    ctx.stroke();

    // خطوط بين صفوف البيانات (كل 6 صفوف = يوم واحد)
    for (int day = 1; day < 5; day++) {
      // 4 أيام (الأحد إلى الأربعاء)
      final y = tableStartY + headerRowHeight + (day * 6 * dataRowHeight);
      if (y < tableStartY + tableHeight) {
        ctx.beginPath();
        ctx.moveTo(tableStartX, y);
        ctx.lineTo(tableStartX + tableWidth, y);
        ctx.stroke();
      }
    }
  }

  /// رسم عناوين الأعمدة
  static void _drawTableHeaders(html.CanvasRenderingContext2D ctx) {
    // خلفية العناوين
    ctx.fillStyle = headerBackgroundColor;
    ctx.fillRect(tableStartX, tableStartY, tableWidth, headerRowHeight);

    // نص العناوين
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    ctx.textAlign = 'center';

    const headerY = tableStartY + headerRowHeight / 2 + 5;

    // عنوان اليوم
    ctx.fillText('اليوم', tableStartX + dayColumnWidth / 2, headerY);

    // عنوان الحصة
    ctx.fillText(
        'الحصة', tableStartX + dayColumnWidth + periodColumnWidth / 2, headerY);

    // عنوان المادة
    ctx.fillText(
        'المادة',
        tableStartX +
            dayColumnWidth +
            periodColumnWidth +
            subjectColumnWidth / 2,
        headerY);

    // عنوان الدرس
    ctx.fillText(
        'الدرس',
        tableStartX +
            dayColumnWidth +
            periodColumnWidth +
            subjectColumnWidth +
            lessonColumnWidth / 2,
        headerY);
  }

  /// رسم بيانات الجدول
  static void _drawTableData(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    ctx.fillStyle = textColor;
    ctx.font = '${dataFontSize}px $fontFamily';

    // إنشاء قائمة مرتبة من البيانات
    final List<_TableRowData> tableRows = [];

    // ترتيب البيانات حسب الأيام والحصص
    for (int dayIndex = 0; dayIndex < WeekDay.values.length; dayIndex++) {
      final day = WeekDay.values[dayIndex];
      final dayName = _getDayName(day);

      for (int period = 1; period <= 6; period++) {
        final entry = aggregatedPlan.getEntry(day, period);
        tableRows.add(_TableRowData(
          day: dayName,
          period: period,
          subject: entry?.subject ?? '',
          lesson: entry?.lessonTopic ?? '',
          isFirstPeriodOfDay: period == 1,
        ));
      }
    }

    // رسم البيانات
    for (int i = 0; i < tableRows.length; i++) {
      final row = tableRows[i];
      final rowY = tableStartY + headerRowHeight + (i * dataRowHeight);

      if (rowY + dataRowHeight > tableStartY + tableHeight) break;

      _drawTableRow(ctx, row, rowY, i);
    }
  }

  /// رسم صف واحد من البيانات
  static void _drawTableRow(html.CanvasRenderingContext2D ctx,
      _TableRowData row, double rowY, int rowIndex) {
    final textY = rowY + dataRowHeight / 2 + 5;

    // رسم خلفية اليوم إذا كان أول حصة في اليوم
    if (row.isFirstPeriodOfDay) {
      ctx.fillStyle = dayBackgroundColor;
      ctx.fillRect(tableStartX, rowY, dayColumnWidth, dataRowHeight * 6);
    }

    ctx.fillStyle = textColor;
    ctx.textAlign = 'center';

    // رسم اسم اليوم (فقط في أول حصة)
    if (row.isFirstPeriodOfDay) {
      ctx.save();
      ctx.translate(
          tableStartX + dayColumnWidth / 2, rowY + (dataRowHeight * 6) / 2);
      ctx.rotate(-math.pi / 2); // تدوير النص 90 درجة
      ctx.fillText(row.day, 0, 0);
      ctx.restore();
    }

    // رسم رقم الحصة
    ctx.fillText('${row.period}',
        tableStartX + dayColumnWidth + periodColumnWidth / 2, textY);

    // رسم المادة
    if (row.subject.isNotEmpty) {
      ctx.fillText(
          row.subject,
          tableStartX +
              dayColumnWidth +
              periodColumnWidth +
              subjectColumnWidth / 2,
          textY);
    }

    // رسم الدرس
    if (row.lesson.isNotEmpty) {
      ctx.textAlign = 'right';
      const lessonX = tableStartX +
          dayColumnWidth +
          periodColumnWidth +
          subjectColumnWidth +
          lessonColumnWidth -
          10;
      ctx.fillText(row.lesson, lessonX, textY);
    }
  }

  /// الحصول على اسم اليوم بالعربية
  static String _getDayName(WeekDay day) {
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

/// فئة لتمثيل صف في الجدول
class _TableRowData {
  final String day;
  final int period;
  final String subject;
  final String lesson;
  final bool isFirstPeriodOfDay;

  _TableRowData({
    required this.day,
    required this.period,
    required this.subject,
    required this.lesson,
    required this.isFirstPeriodOfDay,
  });
}
