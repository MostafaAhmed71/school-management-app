import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import 'dart:io' as io if (dart.library.io) 'dart:io';
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart'
    if (dart.library.io) 'package:share_plus/share_plus.dart';
import '../models/homework_model.dart';
import '../models/aggregated_homework_model.dart';
import 'web_template_loader.dart';

/// خدمة تصدير احترافية للواجبات مع تنسيق محسن
class ProfessionalHomeworkExportService {
  static const String fontFamily = 'Arial, sans-serif';
  // أبعاد القالب
  static const int templateWidth = 794; // A4 width at 96 DPI
  static const int templateHeight = 1123; // A4 height at 96 DPI
  // مناطق التخطيط
  static const double cardSpacing = 20;
  // أبعاد بطاقة الواجب
  static const double cardWidth = 360;
  static const double cardHeight =
      190; // زيادة الارتفاع قليلاً لاستيعاب النصوص بشكل أفضل
  // متغيرات للتحكم في المواضع
  static double classInfoY = 250.0; // الموقع الرأسي لمعلومات الصف
  static double homeworkStartY = 300; // الموقع الرأسي لبدء الواجبات

  /// تعيين موقع معلومات الصف
  static void setClassInfoPosition(double y) {
    classInfoY = y;
  }

  /// تعيين موقع بدء الواجبات
  static void setHomeworkPosition(double y) {
    homeworkStartY = y;
  }

  /// تصدير الواجبات بتنسيق احترافي (حد أقصى 6 واجبات)
  static Future<void> exportHomeworksProfessionally(
    AggregatedHomework aggregatedHomework,
  ) async {
    try {
      // تحديد الواجبات (حد أقصى 6)
      final homeworks = aggregatedHomework.homeworks.take(6).toList();
      if (homeworks.isEmpty) {
        throw Exception('لا توجد واجبات للتصدير');
      }

      if (kIsWeb) {
        // تصدير للويب
        await _exportForWeb(aggregatedHomework, homeworks);
      } else {
        // تصدير للـ Android/iOS
        await _exportForMobile(aggregatedHomework, homeworks);
      }
    } catch (e) {
      throw Exception('خطأ في تصدير الواجبات: $e');
    }
  }

  /// تصدير للويب
  static Future<void> _exportForWeb(
    AggregatedHomework aggregatedHomework,
    List<HomeworkModel> homeworks,
  ) async {
    // إنشاء canvas
    final canvas = html.CanvasElement(
      width: templateWidth,
      height: templateHeight,
    );
    final ctx = canvas.context2D;

    // تحميل القالب كخلفية
    await _loadTemplateBackground(ctx);

    // رسم معلومات الصف والفصل والتاريخ مباشرة على الخلفية
    _drawClassInfoText(ctx, aggregatedHomework);

    // رسم الواجبات في شبكة 2x3
    await _drawHomeworksGrid(ctx, homeworks);

    // تحميل الملف
    final filename = _generateFilename(aggregatedHomework);
    _downloadCanvas(canvas, filename);
  }

  /// تصدير للـ Android/iOS
  static Future<void> _exportForMobile(
    AggregatedHomework aggregatedHomework,
    List<HomeworkModel> homeworks,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // رسم الخلفية
    await _drawBackgroundMobile(canvas);

    // رسم معلومات الصف
    _drawClassInfoTextMobile(canvas, aggregatedHomework);

    // رسم الواجبات
    await _drawHomeworksGridMobile(canvas, homeworks);

    // تحويل إلى صورة
    final picture = recorder.endRecording();
    final image = await picture.toImage(templateWidth, templateHeight);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    // حفظ ومشاركة الملف
    final filename = _generateFilename(aggregatedHomework);
    await _saveAndShareMobile(pngBytes, filename);
  }

