import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/aggregated_homework_model.dart';
import '../models/aggregated_weekly_plan_model.dart';

/// خدمة تصدير محسنة للقوالب مع التنسيق الجديد
class ImprovedTemplateExportService {
  static const String homeworkTemplatePath =
      'assets/templates/homework temp.jpeg';
  static const String weeklyPlanTemplatePath =
      'assets/templates/plane temp.jpeg';

  // إعدادات التصدير
  static const int maxHomeworksPerTemplate = 6;
  static const double canvasWidth = 800;
  static const double canvasHeight = 1200;
  static const double margin = 20;
  static const double lineHeight = 25;
  static const String fontFamily = 'Cairo';

  /// تصدير الواجبات المجمعة مع تقسيم على قوالب متعددة
  static Future<void> exportAggregatedHomeworksWithSplit(
    AggregatedHomework aggregatedHomework,
  ) async {
    try {
      final homeworks = aggregatedHomework.homeworks;

      if (homeworks.isEmpty) {
        throw Exception('لا توجد واجبات للتصدير');
      }

      // تقسيم الواجبات على قوالب متعددة
      final templateCount = (homeworks.length / maxHomeworksPerTemplate).ceil();

      for (int templateIndex = 0;
          templateIndex < templateCount;
          templateIndex++) {
        final startIndex = templateIndex * maxHomeworksPerTemplate;
        final endIndex =
            (startIndex + maxHomeworksPerTemplate).clamp(0, homeworks.length);
        final templateHomeworks = homeworks.sublist(startIndex, endIndex);

        await _exportHomeworkTemplate(
          aggregatedHomework,
          templateHomeworks,
          templateIndex + 1,
          templateCount,
        );
      }
    } catch (e) {
      throw Exception('خطأ في تصدير الواجبات: $e');
    }
  }

  /// تصدير قالب واجبات واحد بالتصميم الجديد
  static Future<void> _exportHomeworkTemplate(
    AggregatedHomework aggregatedHomework,
    List<HomeworkModel> homeworks,
    int templateNumber,
    int totalTemplates,
  ) async {
    // إنشاء canvas بحجم A4 تقريباً
    const int templateWidth = 800;
    const int templateHeight = 1100;

    final canvas = html.CanvasElement(
      width: templateWidth,
      height: templateHeight,
    );
    final ctx = canvas.context2D;

    // خلفية بيضاء
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, templateWidth, templateHeight);

    // رسم التصميم الهندسي المطلوب
    await _drawGeometricHeader(ctx, templateWidth, aggregatedHomework);

    // تعيين الخط العربي
    ctx.font = '16px $fontFamily';
    ctx.fillStyle = '#000000';
    ctx.textAlign = 'right';

    const double currentY = 280; // بداية المحتوى بعد الهيدر

    // رسم الواجبات في شكل بطاقات
    await _drawHomeworkCards(ctx, templateWidth, homeworks, currentY);

    // رسم التذييل
    await _drawNewFooter(
        ctx, templateWidth, templateHeight, aggregatedHomework.displayName);

