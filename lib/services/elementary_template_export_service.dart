import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import 'dart:math' as math;
import '../models/homework_model.dart';
import '../models/aggregated_homework_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';

import 'web_template_loader.dart';

/// خدمة تصدير خاصة بالمرحلة الابتدائية
/// تستخدم قوالب رسمية ومناسبة لولي الأمر
class ElementaryTemplateExportService {
  static const String fontFamily = 'Cairo, Arial, sans-serif';

  // قوالب المرحلة الابتدائية المخصصة
  static const String elementaryHomeworkTemplate =
      'assets/templates/elementary_homework_temp.jpeg';
  static const String elementaryWeeklyPlanTemplate =
      'assets/templates/elementary_weekly_plan_temp.jpeg';

  // إعدادات خاصة بالمرحلة الابتدائية
  static const int templateWidth = 794;
  static const int templateHeight = 1123;

  // ألوان رسمية وهادئة
  static const List<String> formalColors = [
    '#2C3E50', // أزرق داكن
    '#34495E', // أزرق رمادي
    '#16A085', // تركواز داكن
    '#27AE60', // أخضر داكن
    '#8E44AD', // بنفسجي داكن
    '#D35400' // برتقالي داكن
  ];

  // أحجام خطوط مناسبة للقراءة
  static const double elementaryHeaderFontSize = 24;
  static const double elementaryDataFontSize = 18;
  static const double elementaryTitleFontSize = 28;

  /// تصدير واجبات المرحلة الابتدائية بتصميم رسمي
  static Future<void> exportElementaryHomeworks(
    AggregatedHomework aggregatedHomework,
  ) async {
    try {
      final homeworks = aggregatedHomework.homeworks.take(6).toList();
      if (homeworks.isEmpty) {
        throw Exception('لا توجد واجبات للتصدير');
      }

      final canvas =
          html.CanvasElement(width: templateWidth, height: templateHeight);
      final ctx = canvas.context2D;

      // تحميل القالب الابتدائي المخصص أو رسم خلفية بديلة
      await _loadElementaryHomeworkTemplate(ctx);

      // رسم معلومات الصف بشكل رسمي
      _drawFormalClassInfo(ctx, aggregatedHomework);

      // رسم الواجبات بتصميم رسمي
      await _drawFormalHomeworksGrid(ctx, homeworks);

      // تحميل الملف
      final filename = _generateFormalFilename(aggregatedHomework, 'واجبات');
      _downloadCanvas(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير واجبات المرحلة الابتدائية: $e');
    }
  }

  /// تصدير الخطة الأسبوعية للمرحلة الابتدائية
  static Future<void> exportElementaryWeeklyPlan(
    AggregatedWeeklyPlan aggregatedPlan,
  ) async {
    try {
      final canvas =
          html.CanvasElement(width: templateWidth, height: templateHeight);
      final ctx = canvas.context2D;

      await _loadElementaryWeeklyPlanTemplate(ctx);
      _drawFormalWeeklyPlanInfo(ctx, aggregatedPlan);
      _drawFormalWeeklyPlanTable(ctx, aggregatedPlan);

      final filename = _generateFormalFilename(aggregatedPlan, 'خطة_أسبوعية');
      _downloadCanvas(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير الخطة الأسبوعية للمرحلة الابتدائية: $e');
    }
  }

  /// تحميل قالب الواجبات الابتدائي
  static Future<void> _loadElementaryHomeworkTemplate(
      html.CanvasRenderingContext2D ctx) async {
    try {
      final templateImage = await WebTemplateLoader.loadTemplateImageWithRetry(
        elementaryHomeworkTemplate,
      );
      ctx.drawImageScaled(templateImage, 0, 0, templateWidth.toDouble(),
          templateHeight.toDouble());
    } catch (e) {
      _drawFormalHomeworkFallback(ctx);
    }
  }

  /// تحميل قالب الخطة الأسبوعية الابتدائي
  static Future<void> _loadElementaryWeeklyPlanTemplate(
      html.CanvasRenderingContext2D ctx) async {
    try {
      final templateImage = await WebTemplateLoader.loadTemplateImageWithRetry(
        elementaryWeeklyPlanTemplate,
      );
      ctx.drawImageScaled(templateImage, 0, 0, templateWidth.toDouble(),
          templateHeight.toDouble());
    } catch (e) {
      _drawFormalWeeklyPlanFallback(ctx);
    }
  }

  /// رسم خلفية بديلة رسمية لواجبات المرحلة الابتدائية
  static void _drawFormalHomeworkFallback(html.CanvasRenderingContext2D ctx) {
    // خلفية بيضاء رسمية
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, templateWidth, templateHeight);

    // إطار رسمي
    ctx.strokeStyle = '#2C3E50';
    ctx.lineWidth = 3;
    ctx.strokeRect(20, 20, templateWidth - 40, templateHeight - 40);

    // عنوان رسمي
    ctx.fillStyle = '#2C3E50';
    ctx.font = 'bold 32px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText('واجبات المرحلة الابتدائية', templateWidth / 2, 80);
  }

  /// رسم خلفية بديلة رسمية للخطة الأسبوعية الابتدائية
  static void _drawFormalWeeklyPlanFallback(html.CanvasRenderingContext2D ctx) {
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, templateWidth, templateHeight);

    ctx.strokeStyle = '#2C3E50';
    ctx.lineWidth = 3;
    ctx.strokeRect(20, 20, templateWidth - 40, templateHeight - 40);

    ctx.fillStyle = '#2C3E50';
    ctx.font = 'bold 32px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText('الخطة الأسبوعية للمرحلة الابتدائية', templateWidth / 2, 80);
  }

