import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import 'package:flutter/services.dart';
import '../models/aggregated_homework_model.dart';
import '../models/homework_model.dart';

/// خدمة تصدير متقدمة للواجبات على القالب مع مواضع محددة
class AdvancedTemplateExportService {
  static const String fontFamily = 'Arial, sans-serif';

  // إعدادات القالب
  static const int templateWidth = 794;
  static const int templateHeight = 1123;

  // مواضع العناصر على القالب
  static const double classNameX = 400;
  static const double classNameY = 120;
  static const double dateX = 400;
  static const double dateY = 150;

  // منطقة الواجبات
  static const double homeworkStartY = 200;
  static const double homeworkEndY = 950;
  static const double homeworkMarginX = 60;

  // أبعاد الأقسام
  static const double sectionTitleHeight = 50;
  static const double sectionMargin = 20;
  static const double sectionPadding = 15;

  /// تصدير الواجبات على القالب مع تخطيط محسن
  static Future<void> exportHomeworkWithAdvancedLayout(
    AggregatedHomework aggregatedHomework,
  ) async {
    try {
      // تحديد الواجبات
      final homeworks = aggregatedHomework.homeworks;
      if (homeworks.isEmpty) {
        throw Exception('لا توجد واجبات للتصدير');
      }

      // إنشاء canvas
      final canvas = html.CanvasElement(
        width: templateWidth,
        height: templateHeight,
      );
      final ctx = canvas.context2D;

      // تحميل القالب
      await _loadAndDrawTemplate(ctx);

      // رسم معلومات الفصل
      _drawClassInformation(ctx, aggregatedHomework);

      // رسم الواجبات مقسمة حسب النوع
      _drawHomeworksWithSmartLayout(ctx, homeworks);

      // تحميل الملف
      final filename = _generateAdvancedFilename(aggregatedHomework);
      _downloadCanvas(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير الواجبات: $e');
    }
  }

  /// تحميل ورسم القالب
  static Future<void> _loadAndDrawTemplate(
      html.CanvasRenderingContext2D ctx) async {
    try {
      // تحميل الصورة من assets باستخدام rootBundle
      final byteData =
          await rootBundle.load('assets/templates/homework temp.jpeg');
      final bytes = byteData.buffer.asUint8List();
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);

      final img = html.ImageElement();
      final loadCompleter = Completer<void>();

      img.onLoad.listen((_) {
        try {
          ctx.drawImageScaled(
              img, 0, 0, templateWidth.toDouble(), templateHeight.toDouble());
          html.Url.revokeObjectUrl(url);
          loadCompleter.complete();
        } catch (e) {
          html.Url.revokeObjectUrl(url);
          _drawFallbackBackground(ctx);
          loadCompleter.complete();
        }
      });

      img.onError.listen((_) {
        html.Url.revokeObjectUrl(url);
        _drawFallbackBackground(ctx);
        loadCompleter.complete();
      });

      img.src = url;

      await loadCompleter.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          html.Url.revokeObjectUrl(url);
          _drawFallbackBackground(ctx);
        },
      );
    } catch (e) {
      print('خطأ في تحميل القالب: $e');
      _drawFallbackBackground(ctx);
    }
  }

  /// رسم خلفية بديلة
  static void _drawFallbackBackground(html.CanvasRenderingContext2D ctx) {
    // خلفية بيضاء
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, templateWidth, templateHeight);

    // إطار
    ctx.strokeStyle = '#000000';
    ctx.lineWidth = 2;
    ctx.strokeRect(10, 10, templateWidth - 20, templateHeight - 20);

    // عنوان بديل
    ctx.fillStyle = '#000000';
    ctx.font = 'bold 24px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText('واجبات يومية', templateWidth / 2, 60);
  }

  /// رسم معلومات الفصل
  static void _drawClassInformation(
    html.CanvasRenderingContext2D ctx,
    AggregatedHomework aggregatedHomework,
  ) {
    // إعداد النص
    ctx.fillStyle = '#000000';
    ctx.textAlign = 'center';

    // اسم الفصل
    ctx.font = 'bold 20px $fontFamily';
    ctx.fillText(
      aggregatedHomework.displayName,
      classNameX,
      classNameY,
    );

    // التاريخ
    ctx.font = '16px $fontFamily';
    ctx.fillText(
      _formatDate(aggregatedHomework.aggregationDate),
      dateX,
      dateY,
    );
  }

  /// رسم الواجبات بتخطيط مقسم إلى أقسام
  static void _drawHomeworksWithSmartLayout(
    html.CanvasRenderingContext2D ctx,
    List<HomeworkModel> homeworks,
  ) {
    // تصنيف الواجبات حسب النوع
    final grammarHomeworks =
        homeworks.where((h) => h.type == HomeworkType.grammar).toList();
    final conversationHomeworks =
        homeworks.where((h) => h.type == HomeworkType.conversation).toList();
    final readingHomeworks =
        homeworks.where((h) => h.type == HomeworkType.reading).toList();

    double currentY = homeworkStartY;

    // رسم قسم الواجبات (القواعد والاستماع)
    currentY =
        _drawSection(ctx, 'الواجبات', grammarHomeworks, currentY, '#1E88E5');

    // رسم قسم المحادثة
    currentY = _drawSection(ctx, 'تمرين المحادثة (Conversation)',
        conversationHomeworks, currentY, '#FFC107');

    // رسم قسم القراءة
    _drawSection(ctx, 'القراءة', readingHomeworks, currentY, '#4CAF50');
  }

  /// رسم قسم واحد مع عنوانه
  static double _drawSection(
    html.CanvasRenderingContext2D ctx,
    String title,
    List<HomeworkModel> sectionHomeworks,
    double startY,
    String titleColor,
  ) {
    // حساب المساحة المتاحة للقسم
    const totalSections = 3;
    const sectionHeight = (homeworkEndY - homeworkStartY) / totalSections;

    // رسم عنوان القسم
    ctx.fillStyle = titleColor;
    ctx.fillRect(homeworkMarginX, startY, templateWidth - 2 * homeworkMarginX,
        sectionTitleHeight);

    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 18px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(title, templateWidth / 2, startY + 30);

    // رسم واجبات القسم
    double contentY = startY + sectionTitleHeight + sectionPadding;
    const availableHeight =
        sectionHeight - sectionTitleHeight - 2 * sectionPadding;

    if (sectionHomeworks.isEmpty) {
      ctx.fillStyle = '#000000';
      ctx.font = '14px $fontFamily';
      ctx.textAlign = 'right';
      ctx.fillText(
          'لا توجد واجبات', templateWidth - homeworkMarginX, contentY + 20);
    } else {
      final itemHeight = availableHeight / sectionHomeworks.length;
      for (int i = 0; i < sectionHomeworks.length; i++) {
        _drawHomeworkItem(
            ctx, sectionHomeworks[i], contentY, itemHeight - 10, i + 1);
        contentY += itemHeight;
      }
    }

    return startY + sectionHeight;
  }

  /// رسم عنصر واجب واحد
  static void _drawHomeworkItem(
    html.CanvasRenderingContext2D ctx,
    HomeworkModel homework,
    double y,
    double height,
    int index,
  ) {
    // خلفية العنصر بلون فاتح
    ctx.fillStyle = '#F5F5F5';
    ctx.fillRect(homeworkMarginX + 10, y,
        templateWidth - 2 * homeworkMarginX - 20, height);

    // إطار العنصر
    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    ctx.strokeRect(homeworkMarginX + 10, y,
        templateWidth - 2 * homeworkMarginX - 20, height);

    // إعداد النص
    ctx.fillStyle = '#000000';
    ctx.textAlign = 'right';

    // رقم الواجب في دائرة
    _drawHomeworkNumber(ctx, index, homeworkMarginX + 30, y + 20);

    // معلومات المادة
    ctx.font = 'bold 16px $fontFamily';
    ctx.fillText(
      homework.subject,
      templateWidth - homeworkMarginX - 20,
      y + 25,
    );

    // موضوع الدرس
    ctx.font = '14px $fontFamily';
    ctx.fillText(
      'الموضوع: ${homework.lessonTopic}',
      templateWidth - homeworkMarginX - 20,
      y + 50,
    );

    // رقم الصفحة
    ctx.font = '12px $fontFamily';
    final pageText =
        homework.pageNumber != null ? 'ص ${homework.pageNumber}' : 'بدون ص';
    ctx.fillText(
      pageText,
      templateWidth - homeworkMarginX - 20,
      y + 70,
    );

    // نص الواجب
    _drawHomeworkText(ctx, homework.homeworkText, y + 90, height - 110);

    // اسم المعلم
    ctx.font = '10px $fontFamily';
    ctx.fillStyle = '#666666';
    ctx.fillText(
      homework.teacherName,
      templateWidth - homeworkMarginX - 20,
      y + height - 15,
    );
  }

  /// رسم رقم الواجب في دائرة
  static void _drawHomeworkNumber(
    html.CanvasRenderingContext2D ctx,
    int number,
    double x,
    double y,
  ) {
    // رسم الدائرة
    ctx.fillStyle = '#4CAF50';
    ctx.beginPath();
    ctx.arc(x, y, 15, 0, 2 * 3.14159);
    ctx.fill();

    // رسم الرقم
    ctx.fillStyle = '#FFFFFF';
    ctx.font = 'bold 14px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(number.toString(), x, y + 5);
  }

  /// رسم نص الواجب مع تقسيم الأسطر
  static void _drawHomeworkText(
    html.CanvasRenderingContext2D ctx,
    String text,
    double startY,
    double maxHeight,
  ) {
    ctx.fillStyle = '#000000';
    ctx.font = '12px $fontFamily';
    ctx.textAlign = 'right';

    // تقسيم النص إلى أسطر
    final lines = _wrapText(text, 70);
    const lineHeight = 16;
    final maxLines = (maxHeight / lineHeight).floor();

    for (int i = 0; i < lines.length && i < maxLines; i++) {
      ctx.fillText(
        lines[i],
        templateWidth - homeworkMarginX - 20,
        startY + (i * lineHeight),
      );
    }

    // إضافة "..." إذا كان النص طويل
    if (lines.length > maxLines) {
      ctx.fillText(
        '...',
        templateWidth - homeworkMarginX - 20,
        startY + (maxLines * lineHeight),
      );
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

  /// تنسيق التاريخ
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

  /// إنشاء اسم ملف متقدم
  static String _generateAdvancedFilename(
      AggregatedHomework aggregatedHomework) {
    final date = DateTime.now();
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return 'واجبات_${aggregatedHomework.displayName}_$dateStr.png';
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