  /// تحميل القالب كخلفية
  static Future<void> _loadTemplateBackground(
    html.CanvasRenderingContext2D ctx,
  ) async {
    try {
      // استخدام القالب العادي للمتوسط والثانوي
      final templateImage = await WebTemplateLoader.loadTemplateImageWithRetry(
        'assets/templates/homework temp.jpeg',
      );
      ctx.drawImageScaled(
        templateImage,
        0,
        0,
        templateWidth.toDouble(),
        templateHeight.toDouble(),
      );
    } catch (e) {
      _drawFallbackBackground(ctx);
    }
  }

  /// رسم خلفية بديلة
  static void _drawFallbackBackground(html.CanvasRenderingContext2D ctx) {
    // خلفية بيضاء مع إطار
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, templateWidth, templateHeight);

    // إطار خارجي
    ctx.strokeStyle = '#2196F3';
    ctx.lineWidth = 3;
    ctx.strokeRect(10, 10, templateWidth - 20, templateHeight - 20);

    // خطوط زخرفية
    ctx.strokeStyle = '#E3F2FD';
    ctx.lineWidth = 1;
    for (int i = 0; i < 5; i++) {
      final y = 30 + (i * 20);
      ctx.beginPath();
      ctx.moveTo(20, y);
      ctx.lineTo(templateWidth - 20, y);
      ctx.stroke();
    }
  }

  /// رسم معلومات الصف والفصل والتاريخ في سطر واحد
  static void _drawClassInfoText(
    html.CanvasRenderingContext2D ctx,
    AggregatedHomework aggregatedHomework,
  ) {
    // الحصول على اسم اليوم بالعربية
    final dayName = _getArabicDayName(aggregatedHomework.aggregationDate);
    final formattedDate = _formatDate(aggregatedHomework.aggregationDate);

    // دمج جميع المعلومات في نص واحد
    final classInfoText =
        '${aggregatedHomework.displayName} - $dayName - $formattedDate';

    // رسم النص الموحد
    ctx.fillStyle = '#1A1A1A';
    ctx.font = 'bold 26px $fontFamily'; // حجم مناسب للسطر الواحد
    ctx.textAlign = 'center';
    ctx.fillText(
      classInfoText,
      templateWidth / 2,
      classInfoY,
    );
  }

  /// رسم الواجبات في شبكة 2x3
  static Future<void> _drawHomeworksGrid(
    html.CanvasRenderingContext2D ctx,
    List<HomeworkModel> homeworks,
  ) async {
    const int columns = 2;
    const int rows = 3;
    const double startX = (templateWidth -
            (columns * cardWidth) -
            ((columns - 1) * cardSpacing)) /
        2;

    for (int i = 0; i < homeworks.length && i < 6; i++) {
      final row = i ~/ columns;
      final col = i % columns;
      final double x = startX + (col * (cardWidth + cardSpacing));
      final double y = homeworkStartY + (row * (cardHeight + cardSpacing));

      await _drawProfessionalHomeworkCard(ctx, homeworks[i], x, y, i + 1);
    }
  }

  /// رسم بطاقة واجب احترافية
  static Future<void> _drawProfessionalHomeworkCard(
    html.CanvasRenderingContext2D ctx,
    HomeworkModel homework,
    double x,
    double y,
    int index,
  ) async {
    // ظل البطاقة
    ctx.fillStyle = 'rgba(0, 0, 0, 0.15)';
    ctx.fillRect(x + 4, y + 4, cardWidth, cardHeight);

    // خلفية البطاقة
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(x, y, cardWidth, cardHeight);

    // إطار البطاقة
    ctx.strokeStyle = '#BDBDBD';
    ctx.lineWidth = 2;
    ctx.strokeRect(x, y, cardWidth, cardHeight);

    // شريط علوي ملون
    final colors = [
      '#E53935', // أحمر
      '#43A047', // أخضر
      '#FB8C00', // برتقالي
      '#8E24AA', // بنفسجي
      '#00ACC1', // أزرق فاتح
      '#6D4C41' // بني
    ];
    ctx.fillStyle = colors[index % colors.length];
    ctx.fillRect(x, y, cardWidth, 12);

    // رقم الواجب في دائرة
    _drawHomeworkNumber(ctx, index, x + 30, y + 35);

    // اسم المادة
    ctx.fillStyle = '#1A1A1A';
    ctx.font = 'bold 20px $fontFamily';
    ctx.textAlign = 'right';
    ctx.fillText(homework.subject, x + cardWidth - 20, y + 40);

    // اسم المعلم
    ctx.fillStyle = '#616161';
    ctx.font = 'bold 14px $fontFamily';
    ctx.fillText(homework.teacherName, x + cardWidth - 20, y + 105);

    // موضوع الدرس
    ctx.fillStyle = '#424242';
    ctx.font = 'bold 16px $fontFamily';
    ctx.fillText(homework.lessonTopic, x + cardWidth - 20, y + 85);

    // رقم الصفحة
    ctx.font = 'bold 14px $fontFamily';
    final pageText = homework.pageNumber != null
        ? 'صفحة ${homework.pageNumber}'
        : 'بدون صفحة';
    ctx.fillText(pageText, x + cardWidth - 20, y + 65);

    // رقم التواصل (إذا كان متوفراً)
    final teacherPhone = await homework.getTeacherPhoneNumber();
    double homeworkAreaY = y + 115;
    if (teacherPhone != null && teacherPhone.isNotEmpty) {
      ctx.font = '12px $fontFamily';
      ctx.fillStyle = '#2196F3';
      ctx.fillText('📞 للتواصل: $teacherPhone', x + cardWidth - 20, y + 125);
      homeworkAreaY = y + 135; // تحريك منطقة الواجب لأسفل
    }

    // منطقة نص الواجب - زيادة المساحة بشكل كبير
    ctx.fillStyle = colors[index % colors.length];
    ctx.fillRect(x + 15, homeworkAreaY, cardWidth - 30,
        55); // تقليل الارتفاع قليلاً لاستيعاب رقم التواصل

    // إطار داخلي لمنطقة الواجب
    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 1;
    ctx.strokeRect(x + 15, homeworkAreaY, cardWidth - 30, 55);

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
      cardWidth - 50, // العرض المتاح للنص مع مراعاة الهوامش
      ctx,
      'bold 12px $fontFamily',
      isArabic,
    );

    ctx.font = 'bold 12px $fontFamily';
    // تعيين اتجاه النص حسب اللغة
    ctx.textAlign = isArabic ? 'right' : 'left';

    // زيادة عدد الأسطر المعروضة إلى 3
    for (int i = 0; i < homeworkLines.length && i < 3; i++) {
      if (isArabic) {
        ctx.fillText(homeworkLines[i], x + cardWidth - 25,
            homeworkAreaY + 30 + (i * 14));
      } else {
        ctx.fillText(homeworkLines[i], x + 25, homeworkAreaY + 30 + (i * 14));
      }
    }
  }

  /// رسم رقم الواجب في دائرة
  static void _drawHomeworkNumber(
    html.CanvasRenderingContext2D ctx,
    int number,
    double x,
    double y,
  ) {
    // ظل الدائرة
    ctx.fillStyle = 'rgba(33, 150, 243, 0.3)';
    ctx.beginPath();
    ctx.arc(x + 2, y + 2, 18, 0, 2 * 3.14159);
    ctx.fill();

    // دائرة الرقم
    ctx.fillStyle = '#1976D2';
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

  /// الحصول على اسم اليوم بالعربية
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

  /// التحقق إذا كان النص عربي
  static bool _isArabicText(String text) {
    // التحقق من وجود أي حرف عربي في النص
    for (int i = 0; i < text.length; i++) {
      final int charCode = text.codeUnitAt(i);
      if ((charCode >= 0x0600 && charCode <= 0x06FF) || // نطاق الأحرف العربية
          (charCode >= 0x0750 &&
              charCode <= 0x077F) || // نطاق إضافي للأحرف العربية
          (charCode >= 0x08A0 && charCode <= 0x08FF)) {
        // نطاق إضافي للأحرف العربية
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

    // تقسيم النص إلى كلمات
    final List<String> words = text.split(' ');

    for (int i = 0; i < words.length; i++) {
      final String word = words[i];
      final String testLine = currentLine.isEmpty ? word : '$currentLine $word';

      // قياس عرض النص - تم إصلاح الخطأ هنا
      final textMetrics = ctx.measureText(testLine);
      final double textWidth = textMetrics?.width.toDouble() ?? 0.0;

      if (textWidth <= maxWidth) {
        currentLine = testLine;
      } else {
        // إذا كانت الكلمة وحدها أعرض من maxWidth
        if (currentLine.isEmpty) {
          // نقسم الكلمة الطويلة
          for (int j = 0; j < word.length; j++) {
            final String testChar = currentLine + word[j];
            // تم إصلاح الخطأ هنا أيضاً
            final textMetrics = ctx.measureText(testChar);
            final double charWidth = textMetrics?.width.toDouble() ?? 0.0;
            if (charWidth > maxWidth) {
              if (currentLine.isNotEmpty) {
                lines.add(currentLine);
                currentLine = word[j];
              } else {
                // إذا كان الحرف وحده أعرض من maxWidth، نضيفه على أي حال
                lines.add(word[j]);
                currentLine = '';
              }
            } else {
              currentLine = testChar;
            }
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

  /// إنشاء اسم الملف
  static String _generateFilename(AggregatedHomework aggregatedHomework) {
    final date =
        _formatDate(aggregatedHomework.aggregationDate).replaceAll(' ', '_');
    return 'واجبات_احترافية_${aggregatedHomework.displayName}_$date.png';
  }

  /// تحميل Canvas كملف (للويب)
  static void _downloadCanvas(html.CanvasElement canvas, String filename) {
    if (!kIsWeb) return;
    try {
      canvas.toBlob().then((blob) {
        final url = html.Url.createObjectUrlFromBlob(blob);
        (html.AnchorElement(href: url)..setAttribute('download', filename))
            .click();
        html.Url.revokeObjectUrl(url);
      }).catchError((error) {
        _downloadCanvasAsDataUrl(canvas, filename);
      });
    } catch (e) {
      _downloadCanvasAsDataUrl(canvas, filename);
    }
  }

  /// طريقة بديلة لتحميل Canvas (للويب)
  static void _downloadCanvasAsDataUrl(
      html.CanvasElement canvas, String filename) {
    if (!kIsWeb) return;
    try {
      final dataUrl = canvas.toDataUrl('image/png');
      (html.AnchorElement(href: dataUrl)..setAttribute('download', filename))
          .click();
    } catch (e) {
      throw Exception('فشل في تصدير الصورة: $e');
    }
  }

  /// حفظ ومشاركة الملف على الموبايل
  static Future<void> _saveAndShareMobile(
      Uint8List bytes, String filename) async {
    if (kIsWeb) return;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = io.File('${directory.path}/$filename');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'واجبات مدرسية');
    } catch (e) {
      throw Exception('فشل في حفظ ومشاركة الملف: $e');
    }
  }

  /// رسم الخلفية على الموبايل
  static Future<void> _drawBackgroundMobile(Canvas canvas) async {
    try {
      // محاولة تحميل القالب
      final ByteData data =
          await rootBundle.load('assets/templates/homework temp.jpeg');
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image image = frameInfo.image;

      final paint = Paint();
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(
            0, 0, templateWidth.toDouble(), templateHeight.toDouble()),
        paint,
      );
    } catch (e) {
      // خلفية بديلة
      final paint = Paint()..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(
            0, 0, templateWidth.toDouble(), templateHeight.toDouble()),
        paint,
      );

      final borderPaint = Paint()
        ..color = const Color(0xFF2196F3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawRect(
        const Rect.fromLTWH(
            10, 10, templateWidth - 20.0, templateHeight - 20.0),
        borderPaint,
      );
    }
  }

  /// رسم معلومات الصف على الموبايل
  static void _drawClassInfoTextMobile(
    Canvas canvas,
    AggregatedHomework aggregatedHomework,
  ) {
    final dayName = _getArabicDayName(aggregatedHomework.aggregationDate);
    final formattedDate = _formatDate(aggregatedHomework.aggregationDate);
    final classInfoText =
        '${aggregatedHomework.displayName} - $dayName - $formattedDate';

    final textPainter = TextPainter(
      text: TextSpan(
        text: classInfoText,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1A1A1A),
          fontFamily: 'Cairo',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (templateWidth - textPainter.width) / 2,
        classInfoY - textPainter.height,
      ),
    );
  }

  /// رسم الواجبات على الموبايل
  static Future<void> _drawHomeworksGridMobile(
    Canvas canvas,
    List<HomeworkModel> homeworks,
  ) async {
    const int columns = 2;
    const double startX = (templateWidth -
            (columns * cardWidth) -
            ((columns - 1) * cardSpacing)) /
        2;

    for (int i = 0; i < homeworks.length && i < 6; i++) {
      final row = i ~/ columns;
      final col = i % columns;
      final double x = startX + (col * (cardWidth + cardSpacing));
      final double y = homeworkStartY + (row * (cardHeight + cardSpacing));

      await _drawProfessionalHomeworkCardMobile(
          canvas, homeworks[i], x, y, i + 1);
    }
  }

  /// رسم بطاقة واجب على الموبايل
  static Future<void> _drawProfessionalHomeworkCardMobile(
    Canvas canvas,
    HomeworkModel homework,
    double x,
    double y,
    int index,
  ) async {
    final colors = [
      const Color(0xFFE53935),
      const Color(0xFF43A047),
      const Color(0xFFFB8C00),
      const Color(0xFF8E24AA),
      const Color(0xFF00ACC1),
      const Color(0xFF6D4C41),
    ];
    final cardColor = colors[index % colors.length];

    // ظل البطاقة
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawRect(
      Rect.fromLTWH(x + 4, y + 4, cardWidth, cardHeight),
      shadowPaint,
    );

    // خلفية البطاقة
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(x, y, cardWidth, cardHeight), bgPaint);

    // إطار البطاقة
    final borderPaint = Paint()
      ..color = const Color(0xFFBDBDBD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(Rect.fromLTWH(x, y, cardWidth, cardHeight), borderPaint);

    // شريط علوي ملون
    final topBarPaint = Paint()..color = cardColor;
    canvas.drawRect(Rect.fromLTWH(x, y, cardWidth, 12), topBarPaint);

    // رسم رقم الواجب
    _drawHomeworkNumberMobile(canvas, index, x + 30, y + 35);

    // اسم المادة
    final subjectPainter = TextPainter(
      text: TextSpan(
        text: homework.subject,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1A1A1A),
          fontFamily: 'Cairo',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );
    subjectPainter.layout();
    subjectPainter.paint(
      canvas,
      Offset(x + cardWidth - 20 - subjectPainter.width,
          y + 40 - subjectPainter.height),
    );

    // اسم المعلم
    final teacherPainter = TextPainter(
      text: TextSpan(
        text: homework.teacherName,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF616161),
          fontFamily: 'Cairo',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );
    teacherPainter.layout();
    teacherPainter.paint(
      canvas,
      Offset(x + cardWidth - 20 - teacherPainter.width,
          y + 105 - teacherPainter.height),
    );

    // موضوع الدرس
    final topicPainter = TextPainter(
      text: TextSpan(
        text: homework.lessonTopic,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF424242),
          fontFamily: 'Cairo',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );
    topicPainter.layout();
    topicPainter.paint(
      canvas,
      Offset(x + cardWidth - 20 - topicPainter.width,
          y + 85 - topicPainter.height),
    );

    // رقم الصفحة
    final pageText = homework.pageNumber != null
        ? 'صفحة ${homework.pageNumber}'
        : 'بدون صفحة';
    final pagePainter = TextPainter(
      text: TextSpan(
        text: pageText,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF424242),
          fontFamily: 'Cairo',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );
    pagePainter.layout();
    pagePainter.paint(
      canvas,
      Offset(
          x + cardWidth - 20 - pagePainter.width, y + 65 - pagePainter.height),
    );

    // منطقة الواجب
    double homeworkAreaY = y + 115;
    final teacherPhone = await homework.getTeacherPhoneNumber();
    if (teacherPhone != null && teacherPhone.isNotEmpty) {
      final phonePainter = TextPainter(
        text: TextSpan(
          text: '📞 للتواصل: $teacherPhone',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF2196F3),
            fontFamily: 'Cairo',
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
      );
      phonePainter.layout();
      phonePainter.paint(
        canvas,
        Offset(x + cardWidth - 20 - phonePainter.width,
            y + 125 - phonePainter.height),
      );
      homeworkAreaY = y + 135;
    }

    // خلفية منطقة الواجب
    final homeworkBgPaint = Paint()..color = cardColor;
    canvas.drawRect(
      Rect.fromLTWH(x + 15, homeworkAreaY, cardWidth - 30, 55),
      homeworkBgPaint,
    );

    // إطار منطقة الواجب
    final homeworkBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(
      Rect.fromLTWH(x + 15, homeworkAreaY, cardWidth - 30, 55),
      homeworkBorderPaint,
    );

    // نص الواجب
    final isArabic = _isArabicText(homework.homeworkText);
    final homeworkLines = _wrapTextMobile(
      homework.homeworkText,
      cardWidth - 50,
      12,
      isArabic,
    );

    for (int i = 0; i < homeworkLines.length && i < 3; i++) {
      final linePainter = TextPainter(
        text: TextSpan(
          text: homeworkLines[i],
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Cairo',
          ),
        ),
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        textAlign: isArabic ? TextAlign.right : TextAlign.left,
      );
      linePainter.layout();
      final offsetX =
          isArabic ? x + cardWidth - 25 - linePainter.width : x + 25;
      linePainter.paint(
        canvas,
        Offset(offsetX, homeworkAreaY + 30 + (i * 14) - linePainter.height),
      );
    }
  }

  /// رسم رقم الواجب على الموبايل
  static void _drawHomeworkNumberMobile(
    Canvas canvas,
    int number,
    double x,
    double y,
  ) {
    // ظل الدائرة
    final shadowPaint = Paint()
      ..color = const Color(0xFF1976D2).withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset(x + 2, y + 2), 18, shadowPaint);

    // دائرة الرقم
    final circlePaint = Paint()..color = const Color(0xFF1976D2);
    canvas.drawCircle(Offset(x, y), 18, circlePaint);

    // إطار الدائرة
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(x, y), 18, borderPaint);

    // الرقم
    final numberPainter = TextPainter(
      text: TextSpan(
        text: number.toString(),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontFamily: 'Cairo',
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    numberPainter.layout();
    numberPainter.paint(
      canvas,
      Offset(x - numberPainter.width / 2, y - numberPainter.height / 2 + 6),
    );
  }

  /// تقسيم النص على الموبايل
  static List<String> _wrapTextMobile(
    String text,
    double maxWidth,
    double fontSize,
    bool isArabic,
  ) {
    final List<String> lines = [];
    final words = text.split(' ');
    String currentLine = '';

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final textPainter = TextPainter(
        text: TextSpan(
          text: testLine,
          style: TextStyle(
            fontSize: fontSize,
            fontFamily: 'Cairo',
          ),
        ),
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      );
      textPainter.layout();

      if (textPainter.width <= maxWidth) {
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
}