    // تحميل الملف
    final filename = _generateHomeworkFilename(
        aggregatedHomework, templateNumber, totalTemplates);
    _downloadCanvas(canvas, filename);
  }

  /// رسم التذييل الجديد
  static Future<void> _drawNewFooter(
    html.CanvasRenderingContext2D ctx,
    int templateWidth,
    int templateHeight,
    String className,
  ) async {
    const footerHeight = 80;
    final footerY = templateHeight - footerHeight;

    // رسم الشكل الهندسي السفلي
    ctx.fillStyle = '#1976D2';
    ctx.beginPath();
    ctx.moveTo(0, footerY + 20);
    ctx.lineTo(templateWidth * 0.3, footerY);
    ctx.lineTo(templateWidth, footerY);
    ctx.lineTo(templateWidth, templateHeight);
    ctx.lineTo(0, templateHeight);
    ctx.closePath();
    ctx.fill();

    // النص في التذييل
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 18px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText('مدير المدرسة', templateWidth - 30, footerY + 35);
    ctx.font = 'bold 24px $fontFamily';
    ctx.fillText('محمد نصر الدين', templateWidth - 30, footerY + 60);
  }

  /// تصدير الخطة الأسبوعية المجمعة بالتنسيق الجديد
  static Future<void> exportAggregatedWeeklyPlanAsTable(
    AggregatedWeeklyPlan aggregatedPlan,
  ) async {
    try {
      // إنشاء canvas
      final canvas = html.CanvasElement(
        width: canvasWidth.toInt(),
        height: canvasHeight.toInt(),
      );
      final ctx = canvas.context2D;

      // تعيين الخلفية البيضاء
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);

      // تعيين الخط
      ctx.font = '16px $fontFamily';
      ctx.fillStyle = '#000000';
      ctx.textAlign = 'right';

      double currentY = margin + 30;

      // رسم العنوان الرئيسي
      ctx.font = 'bold 24px $fontFamily';
      ctx.fillText(
        'الخطة الأسبوعية - ${aggregatedPlan.displayName}',
        canvasWidth - margin,
        currentY,
      );
      currentY += 40;

      // رسم رقم الأسبوع
      ctx.font = '16px $fontFamily';
      ctx.fillText(
        'الأسبوع رقم: ${aggregatedPlan.weekNumber}',
        canvasWidth - margin,
        currentY,
      );
      currentY += 30;

      // رسم خط فاصل
      ctx.strokeStyle = '#000000';
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(margin, currentY);
      ctx.lineTo(canvasWidth - margin, currentY);
      ctx.stroke();
      currentY += 30;

      // رسم رؤوس الجدول
      currentY = _drawTableHeaders(ctx, currentY);

      // رسم محتوى الجدول
      currentY = _drawWeeklyPlanTable(ctx, aggregatedPlan, currentY);

      // تحميل الملف
      final filename = _generateWeeklyPlanFilename(aggregatedPlan);
      _downloadCanvas(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير الخطة الأسبوعية: $e');
    }
  }

  /// رسم رؤوس الجدول
  static double _drawTableHeaders(
      html.CanvasRenderingContext2D ctx, double startY) {
    final headers = ['اليوم', 'الحصة', 'المادة وموضوع الدرس'];
    final columnWidths = [120.0, 80.0, 400.0];
    double currentX = canvasWidth - margin;

    ctx.font = 'bold 16px $fontFamily';
    ctx.fillStyle = '#000000';

    // رسم خلفية رؤوس الجدول
    ctx.fillStyle = '#F0F0F0';
    ctx.fillRect(margin, startY - 5, canvasWidth - 2 * margin, 30);

    ctx.fillStyle = '#000000';

    for (int i = 0; i < headers.length; i++) {
      currentX -= columnWidths[i];
      ctx.fillText(headers[i], currentX + columnWidths[i] - 10, startY + 15);

      // رسم خط عمودي
      ctx.strokeStyle = '#000000';
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.moveTo(currentX, startY - 5);
      ctx.lineTo(currentX, startY + 25);
      ctx.stroke();
    }

    // رسم الحدود
    ctx.strokeRect(margin, startY - 5, canvasWidth - 2 * margin, 30);

    return startY + 35;
  }

  /// رسم جدول الخطة الأسبوعية
  static double _drawWeeklyPlanTable(
    html.CanvasRenderingContext2D ctx,
    AggregatedWeeklyPlan aggregatedPlan,
    double startY,
  ) {
    double currentY = startY;
    final columnWidths = [120.0, 80.0, 400.0];

    ctx.font = '14px $fontFamily';

    // ترتيب الأيام والحصص
    final orderedDays = [
      WeekDay.sunday,
      WeekDay.monday,
      WeekDay.tuesday,
      WeekDay.wednesday,
      WeekDay.thursday,
    ];

    for (final day in orderedDays) {
      final daySchedule = aggregatedPlan.schedule[day] ?? {};

      if (daySchedule.isEmpty) continue;

      final sortedPeriods = daySchedule.keys.toList()..sort();

      for (final period in sortedPeriods) {
        final entry = daySchedule[period]!;

        // رسم صف الجدول
        double currentX = canvasWidth - margin;

        // اليوم
        currentX -= columnWidths[0];
        ctx.fillText(
            _getDayArabic(day), currentX + columnWidths[0] - 10, currentY + 15);

        // الحصة
        currentX -= columnWidths[1];
        ctx.fillText(
            period.toString(), currentX + columnWidths[1] - 10, currentY + 15);

        // المادة وموضوع الدرس
        currentX -= columnWidths[2];
        final subjectAndTopic = '${entry.subject} - ${entry.lessonTopic}';
        ctx.fillText(
            subjectAndTopic, currentX + columnWidths[2] - 10, currentY + 15);

        // رسم حدود الصف
        ctx.strokeStyle = '#CCCCCC';
        ctx.lineWidth = 1;
        ctx.strokeRect(margin, currentY, canvasWidth - 2 * margin, 25);

        // رسم خطوط عمودية
        double lineX = canvasWidth - margin;
        for (int i = 0; i < columnWidths.length - 1; i++) {
          lineX -= columnWidths[i];
          ctx.beginPath();
          ctx.moveTo(lineX, currentY);
          ctx.lineTo(lineX, currentY + 25);
          ctx.stroke();
        }

        currentY += 25;
      }
    }

    return currentY;
  }

  /// تنسيق التاريخ
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// الحصول على اسم اليوم بالعربية
  static String _getDayArabic(WeekDay day) {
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

  /// إنشاء اسم ملف الواجبات
  static String _generateHomeworkFilename(
    AggregatedHomework aggregatedHomework,
    int templateNumber,
    int totalTemplates,
  ) {
    final date = _formatDate(aggregatedHomework.aggregationDate);
    final suffix =
        totalTemplates > 1 ? '_قالب_${templateNumber}_من_$totalTemplates' : '';
    return 'واجبات_يومية_${aggregatedHomework.displayName}_$date$suffix.png';
  }

  /// إنشاء اسم ملف الخطة الأسبوعية
  static String _generateWeeklyPlanFilename(
      AggregatedWeeklyPlan aggregatedPlan) {
    return 'خطة_أسبوعية_${aggregatedPlan.displayName}_أسبوع_${aggregatedPlan.weekNumber}.png';
  }

  /// رسم التصميم الهندسي للهيدر
  static Future<void> _drawGeometricHeader(
    html.CanvasRenderingContext2D ctx,
    int templateWidth,
    AggregatedHomework aggregatedHomework,
  ) async {
    // رسم الشكل الهندسي الأزرق
    ctx.fillStyle = '#1976D2';
    ctx.beginPath();
    ctx.moveTo(0, 0);
    ctx.lineTo(templateWidth * 0.7, 0);
    ctx.lineTo(templateWidth * 0.8, 80);
    ctx.lineTo(0, 200);
    ctx.closePath();
    ctx.fill();

    // رسم الشكل البرتقالي
    ctx.fillStyle = '#FF9800';
    ctx.beginPath();
    ctx.moveTo(templateWidth * 0.65, 0);
    ctx.lineTo(templateWidth, 0);
    ctx.lineTo(templateWidth, 120);
    ctx.lineTo(templateWidth * 0.75, 120);
    ctx.closePath();
    ctx.fill();

    // النص الأبيض على الخلفية الزرقاء
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 24px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText('الفصل الدراسي الأول', templateWidth * 0.65 - 20, 40);
    ctx.font = 'bold 32px $fontFamily';
    ctx.fillText('هـ ١٤٤٧', templateWidth * 0.65 - 20, 80);

    // النص على الخلفية البرتقالية
    ctx.fillStyle = '#1976D2';
    ctx.font = 'bold 20px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText('متوسطة وثانوية', templateWidth - 20, 35);
    ctx.fillText('نجد الشمال الأهلية', templateWidth - 20, 65);

    // العنوان الرئيسي
    ctx.fillStyle = '#1976D2';
    ctx.font = 'bold 36px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText('تقرير بما تم دراسته', templateWidth / 2, 160);

    // معلومات الفصل والتاريخ
    ctx.fillStyle = '#1976D2';
    ctx.font = 'bold 20px $fontFamily';
    ctx.textAlign = 'center';
    final classInfo =
        'الصف: ${aggregatedHomework.displayName} | ${_formatDate(aggregatedHomework.aggregationDate)}';
    ctx.fillText(classInfo, templateWidth / 2, 200);

    // رسم الشعار (دائرة بسيطة كبديل)
    ctx.fillStyle = '#FF9800';
    ctx.beginPath();
    ctx.arc(templateWidth - 80, 60, 30, 0, 2 * 3.14159);
    ctx.fill();

    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 16px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText('🏫', templateWidth - 80, 68);
  }

  /// رسم بطاقات الواجبات بالتصميم الجديد
  static Future<void> _drawHomeworkCards(
    html.CanvasRenderingContext2D ctx,
    int templateWidth,
    List<HomeworkModel> homeworks,
    double startY,
  ) async {
    const double cardWidth = 350;
    const double cardHeight = 200;
    const double cardSpacing = 20;
    const double marginX = 30;

    // حساب عدد الأعمدة (2 عمود)
    const int columns = 2;
    double currentX = marginX;
    double currentY = startY;

    for (int i = 0; i < homeworks.length; i++) {
      final homework = homeworks[i];
      final column = i % columns;

      if (column == 0) {
        currentX = marginX;
      } else {
        currentX = marginX + cardWidth + cardSpacing;
      }

      // رسم بطاقة الواجب
      await _drawSingleHomeworkCard(
          ctx, homework, currentX, currentY, cardWidth, cardHeight);

      // الانتقال للصف التالي بعد كل عمودين
      if (column == columns - 1) {
        currentY += cardHeight + cardSpacing;
      }
    }
  }

  /// رسم بطاقة واجب واحدة
  static Future<void> _drawSingleHomeworkCard(
    html.CanvasRenderingContext2D ctx,
    HomeworkModel homework,
    double x,
    double y,
    double width,
    double height,
  ) async {
    final subjectColor = _getSubjectColor(homework.subject);

    // رسم خلفية البطاقة
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(x, y, width, height);

    // رسم إطار ملون
    ctx.strokeStyle = subjectColor;
    ctx.lineWidth = 3;
    ctx.strokeRect(x, y, width, height);

    // رسم شريط علوي ملون
    ctx.fillStyle = subjectColor;
    ctx.fillRect(x, y, width, 40);

    // اسم المادة
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 18px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText('📚 ${homework.subject}', x + width - 15, y + 25);

    // رقم الصفحة
    ctx.fillStyle = '#000000';
    ctx.font = '14px $fontFamily';
    ctx.textAlign = 'right';
    final pageText = homework.pageNumber != null
        ? '📄 الصفحة: ${homework.pageNumber}'
        : '📄 بدون صفحة';
    ctx.fillText(pageText, x + width - 15, y + 65);

    // موضوع الدرس
    ctx.fillText('📖 الموضوع: ${homework.lessonTopic}', x + width - 15, y + 85);

    // نص الواجب
    ctx.fillStyle = '#FF9800';
    ctx.fillRect(x + 10, y + 100, width - 20, 60);

    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 14px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText('✏️ الواجب:', x + width - 15, y + 120);

    // تقسيم نص الواجب إلى أسطر
    final homeworkLines = _wrapText(homework.homeworkText, 40);
    for (int i = 0; i < homeworkLines.length && i < 2; i++) {
      ctx.fillText(homeworkLines[i], x + width - 15, y + 140 + (i * 15));
    }

    // معلومات المعلم
    ctx.fillStyle = '#4CAF50';
    ctx.fillRect(x + 10, y + height - 30, width - 20, 25);

    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 12px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText(
        '👨‍🏫 ${homework.teacherName}', x + width - 15, y + height - 12);
  }

  /// الحصول على لون المادة
  static String _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'رياضيات':
      case 'mathematics':
        return '#2196F3'; // أزرق
      case 'عربي':
      case 'arabic':
        return '#4CAF50'; // أخضر
      case 'إنجليزي':
      case 'english':
        return '#FF9800'; // برتقالي
      case 'علوم':
      case 'science':
        return '#9C27B0'; // بنفسجي
      case 'تاريخ':
      case 'history':
        return '#795548'; // بني
      case 'جغرافيا':
      case 'geography':
        return '#607D8B'; // رمادي مزرق
      case 'دين':
      case 'religion':
        return '#8BC34A'; // أخضر فاتح
      case 'فيزياء':
      case 'physics':
        return '#E91E63'; // وردي
      case 'كيمياء':
      case 'chemistry':
        return '#00BCD4'; // سماوي
      case 'أحياء':
      case 'biology':
        return '#CDDC39'; // أخضر ليموني
      default:
        return '#757575'; // رمادي افتراضي
    }
  }

  /// تقسيم النص إلى أسطر
  static List<String> _wrapText(String text, int maxLength) {
    if (text.length <= maxLength) return [text];

    final List<String> lines = [];
    final words = text.split(' ');
    String currentLine = '';

    for (final word in words) {
      if ((currentLine + word).length <= maxLength) {
        currentLine += (currentLine.isEmpty ? '' : ' ') + word;
      } else {
        if (currentLine.isNotEmpty) {
          lines.add(currentLine);
          currentLine = word;
        } else {
          lines.add(word.substring(0, maxLength));
          currentLine = word.substring(maxLength);
        }
      }
    }

    if (currentLine.isNotEmpty) {
      lines.add(currentLine);
    }

    return lines;
  }

  /// تحميل الـ canvas كملف
  static void _downloadCanvas(html.CanvasElement canvas, String filename) {
    try {
      // محاولة استخدام toBlob أولاً
      canvas.toBlob().then((blob) {
        final url = html.Url.createObjectUrlFromBlob(blob);
        (html.AnchorElement(href: url)..setAttribute('download', filename))
            .click();
        html.Url.revokeObjectUrl(url);
      }).catchError((error) {
        print('خطأ في toBlob، استخدام toDataUrl بدلاً منه: $error');
        _downloadCanvasAsDataUrl(canvas, filename);
      });
    } catch (e) {
      print('خطأ في تحميل Canvas، استخدام الطريقة البديلة: $e');
      _downloadCanvasAsDataUrl(canvas, filename);
    }
  }

  /// طريقة بديلة لتحميل Canvas باستخدام DataUrl
  static void _downloadCanvasAsDataUrl(
      html.CanvasElement canvas, String filename) {
    try {
      final dataUrl = canvas.toDataUrl('image/png');
      (html.AnchorElement(href: dataUrl)..setAttribute('download', filename))
          .click();
    } catch (e) {
      print('خطأ في تحميل Canvas كـ DataUrl: $e');
      throw Exception('فشل في تصدير الصورة: $e');
    }
  }
}