  /// رسم معلومات الصف والفصل والتاريخ بشكل رسمي
  static void _drawFormalClassInfo(
    html.CanvasRenderingContext2D ctx,
    AggregatedHomework aggregatedHomework,
  ) {
    // الحصول على اسم اليوم بالعربية
    final dayName = _getArabicDayName(aggregatedHomework.aggregationDate);
    final formattedDate = _formatDate(aggregatedHomework.aggregationDate);

    // دمج جميع المعلومات في نص واحد
    final classInfoText =
        '${aggregatedHomework.displayName} - $dayName - $formattedDate';

    // رسم النص الموحد بلون رسمي
    ctx.fillStyle = '#2C3E50';
    ctx.font = 'bold 24px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(
      classInfoText,
      templateWidth / 2,
      250.0,
    );
  }

  /// رسم معلومات الخطة الأسبوعية بشكل رسمي
  static void _drawFormalWeeklyPlanInfo(
    html.CanvasRenderingContext2D ctx,
    AggregatedWeeklyPlan aggregatedPlan,
  ) {
    // إعداد الخط للنصوص
    ctx.fillStyle = '#2C3E50';
    ctx.textAlign = 'center';

    // كتابة معلومات الصف
    ctx.font = 'bold 22px $fontFamily';

    final gradeArabic =
        _getGradeArabic(aggregatedPlan.grade, aggregatedPlan.educationLevel);
    final classInfo =
        'الخطة الدراسية صف $gradeArabic / ${aggregatedPlan.section}';

    ctx.fillText(classInfo, templateWidth / 2, 180);

    // كتابة رقم الأسبوع
    ctx.fillStyle = '#34495E';
    ctx.font = 'bold 19px $fontFamily';
    final weekText = _getArabicWeekText(aggregatedPlan.weekNumber);
    ctx.fillText(weekText, templateWidth / 2, 220);

    // إعادة تعيين اللون
    ctx.fillStyle = '#2C3E50';
  }

  /// رسم شبكة الواجبات بتصميم رسمي
  static Future<void> _drawFormalHomeworksGrid(
    html.CanvasRenderingContext2D ctx,
    List<HomeworkModel> homeworks,
  ) async {
    // أبعاد رسمية
    const double cardWidth = 360;
    const double cardHeight = 190;
    const double cardSpacing = 20;
    const int columns = 2;

    // حساب الموضع المركزي
    const double startX = (templateWidth -
            (columns * cardWidth) -
            ((columns - 1) * cardSpacing)) /
        2;
    const double startY = 300;

    for (int i = 0; i < homeworks.length && i < 6; i++) {
      final row = i ~/ columns;
      final col = i % columns;
      final double x = startX + (col * (cardWidth + cardSpacing));
      final double y = startY + (row * (cardHeight + cardSpacing));

      await _drawFormalHomeworkCard(ctx, homeworks[i], x, y, i + 1);
    }
  }

  /// رسم بطاقة واجب رسمية
  static Future<void> _drawFormalHomeworkCard(
    html.CanvasRenderingContext2D ctx,
    HomeworkModel homework,
    double x,
    double y,
    int index,
  ) async {
    const double cardWidth = 360;
    const double cardHeight = 190;

    // ظل البطاقة
    ctx.fillStyle = 'rgba(0, 0, 0, 0.1)';
    ctx.fillRect(x + 4, y + 4, cardWidth, cardHeight);

    // خلفية البطاقة
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(x, y, cardWidth, cardHeight);

    // إطار البطاقة
    ctx.strokeStyle = '#BDBDBD';
    ctx.lineWidth = 2;
    ctx.strokeRect(x, y, cardWidth, cardHeight);

    // شريط علوي رسمي
    const colors = formalColors;
    final cardColor = colors[index % colors.length];
    ctx.fillStyle = cardColor;
    ctx.fillRect(x, y, cardWidth, 12);

    // رقم الواجب في دائرة
    _drawFormalHomeworkNumber(ctx, index, x + 30, y + 35, cardColor);

    // اسم المادة
    ctx.fillStyle = '#1A1A1A';
    ctx.font = 'bold 20px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText(homework.subject, x + cardWidth - 20, y + 40);

    // رقم الصفحة
    ctx.fillStyle = '#424242';
    ctx.font = 'bold 14px $fontFamily';
    final pageText = homework.pageNumber != null
        ? 'صفحة ${homework.pageNumber}'
        : 'بدون صفحة';
    ctx.fillText(pageText, x + cardWidth - 20, y + 65);

    // موضوع الدرس
    ctx.fillStyle = '#424242';
    ctx.font = 'bold 16px $fontFamily';
    ctx.fillText(homework.lessonTopic, x + cardWidth - 20, y + 85);

    // اسم المعلم
    ctx.fillStyle = '#616161';
    ctx.font = 'bold 14px $fontFamily';
    ctx.fillText(homework.teacherName, x + cardWidth - 20, y + 105);

    // رقم التواصل (إذا كان متوفراً)
    final teacherPhone = await homework.getTeacherPhoneNumber();
    double homeworkAreaY = y + 110; // تعديل الموضع لاستغلال المساحة بشكل أفضل
    if (teacherPhone != null && teacherPhone.isNotEmpty) {
      ctx.font = '12px $fontFamily';
      ctx.fillStyle = '#2C3E50';
      ctx.fillText('للتواصل: $teacherPhone', x + cardWidth - 20, y + 120);
      homeworkAreaY = y + 130; // تعديل الموضع عند وجود رقم تواصل
    }

    // منطقة نص الواجب (زيادة الارتفاع إلى 60 بكسل)
    const double homeworkAreaHeight = 60;
    ctx.fillStyle = cardColor;
    ctx.fillRect(x + 15, homeworkAreaY, cardWidth - 30, homeworkAreaHeight);

    // إطار داخلي لمنطقة الواجب
    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 1;
    ctx.strokeRect(x + 15, homeworkAreaY, cardWidth - 30, homeworkAreaHeight);

    // تحديد لغة النص
    final isArabic = _isArabicText(homework.homeworkText);

    // عنوان "الواجب" مع اتجاه مناسب
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 14px $fontFamily';
    ctx.textAlign = isArabic ? 'right' : 'left';

    if (isArabic) {
      ctx.fillText('الواجب:', x + cardWidth - 25, homeworkAreaY + 15);
    } else {
      ctx.fillText('Homework:', x + 25, homeworkAreaY + 15);
    }

    // تقسيم نص الواجب باستخدام القياس الفعلي للعرض
    final homeworkLines = _wrapTextWithMeasure(
      homework.homeworkText,
      cardWidth - 70, // زيادة الهامش لضمان احتواء النص
      ctx,
      'bold 10px $fontFamily', // تقليل حجم الخط لضمان احتواء النص
      isArabic,
    );

    ctx.font = 'bold 10px $fontFamily'; // تقليل حجم الخط عند الرسم
    ctx.textAlign = isArabic ? 'right' : 'left';

    // عرض 3 أسطر من النص مع تقليل المسافة بين الأسطر
    for (int i = 0; i < homeworkLines.length && i < 3; i++) {
      if (isArabic) {
        ctx.fillText(
            homeworkLines[i],
            x + cardWidth - 35, // زيادة الهامش
            homeworkAreaY + 30 + (i * 12)); // تقليل المسافة بين الأسطر
      } else {
        ctx.fillText(
            homeworkLines[i],
            x + 35, // زيادة الهامش
            homeworkAreaY + 30 + (i * 12)); // تقليل المسافة بين الأسطر
      }
    }
  }

  /// رسم جدول الخطة الأسبوعية بتصميم رسمي
  static void _drawFormalWeeklyPlanTable(
    html.CanvasRenderingContext2D ctx,
    AggregatedWeeklyPlan aggregatedPlan,
  ) {
    // إعدادات الجدول
    const double tableStartX = 65;
    const double tableStartY = 280;
    const double tableWidth = 675;

    // أعمدة الجدول
    const double lessonColumnWidth = 395;
    const double subjectColumnWidth = 140;
    const double periodColumnWidth = 60;
    const double dayColumnWidth = 80;

    // ارتفاع الصفوف
    const double headerRowHeight = 40;
    const double dataRowHeight = 23;
    const double tableHeight = headerRowHeight + (30 * dataRowHeight);

    // الألوان الرسمية
    const String headerBackgroundColor = '#2C3E50';
    const String borderColor = '#34495E';
    const String textColor = '#2C3E50';

    // رسم عناوين الأعمدة
    _drawFormalTableHeaders(
        ctx,
        tableStartX,
        tableStartY,
        tableWidth,
        headerRowHeight,
        lessonColumnWidth,
        subjectColumnWidth,
        periodColumnWidth,
        dayColumnWidth,
        headerBackgroundColor);

    // رسم بيانات الجدول
    _drawFormalTableData(
        ctx,
        aggregatedPlan,
        tableStartX,
        tableStartY,
        headerRowHeight,
        dataRowHeight,
        lessonColumnWidth,
        subjectColumnWidth,
        periodColumnWidth,
        dayColumnWidth,
        textColor);

    // رسم الخطوط والحدود
    _drawFormalTableBorders(
        ctx,
        aggregatedPlan,
        tableStartX,
        tableStartY,
        tableWidth,
        tableHeight,
        headerRowHeight,
        dataRowHeight,
        lessonColumnWidth,
        subjectColumnWidth,
        periodColumnWidth,
        borderColor);
  }

  /// رسم عناوين الأعمدة بشكل رسمي
  static void _drawFormalTableHeaders(
    html.CanvasRenderingContext2D ctx,
    double tableStartX,
    double tableStartY,
    double tableWidth,
    double headerRowHeight,
    double lessonColumnWidth,
    double subjectColumnWidth,
    double periodColumnWidth,
    double dayColumnWidth,
    String headerBackgroundColor,
  ) {
    // خلفية العناوين
    ctx.fillStyle = headerBackgroundColor;
    ctx.fillRect(tableStartX, tableStartY, tableWidth, headerRowHeight);

    // نص العناوين
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 16px $fontFamily';
    ctx.textAlign = 'center';
    final headerY = tableStartY + headerRowHeight / 2 + 6;

    // عنوان الدرس
    ctx.fillText('الدرس', tableStartX + lessonColumnWidth / 2, headerY);

    // عنوان المادة
    ctx.fillText('المادة',
        tableStartX + lessonColumnWidth + subjectColumnWidth / 2, headerY);

    // عنوان الحصة
    ctx.fillText(
        'الحصة',
        tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth / 2,
        headerY);

    // عنوان اليوم
    ctx.fillText(
        'اليوم',
        tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth +
            dayColumnWidth / 2,
        headerY);
  }

  /// رسم بيانات الجدول بشكل رسمي
  static void _drawFormalTableData(
    html.CanvasRenderingContext2D ctx,
    AggregatedWeeklyPlan aggregatedPlan,
    double tableStartX,
    double tableStartY,
    double headerRowHeight,
    double dataRowHeight,
    double lessonColumnWidth,
    double subjectColumnWidth,
    double periodColumnWidth,
    double dayColumnWidth,
    String textColor,
  ) {
    ctx.fillStyle = textColor;
    ctx.font = 'bold 15px $fontFamily';

    // إنشاء قائمة مرتبة من البيانات
    final List<_FormalTableRowData> tableRows = [];

    // ترتيب البيانات حسب الأيام والحصص
    final weekDays = [
      WeekDay.sunday,
      WeekDay.monday,
      WeekDay.tuesday,
      WeekDay.wednesday,
      WeekDay.thursday,
    ];

    for (int dayIndex = 0; dayIndex < weekDays.length; dayIndex++) {
      final day = weekDays[dayIndex];
      final dayName = _getDayName(day);

      // فرض 6 حصص لجميع الأيام
      const periodsCount = 6;

      for (int period = 1; period <= periodsCount; period++) {
        final entry = aggregatedPlan.getEntry(day, period);

        tableRows.add(_FormalTableRowData(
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
      _drawFormalTableRow(ctx, row, rowY, i, tableStartX, lessonColumnWidth,
          subjectColumnWidth, periodColumnWidth, dataRowHeight, textColor);
    }

    // رسم أسماء الأيام طولياً
    _drawFormalVerticalDayNames(
        ctx,
        tableRows,
        tableStartX,
        tableStartY,
        headerRowHeight,
        dataRowHeight,
        lessonColumnWidth,
        subjectColumnWidth,
        periodColumnWidth,
        dayColumnWidth,
        textColor);
  }

  /// رسم رقم الواجب في دائرة بشكل رسمي
  static void _drawFormalHomeworkNumber(
    html.CanvasRenderingContext2D ctx,
    int number,
    double x,
    double y,
    String cardColor,
  ) {
    // ظل الدائرة
    ctx.fillStyle = 'rgba(44, 62, 80, 0.2)';
    ctx.beginPath();
    ctx.arc(x + 2, y + 2, 18, 0, 2 * 3.14159);
    ctx.fill();

    // دائرة الرقم
    ctx.fillStyle = cardColor;
    ctx.beginPath();
    ctx.arc(x, y, 18, 0, 2 * 3.14159);
    ctx.fill();

    // إطار الدائرة
    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 2;
    ctx.stroke();

    // الرقم
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 16px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(number.toString(), x, y + 6);
  }

  /// التحقق إذا كان النص عربي
  static bool _isArabicText(String text) {
    for (int i = 0; i < text.length; i++) {
      final int charCode = text.codeUnitAt(i);
      if ((charCode >= 0x0600 && charCode <= 0x06FF) ||
          (charCode >= 0x0750 && charCode <= 0x077F) ||
          (charCode >= 0x08A0 && charCode <= 0x08FF)) {
        return true;
      }
    }
    return false;
  }

  /// تقسيم النص إلى أسطر باستخدام القياس الفعلي للعرض
  static List<String> _wrapTextWithMeasure(
    String text,
    double maxWidth,
    html.CanvasRenderingContext2D ctx,
    String font,
    bool isArabic,
  ) {
    ctx.font = font;
    final List<String> lines = [];
    String currentLine = '';

    // إضافة هامش أمان أكبر لضمان عدم خروج النص
    final double safeMaxWidth = maxWidth - 15;

    // تقسيم النص إلى كلمات
    final List<String> words = text.split(' ');

    for (int i = 0; i < words.length; i++) {
      final String word = words[i];
      final String testLine = currentLine.isEmpty ? word : '$currentLine $word';

      // قياس عرض النص
      final textMetrics = ctx.measureText(testLine);
      final double textWidth = textMetrics?.width.toDouble() ?? 0.0;

      if (textWidth <= safeMaxWidth) {
        currentLine = testLine;
      } else {
        // إذا كانت الكلمة وحدها أعرض من العرض المتاح
        if (currentLine.isEmpty) {
          // نقسم الكلمة الطويلة
          String tempWord = '';
          for (int j = 0; j < word.length; j++) {
            final String testChar = tempWord + word[j];
            final textMetrics = ctx.measureText(testChar);
            final double charWidth = textMetrics?.width.toDouble() ?? 0.0;
            if (charWidth > safeMaxWidth) {
              if (tempWord.isNotEmpty) {
                lines.add(tempWord);
                tempWord = word[j];
              } else {
                // إذا كان الحرف وحده أعرض من العرض، نضيفه على أي حال
                lines.add(word[j]);
                tempWord = '';
              }
            } else {
              tempWord = testChar;
            }
          }
          if (tempWord.isNotEmpty) {
            currentLine = tempWord;
          }
        } else {
          // أضف السطر الحالي وابدأ سطرًا جديدًا بالكلمة الحالية
          lines.add(currentLine);
          currentLine = word;
        }
      }
    }

    if (currentLine.isNotEmpty) {
      lines.add(currentLine);
    }

    return lines;
  }

  static String _getArabicDayName(DateTime date) {
    const days = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد'
    ];
    return days[date.weekday - 1];
  }

  static String _formatDate(DateTime date) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _getGradeArabic(int grade, EducationLevel educationLevel) {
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

  static String _generateFormalFilename(dynamic data, String type) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    if (data is AggregatedHomework) {
      return '${type}_ابتدائي_${data.displayName}_$timestamp.png';
    } else if (data is AggregatedWeeklyPlan) {
      return '${type}_ابتدائي_${data.displayName}_$timestamp.png';
    }
    return '${type}_ابتدائي_$timestamp.png';
  }

  static void _downloadCanvas(html.CanvasElement canvas, String filename) {
    try {
      canvas.toBlob().then((blob) {
        final url = html.Url.createObjectUrlFromBlob(blob);
        (html.AnchorElement(href: url)..setAttribute('download', filename))
            .click();
        html.Url.revokeObjectUrl(url);
      });
    } catch (e) {
      final dataUrl = canvas.toDataUrl('image/png');
      (html.AnchorElement(href: dataUrl)..setAttribute('download', filename))
          .click();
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

  /// رسم صف واحد من البيانات بشكل رسمي
  static void _drawFormalTableRow(
    html.CanvasRenderingContext2D ctx,
    _FormalTableRowData row,
    double rowY,
    int rowIndex,
    double tableStartX,
    double lessonColumnWidth,
    double subjectColumnWidth,
    double periodColumnWidth,
    double dataRowHeight,
    String textColor,
  ) {
    final textY = rowY + dataRowHeight / 2 + 5;

    // خلفية بيضاء
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(
        tableStartX,
        rowY,
        lessonColumnWidth + subjectColumnWidth + periodColumnWidth + 80,
        dataRowHeight);

    ctx.fillStyle = textColor;
    ctx.font = 'bold 15px $fontFamily';
    ctx.textAlign = 'center';

    // رسم الدرس
    if (row.lesson.isNotEmpty) {
      ctx.fillStyle = textColor;
      ctx.font = 'bold 15px $fontFamily';
      ctx.textAlign = 'right';
      final lessonX = tableStartX + lessonColumnWidth - 10;
      ctx.fillText(row.lesson, lessonX, textY);
    }

    // رسم المادة
    if (row.subject.isNotEmpty) {
      ctx.fillStyle = textColor;
      ctx.font = 'bold 15px $fontFamily';
      ctx.textAlign = 'center';
      ctx.fillText(row.subject,
          tableStartX + lessonColumnWidth + subjectColumnWidth / 2, textY);
    }

    // رسم رقم الحصة بالعربية
    ctx.fillStyle = textColor;
    ctx.font = 'bold 15px $fontFamily';
    ctx.textAlign = 'center';
    final periodArabic = _getPeriodArabic(row.period);
    ctx.fillText(
        periodArabic,
        tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth / 2,
        textY);
  }

  /// تحويل رقم الحصة إلى النص العربي المقابل
  static String _getPeriodArabic(int period) {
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
      case 7:
        return 'السابعة';
      case 8:
        return 'الثامنة';
      default:
        return '$period';
    }
  }

  /// رسم جميع الخطوط والحدود للجدول بشكل رسمي
  static void _drawFormalTableBorders(
    html.CanvasRenderingContext2D ctx,
    AggregatedWeeklyPlan aggregatedPlan,
    double tableStartX,
    double tableStartY,
    double tableWidth,
    double tableHeight,
    double headerRowHeight,
    double dataRowHeight,
    double lessonColumnWidth,
    double subjectColumnWidth,
    double periodColumnWidth,
    String borderColor,
  ) {
    ctx.strokeStyle = borderColor;
    ctx.lineWidth = 2;

    // رسم الحدود الخارجية للجدول
    ctx.strokeRect(tableStartX, tableStartY, tableWidth, tableHeight);

    // خط تحت العناوين
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(tableStartX, tableStartY + headerRowHeight);
    ctx.lineTo(tableStartX + tableWidth, tableStartY + headerRowHeight);
    ctx.stroke();

    // رسم الخطوط الأفقية بين الحصص
    double currentY = tableStartY + headerRowHeight;

    final weekDays = [
      WeekDay.sunday,
      WeekDay.monday,
      WeekDay.tuesday,
      WeekDay.wednesday,
      WeekDay.thursday
    ];

    for (int dayIndex = 0; dayIndex < weekDays.length; dayIndex++) {
      const periodsCount = 6;

      // رسم خط عريض فاصل بين الأيام
      if (dayIndex > 0) {
        ctx.lineWidth = 3.0;
        ctx.beginPath();
        ctx.moveTo(tableStartX, currentY);
        ctx.lineTo(tableStartX + tableWidth, currentY);
        ctx.stroke();
      }

      // رسم الخطوط بين الحصص داخل اليوم الواحد
      ctx.lineWidth = 0.8;
      for (int period = 1; period < periodsCount; period++) {
        currentY += dataRowHeight;
        ctx.beginPath();
        ctx.moveTo(tableStartX, currentY);
        ctx.lineTo(
            tableStartX +
                lessonColumnWidth +
                subjectColumnWidth +
                periodColumnWidth,
            currentY);
        ctx.stroke();
      }

      currentY += dataRowHeight;
    }

    // رسم الخطوط العمودية بين الأعمدة
    ctx.lineWidth = 1.5;

    // خط بين عمود الدرس وعمود المادة
    double columnX = tableStartX + lessonColumnWidth;
    ctx.beginPath();
    ctx.moveTo(columnX, tableStartY);
    ctx.lineTo(columnX, tableStartY + tableHeight);
    ctx.stroke();

    // خط بين عمود المادة وعمود الحصة
    columnX += subjectColumnWidth;
    ctx.beginPath();
    ctx.moveTo(columnX, tableStartY);
    ctx.lineTo(columnX, tableStartY + tableHeight);
    ctx.stroke();

    // خط بين عمود الحصة وعمود اليوم
    columnX += periodColumnWidth;
    ctx.beginPath();
    ctx.moveTo(columnX, tableStartY);
    ctx.lineTo(columnX, tableStartY + tableHeight);
    ctx.stroke();
  }

  /// رسم أسماء الأيام طولياً بشكل رسمي
  static void _drawFormalVerticalDayNames(
    html.CanvasRenderingContext2D ctx,
    List<_FormalTableRowData> tableRows,
    double tableStartX,
    double tableStartY,
    double headerRowHeight,
    double dataRowHeight,
    double lessonColumnWidth,
    double subjectColumnWidth,
    double periodColumnWidth,
    double dayColumnWidth,
    String textColor,
  ) {
    ctx.save();
    ctx.fillStyle = textColor;
    ctx.font = 'bold 17px $fontFamily';
    ctx.textAlign = 'center';

    // تجميع الصفوف حسب اليوم
    final Map<String, List<int>> dayRowIndices = {};
    for (int i = 0; i < tableRows.length; i++) {
      final dayName = tableRows[i].day;
      if (!dayRowIndices.containsKey(dayName)) {
        dayRowIndices[dayName] = [];
      }
      dayRowIndices[dayName]!.add(i);
    }

    // رسم اسم كل يوم في وسط مجموعة حصصه
    for (final entry in dayRowIndices.entries) {
      final dayName = entry.key;
      final rowIndices = entry.value;
      if (rowIndices.isNotEmpty) {
        final firstRowIndex = rowIndices.first;
        final lastRowIndex = rowIndices.last;
        final startY =
            tableStartY + headerRowHeight + (firstRowIndex * dataRowHeight);
        final endY = tableStartY +
            headerRowHeight +
            ((lastRowIndex + 1) * dataRowHeight);
        final centerY = (startY + endY) / 2;

        final centerX = tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth +
            dayColumnWidth / 2;

        // رسم خلفية شفافة لاسم اليوم
        ctx.fillStyle = 'rgba(255, 255, 255, 0.8)';
        const textWidth = 70.0;
        final textHeight = endY - startY;
        ctx.fillRect(centerX - textWidth / 2, startY, textWidth, textHeight);

        // رسم النص
        ctx.fillStyle = textColor;
        ctx.font = 'bold 19px $fontFamily';
        ctx.textAlign = 'center';

        ctx.translate(centerX, centerY);
        ctx.rotate(-math.pi / 2);
        ctx.fillText(dayName, 0, 0);
        ctx.setTransform(1, 0, 0, 1, 0, 0);
      }
    }
    ctx.restore();
  }
}

/// فئة لتمثيل صف في الجدول
class _FormalTableRowData {
  final String day;
  final int period;
  final String subject;
  final String lesson;
  final bool isFirstPeriodOfDay;

  _FormalTableRowData({
    required this.day,
    required this.period,
    required this.subject,
    required this.lesson,
    required this.isFirstPeriodOfDay,
  });
}
