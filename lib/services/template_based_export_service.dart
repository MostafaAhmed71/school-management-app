import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import '../models/aggregated_homework_model.dart';
import '../models/homework_model.dart';

/// خدمة تصدير الواجبات باستخدام القالب المحدد
class TemplateBasedExportService {
  static const String fontFamily = 'Arial, sans-serif';

  /// تصدير الواجبات على القالب المحدد (حد أقصى 6 واجبات)
  static Future<void> exportHomeworkOnTemplate(
    AggregatedHomework aggregatedHomework,
  ) async {
    try {
      // تحديد الواجبات (حد أقصى 6)
      final homeworks = aggregatedHomework.homeworks.take(6).toList();

      if (homeworks.isEmpty) {
        throw Exception('لا توجد واجبات للتصدير');
      }

      // إنشاء canvas بحجم A4
      const int canvasWidth = 794; // A4 width at 96 DPI
      const int canvasHeight = 1123; // A4 height at 96 DPI

      final canvas = html.CanvasElement(
        width: canvasWidth,
        height: canvasHeight,
      );
      final ctx = canvas.context2D;

      // تحميل القالب كخلفية
      await _loadTemplateBackground(ctx, canvasWidth, canvasHeight);

      // رسم معلومات الفصل والتاريخ
      await _drawClassInfo(ctx, aggregatedHomework, canvasWidth);

      // رسم الواجبات على القالب
      await _drawHomeworksOnTemplate(ctx, homeworks, canvasWidth, canvasHeight);

      // تحميل الملف
      final filename = _generateFilename(aggregatedHomework);
      _downloadCanvas(canvas, filename);
    } catch (e) {
      throw Exception('خطأ في تصدير الواجبات على القالب: $e');
    }
  }

  /// تحميل القالب كخلفية
  static Future<void> _loadTemplateBackground(
    html.CanvasRenderingContext2D ctx,
    int width,
    int height,
  ) async {
    try {
      // إنشاء عنصر صورة
      final img = html.ImageElement();

      // تحميل القالب
      final completer = Completer<void>();

      img.onLoad.listen((_) {
        // رسم القالب كخلفية
        ctx.drawImageScaled(img, 0, 0, width.toDouble(), height.toDouble());
        completer.complete();
      });

      img.onError.listen((_) {
        // في حالة فشل تحميل القالب، استخدم خلفية بيضاء
        ctx.fillStyle = '#FFFFFF';
        ctx.fillRect(0, 0, width, height);
        completer.complete();
      });

      // تحديد مسار القالب
      img.src = 'assets/templates/homework temp.jpeg';

      // انتظار تحميل الصورة
      await completer.future;
    } catch (e) {
      // في حالة الخطأ، استخدم خلفية بيضاء
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, width, height);
    }
  }

  /// رسم معلومات الفصل والتاريخ
  static Future<void> _drawClassInfo(
    html.CanvasRenderingContext2D ctx,
    AggregatedHomework aggregatedHomework,
    int canvasWidth,
  ) async {
    // إعداد النص
    ctx.fillStyle = '#000000';
    ctx.font = 'bold 18px $fontFamily';
    ctx.textAlign = 'center';

    // رسم اسم الفصل
    ctx.fillText(
      aggregatedHomework.displayName,
      canvasWidth / 2,
      100, // موضع Y للفصل
    );

    // رسم التاريخ
    ctx.font = '16px $fontFamily';
    ctx.fillText(
      _formatDate(aggregatedHomework.aggregationDate),
      canvasWidth / 2,
      130, // موضع Y للتاريخ
    );
  }

  /// رسم الواجبات على القالب
  static Future<void> _drawHomeworksOnTemplate(
    html.CanvasRenderingContext2D ctx,
    List<HomeworkModel> homeworks,
    int canvasWidth,
    int canvasHeight,
  ) async {
    // تحديد منطقة الواجبات (تجنب الهيدر والفوتر)
    const double startY = 180; // بداية منطقة الواجبات
    const double endY = 950; // نهاية منطقة الواجبات
    const double availableHeight = endY - startY;

    // حساب ارتفاع كل واجب
    final double homeworkHeight = availableHeight / homeworks.length;

    // رسم كل واجب
    for (int i = 0; i < homeworks.length; i++) {
      final homework = homeworks[i];
      final double currentY = startY + (i * homeworkHeight);

      await _drawSingleHomework(
        ctx,
        homework,
        currentY,
        homeworkHeight,
        canvasWidth,
        i + 1,
      );
    }
  }

  /// رسم واجب واحد
  static Future<void> _drawSingleHomework(
    html.CanvasRenderingContext2D ctx,
    HomeworkModel homework,
    double y,
    double height,
    int canvasWidth,
    int index,
  ) async {
    const double margin = 50;

    // إعداد النص
    ctx.fillStyle = '#000000';
    ctx.textAlign = 'right';

    // رقم الواجب
    ctx.font = 'bold 16px $fontFamily';
    ctx.fillText(
      '$index.',
      canvasWidth - margin,
      y + 25,
    );

    // اسم المادة
    ctx.font = 'bold 14px $fontFamily';
    ctx.fillText(
      'المادة: ${homework.subject}',
      canvasWidth - margin - 30,
      y + 25,
    );

    // موضوع الدرس
    ctx.font = '12px $fontFamily';
    ctx.fillText(
      'الموضوع: ${homework.lessonTopic}',
      canvasWidth - margin,
      y + 45,
    );

    // رقم الصفحة
    final pageText = homework.pageNumber != null
        ? 'الصفحة: ${homework.pageNumber}'
        : 'بدون صفحة';
    ctx.fillText(
      pageText,
      canvasWidth - margin,
      y + 65,
    );

    // نص الواجب
    ctx.font = 'bold 12px $fontFamily';
    ctx.fillText(
      'الواجب:',
      canvasWidth - margin,
      y + 85,
    );

    // تقسيم نص الواجب إلى أسطر
    ctx.font = '11px $fontFamily';
    final homeworkLines = _wrapText(homework.homeworkText, 80);
    for (int i = 0; i < homeworkLines.length && i < 2; i++) {
      ctx.fillText(
        homeworkLines[i],
        canvasWidth - margin - 10,
        y + 105 + (i * 15),
      );
    }

    // اسم المعلم
    ctx.font = '10px $fontFamily';
    ctx.fillStyle = '#666666';
    ctx.fillText(
      'المعلم: ${homework.teacherName}',
      canvasWidth - margin,
      y + height - 10,
    );

    // خط فاصل
    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(margin, y + height - 5);
    ctx.lineTo(canvasWidth - margin, y + height - 5);
    ctx.stroke();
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
    return '${date.day}/${date.month}/${date.year}';
  }

  /// إنشاء اسم الملف
  static String _generateFilename(AggregatedHomework aggregatedHomework) {
    final date =
        _formatDate(aggregatedHomework.aggregationDate).replaceAll('/', '-');
    return 'واجبات_${aggregatedHomework.displayName}_$date.png';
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
