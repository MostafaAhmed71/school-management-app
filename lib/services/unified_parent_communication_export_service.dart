import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../models/parent_communication_model.dart';
import 'dart:ui' as ui;
import 'dart:math' as Math;

// استيراد مشروط للمنصات المختلفة
import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:io' as io if (dart.library.io) 'dart:io';
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart'
    if (dart.library.io) 'package:share_plus/share_plus.dart';

/// خدمة تصدير موحدة لتقارير التواصل مع أولياء الأمور
/// تعمل على كل من الويب والموبايل
class UnifiedParentCommunicationExportService {
  // مسار القالب المستخدم
  static const String templatePath = 'assets/templates/temp.jpeg';

  // أبعاد القالب
  static const int templateWidth = 794;
  static const int templateHeight = 1123;

  // إعدادات النص
  static const String fontFamily = 'Cairo';
  static const double titleFontSize = 28;
  static const double headerFontSize = 16;
  static const double bodyFontSize = 14;
  static const double smallFontSize = 12;

  // الألوان الرسمية
  static const String primaryColor = '#0D47A1'; // أزرق داكن أكثر رسمية
  static const String secondaryColor = '#424242';
  static const String textColor = '#212121';
  static const String lightGreyColor = '#E0E0E0';
  static const String successColor = '#2E7D32'; // أخضر داكن
  static const String errorColor = '#C62828'; // أحمر داكن

  /// تصدير تقرير التواصل مع أولياء الأمور
  static Future<bool> exportParentCommunicationReport(
    ParentCommunicationModel communication, {
    GlobalKey? repaintBoundaryKey,
  }) async {
    try {
      if (kIsWeb) {
        return await _exportForWeb(communication);
      } else {
        if (repaintBoundaryKey != null) {
          return await _exportScreenshotForMobile(
              communication, repaintBoundaryKey);
        } else {
          return await _exportCustomForMobile(communication);
        }
      }
    } catch (e) {
      debugPrint('خطأ في تصدير تقرير التواصل: $e');
      return false;
    }
  }

  /// تصدير للويب باستخدام HTML Canvas
  static Future<bool> _exportForWeb(
      ParentCommunicationModel communication) async {
    if (!kIsWeb) return false;

    try {
      final canvas = html.CanvasElement(
        width: templateWidth,
        height: templateHeight,
      );
      final ctx = canvas.context2D;

      await _loadTemplateBackgroundWeb(ctx);
      await _drawReportContentWeb(ctx, communication);

      final filename = _generateFilename(communication);
      _downloadCanvasWeb(canvas, filename);

      return true;
    } catch (e) {
      debugPrint('خطأ في تصدير الويب: $e');
      return false;
    }
  }

  /// تصدير للموبايل باستخدام لقطة شاشة
  static Future<bool> _exportScreenshotForMobile(
    ParentCommunicationModel communication,
    GlobalKey repaintBoundaryKey,
  ) async {
    if (kIsWeb) return false;

    try {
      final boundary = repaintBoundaryKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      return await _saveAndShareMobile(pngBytes, communication);
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في تصدير لقطة الشاشة: $e');
      debugPrint('Stack trace: $stackTrace');
      // محاولة التصدير المخصص كبديل
      try {
        return await _exportCustomForMobile(communication);
      } catch (e2) {
        debugPrint('❌ فشل التصدير المخصص أيضاً: $e2');
        return false;
      }
    }
  }

  /// تصدير مخصص للموبايل باستخدام Canvas
  static Future<bool> _exportCustomForMobile(
      ParentCommunicationModel communication) async {
    if (kIsWeb) return false;

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final paint = Paint()..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(
            0, 0, templateWidth.toDouble(), templateHeight.toDouble()),
        paint,
      );

      await _drawReportContentMobile(canvas, communication);

      final picture = recorder.endRecording();
      final image = await picture.toImage(templateWidth, templateHeight);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      return await _saveAndShareMobile(pngBytes, communication);
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في التصدير المخصص: $e');
      debugPrint('Stack trace: $stackTrace');
      return false;
    }
  }

  /// تحميل القالب للويب
  static Future<void> _loadTemplateBackgroundWeb(dynamic ctx) async {
    if (!kIsWeb) return;
    try {
      final img = html.ImageElement();
      img.src = templatePath;
      await img.onLoad.first;
      // رسم القالب بحجم Canvas المحدد
      ctx.drawImageScaled(img, 0, 0, templateWidth, templateHeight);
    } catch (e) {
      // في حالة فشل تحميل القالب، استخدام خلفية بيضاء مع إطار
      ctx.fillStyle = '#ffffff';
      ctx.fillRect(0, 0, templateWidth, templateHeight);

      // رسم إطار خارجي
      ctx.strokeStyle = primaryColor;
      ctx.lineWidth = 3;
      ctx.strokeRect(10, 10, templateWidth - 20, templateHeight - 20);

      // رسم شعار وزارة التعليم (نص)
      ctx.fillStyle = primaryColor;
      ctx.font = 'bold 24px $fontFamily';
      ctx.textAlign = 'center';
      ctx.fillText('وزارة التعليم', templateWidth / 2, 60);
      ctx.font = 'bold 20px $fontFamily';
      ctx.fillText('إدارة التعليم', templateWidth / 2, 90);
      ctx.font = 'bold 18px $fontFamily';
      ctx.fillText('[اسم المدرسة]', templateWidth / 2, 120);
    }
  }

  /// رسم محتوى التقرير للويب (تنسيق احترافي على القالب المحدد)
  static Future<void> _drawReportContentWeb(
      dynamic ctx, ParentCommunicationModel communication) async {
    if (!kIsWeb) return;

    ctx.direction = 'rtl';
    ctx.textAlign = 'right';

    // المواضع المحددة على القالب
    const double rightMargin = 70.0;
    const double leftMargin = 70.0;
    const double sectionSpacing = 45.0;
    const double fieldSpacing = 28.0;
    double currentY = 300; // البدء بعد الرأس

    // رسم عنوان التقرير الرئيسي
    ctx.fillStyle = primaryColor;
    ctx.font = 'bold 22px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(
        'تقرير التواصل مع ولي الأمر', templateWidth / 2, currentY - 50);

    ctx.textAlign = 'right';
    currentY += 20;

    // القسم الأول: البيانات الأساسية
    currentY = _drawProfessionalSectionWeb(
        ctx,
        'البيانات الأساسية',
        [
          ['اسم الطالب', communication.studentName],
          ['الصف/الفصل', communication.classGrade],
          ['الفصل الدراسي', communication.semester],
          [
            'تاريخ التواصل',
            '${communication.communicationDate.day}/${communication.communicationDate.month}/${communication.communicationDate.year}'
          ],
          ['اسم المعلم', communication.teacherName],
        ],
        rightMargin,
        leftMargin,
        currentY);

    currentY += sectionSpacing;

    // القسم الثاني: تفاصيل التواصل
    currentY = _drawProfessionalSectionWeb(
        ctx,
        'تفاصيل التواصل',
        [
          ['سبب التواصل', communication.reasonArabic],
          ['طريقة التواصل', communication.methodArabic],
          ['المبادر بالتواصل', communication.initiatorArabic],
        ],
        rightMargin,
        leftMargin,
        currentY);

    currentY += sectionSpacing;

    // القسم الثالث: الهدف من التواصل
    currentY = _drawProfessionalTextSectionWeb(ctx, 'الهدف من التواصل',
        communication.communicationGoal, rightMargin, leftMargin, currentY);

    currentY += sectionSpacing;

    // القسم الرابع: الملاحظات
    currentY = _drawProfessionalTextSectionWeb(ctx, 'الملاحظات والتوصيات',
        communication.notes, rightMargin, leftMargin, currentY);

    currentY += sectionSpacing;

    // القسم الخامس: معلومات الاعتماد
    final approvalData = <List<String>>[];
    approvalData.add(['حالة التقرير', communication.statusArabic]);

    if (communication.approvedByName != null) {
      approvalData.add(['معتمد من', 'مدير المدرسة']);
    }

    if (communication.approvedAt != null) {
      final approvedDate =
          '${communication.approvedAt!.day}/${communication.approvedAt!.month}/${communication.approvedAt!.year}';
      approvalData.add(['تاريخ الاعتماد', approvedDate]);
    }

    if (approvalData.isNotEmpty) {
      currentY = _drawProfessionalSectionWeb(ctx, 'معلومات الاعتماد',
          approvalData, rightMargin, leftMargin, currentY);
    }

    // رسم التوقيع والختم في الأسفل
    _drawProfessionalFooterWeb(
        ctx, communication, rightMargin, leftMargin, templateHeight - 120);
  }

  /// رسم محتوى التقرير للموبايل (تنسيق احترافي على القالب المحدد)
  static Future<void> _drawReportContentMobile(
      Canvas canvas, ParentCommunicationModel communication) async {
    if (kIsWeb) return;

    final textPainter = TextPainter(
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );

    // المواضع المحددة على القالب
    const double rightMargin = 70.0;
    const double leftMargin = 70.0;
    const double sectionSpacing = 45.0;
    double currentY = 300; // البدء بعد الرأس

    // رسم عنوان التقرير الرئيسي
    _drawTextMobile(
        canvas,
        textPainter,
        'تقرير التواصل مع ولي الأمر',
        templateWidth / 2,
        currentY - 50,
        22,
        Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000),
        FontWeight.bold,
        textAlign: TextAlign.center);

    currentY += 20;

    // القسم الأول: البيانات الأساسية
    currentY = _drawProfessionalSectionMobile(
        canvas,
        textPainter,
        'البيانات الأساسية',
        [
          ['اسم الطالب', communication.studentName],
          ['الصف/الفصل', communication.classGrade],
          ['الفصل الدراسي', communication.semester],
          [
            'تاريخ التواصل',
            '${communication.communicationDate.day}/${communication.communicationDate.month}/${communication.communicationDate.year}'
          ],
          ['اسم المعلم', communication.teacherName],
        ],
        rightMargin,
        leftMargin,
        currentY);

    currentY += sectionSpacing;

    // القسم الثاني: تفاصيل التواصل
    currentY = _drawProfessionalSectionMobile(
        canvas,
        textPainter,
        'تفاصيل التواصل',
        [
          ['سبب التواصل', communication.reasonArabic],
          ['طريقة التواصل', communication.methodArabic],
          ['المبادر بالتواصل', communication.initiatorArabic],
        ],
        rightMargin,
        leftMargin,
        currentY);

    currentY += sectionSpacing;

    // القسم الثالث: الهدف من التواصل
    currentY = _drawProfessionalTextSectionMobile(
        canvas,
        textPainter,
        'الهدف من التواصل',
        communication.communicationGoal,
        rightMargin,
        leftMargin,
        currentY);

    currentY += sectionSpacing;

    // القسم الرابع: الملاحظات
    currentY = _drawProfessionalTextSectionMobile(
        canvas,
        textPainter,
        'الملاحظات والتوصيات',
        communication.notes,
        rightMargin,
        leftMargin,
        currentY);

    currentY += sectionSpacing;

    // القسم الخامس: معلومات الاعتماد
    final approvalData = <List<String>>[];
    approvalData.add(['حالة التقرير', communication.statusArabic]);

    if (communication.approvedByName != null) {
      approvalData.add(['معتمد من', 'مدير المدرسة']);
    }

    if (communication.approvedAt != null) {
      final approvedDate =
          '${communication.approvedAt!.day}/${communication.approvedAt!.month}/${communication.approvedAt!.year}';
      approvalData.add(['تاريخ الاعتماد', approvedDate]);
    }

    if (approvalData.isNotEmpty) {
      currentY = _drawProfessionalSectionMobile(canvas, textPainter,
          'معلومات الاعتماد', approvalData, rightMargin, leftMargin, currentY);
    }

    // رسم التوقيع والختم في الأسفل
    _drawProfessionalFooterMobile(canvas, textPainter, communication,
        rightMargin, leftMargin, templateHeight - 120);
  }

  // --- دوال مساعدة للويب (التنسيق الاحترافي) ---

  /// رسم قسم احترافي مع عنوان وبيانات
  static double _drawProfessionalSectionWeb(
      dynamic ctx,
      String sectionTitle,
      List<List<String>> data,
      double rightMargin,
      double leftMargin,
      double startY) {
    double currentY = startY;

    // رسم عنوان القسم
    ctx.fillStyle = primaryColor;
    ctx.font = 'bold 18px $fontFamily';
    ctx.fillText(sectionTitle, templateWidth - rightMargin, currentY);
    currentY += 8;

    // رسم خط تحت العنوان
    ctx.strokeStyle = primaryColor;
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(leftMargin, currentY);
    ctx.lineTo(templateWidth - rightMargin, currentY);
    ctx.stroke();
    currentY += 25;

    // رسم البيانات في جدول احترافي
    for (final row in data) {
      if (row.length >= 2) {
        // رسم خلفية للصف (لون فاتح متناوب)
        final isEvenRow = data.indexOf(row) % 2 == 0;
        if (isEvenRow) {
          ctx.fillStyle = '#F8F9FA';
          ctx.fillRect(leftMargin, currentY - 18,
              templateWidth - leftMargin - rightMargin, 22);
        }

        // رسم التسمية
        ctx.fillStyle = primaryColor;
        ctx.font = 'bold 14px $fontFamily';
        ctx.fillText('${row[0]}:', templateWidth - rightMargin, currentY);

        // رسم القيمة
        ctx.fillStyle = textColor;
        ctx.font = 'bold 14px $fontFamily';
        ctx.fillText(row[1], templateWidth - rightMargin - 180, currentY);

        currentY += 24;
      }
    }

    return currentY;
  }

  /// رسم قسم نصي احترافي
  static double _drawProfessionalTextSectionWeb(
      dynamic ctx,
      String sectionTitle,
      String content,
      double rightMargin,
      double leftMargin,
      double startY) {
    double currentY = startY;

    // رسم عنوان القسم
    ctx.fillStyle = primaryColor;
    ctx.font = 'bold 18px $fontFamily';
    ctx.fillText(sectionTitle, templateWidth - rightMargin, currentY);
    currentY += 8;

    // رسم خط تحت العنوان
    ctx.strokeStyle = primaryColor;
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(leftMargin, currentY);
    ctx.lineTo(templateWidth - rightMargin, currentY);
    ctx.stroke();
    currentY += 25;

    // رسم خلفية للمحتوى
    ctx.fillStyle = '#F8F9FA';
    final contentHeight = _calculateTextHeight(
        ctx, content, templateWidth - leftMargin - rightMargin - 40, 14);
    ctx.fillRect(leftMargin, currentY - 10,
        templateWidth - leftMargin - rightMargin, contentHeight + 20);

    // رسم إطار للمحتوى
    ctx.strokeStyle = '#E9ECEF';
    ctx.lineWidth = 1;
    ctx.strokeRect(leftMargin, currentY - 10,
        templateWidth - leftMargin - rightMargin, contentHeight + 20);

    // رسم المحتوى
    ctx.fillStyle = textColor;
    ctx.font = 'bold 14px $fontFamily';
    currentY += _drawWrappedText(ctx, content, leftMargin + 20,
        templateWidth - rightMargin - 20, currentY, 20);

    return currentY + 10;
  }

  /// رسم تذييل احترافي
  static void _drawProfessionalFooterWeb(
      dynamic ctx,
      ParentCommunicationModel communication,
      double rightMargin,
      double leftMargin,
      double y) {
    // رسم خط فاصل
    ctx.strokeStyle = primaryColor;
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(leftMargin, y);
    ctx.lineTo(templateWidth - rightMargin, y);
    ctx.stroke();

    // رسم التاريخ في الوسط
    ctx.fillStyle = secondaryColor;
    ctx.font = '12px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(
        'التاريخ: ${_formatDate(DateTime.now())}', templateWidth / 2, y + 30);

    ctx.textAlign = 'right'; // إعادة تعيين المحاذاة
  }

  /// حساب ارتفاع النص المطلوب
  static double _calculateTextHeight(
      dynamic ctx, String text, double maxWidth, double fontSize) {
    ctx.font = 'bold ${fontSize}px $fontFamily';
    final words = text.split(' ');
    String currentLine = '';
    int lineCount = 0;

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final textWidth = ctx.measureText(testLine).width;
      if (textWidth > maxWidth && currentLine.isNotEmpty) {
        lineCount++;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      lineCount++;
    }

    return lineCount * (fontSize + 6); // إضافة مساحة بين الأسطر
  }

  /// رسم نص متعدد الأسطر مع التفاف
  static double _drawWrappedText(dynamic ctx, String text, double left,
      double right, double startY, double lineHeight) {
    final words = text.split(' ');
    String currentLine = '';
    double currentY = startY;
    final maxWidth = right - left;

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final textWidth = ctx.measureText(testLine).width;
      if (textWidth > maxWidth && currentLine.isNotEmpty) {
        ctx.fillText(currentLine, right, currentY);
        currentY += lineHeight;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      ctx.fillText(currentLine, right, currentY);
      currentY += lineHeight;
    }
    return currentY - startY;
  }

  /// رسم حقل متعدد الأسطر على القالب
  static double _drawMultilineFieldOnTemplate(
      dynamic ctx,
      String label,
      String text,
      double left,
      double right,
      double startY,
      double lineHeight) {
    // رسم التسمية
    ctx.fillStyle = primaryColor;
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    ctx.fillText(label, right, startY);
    double currentY = startY + lineHeight;

    // رسم النص متعدد الأسطر بخط عريض
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${bodyFontSize}px $fontFamily'; // تغيير إلى bold
    final words = text.split(' ');
    String currentLine = '';
    final maxWidth = right - left - 100; // ترك مساحة للهامش

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final textWidth = ctx.measureText(testLine).width;
      if (textWidth > maxWidth && currentLine.isNotEmpty) {
        ctx.fillText(currentLine, right - 50, currentY);
        currentY += lineHeight;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      ctx.fillText(currentLine, right - 50, currentY);
      currentY += lineHeight;
    }
    return currentY - startY;
  }

  static void _drawMainBorderWeb(
      dynamic ctx, double x, double y, double width, double height) {
    ctx.strokeStyle = primaryColor;
    ctx.lineWidth = 2;
    ctx.strokeRect(x, y, width, height);
  }

  static void _drawHeaderWeb(
      dynamic ctx,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    ctx.fillStyle = primaryColor;
    ctx.fillRect(x, y, width, 100);
    ctx.fillStyle = '#ffffff';
    ctx.font = 'bold ${titleFontSize}px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText('تقرير تواصل مع ولي الأمر', x + width / 2, y + 40);
    ctx.font = '${headerFontSize}px $fontFamily';
    ctx.fillText('المدرسة: [اسم المدرسة]', x + width / 2, y + 70);
    ctx.textAlign = 'right';
  }

  static void _drawInfoSectionWeb(
      dynamic ctx,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    _drawTwoColumnTextWeb(ctx, 'اسم الطالب:', communication.studentName, x + 20,
        y, width - 40, 25);
    _drawTwoColumnTextWeb(
        ctx, 'الصف:', communication.classGrade, x + 20, y + 25, width - 40, 25);
    _drawTwoColumnTextWeb(ctx, 'المعلم:', communication.teacherName, x + 20,
        y + 50, width - 40, 25);
    final formattedDate =
        '${communication.communicationDate.day}/${communication.communicationDate.month}/${communication.communicationDate.year}';
    _drawTwoColumnTextWeb(
        ctx, 'التاريخ:', formattedDate, x + 20, y + 75, width - 40, 25);
  }

  static void _drawTwoColumnTextWeb(dynamic ctx, String label, String value,
      double x, double y, double width, double lineHeight) {
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    ctx.fillText(label, x, y);
    ctx.font = '${bodyFontSize}px $fontFamily';
    ctx.fillText(value, x + width / 2, y);
  }

  static void _drawDetailsSectionWeb(
      dynamic ctx,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    _drawTwoColumnTextWeb(ctx, 'سبب التواصل:', communication.reasonArabic,
        x + 20, y, width - 40, 25);
    _drawTwoColumnTextWeb(ctx, 'طريقة التواصل:', communication.methodArabic,
        x + 20, y + 25, width - 40, 25);
    _drawTwoColumnTextWeb(ctx, 'المبادر:', communication.initiatorArabic,
        x + 20, y + 50, width - 40, 25);
  }

  static void _drawDividerWeb(dynamic ctx, double x, double y, double width) {
    ctx.strokeStyle = lightGreyColor;
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(x + 20, y);
    ctx.lineTo(x + width - 20, y);
    ctx.stroke();
  }

  static double _drawMultilineTextWeb(
      dynamic ctx,
      String label,
      String text,
      double left,
      double right,
      double startY,
      double lineHeight,
      double labelFontSize,
      double textFontSize) {
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${labelFontSize}px $fontFamily';
    ctx.fillText(label, right, startY);
    double currentY = startY + lineHeight;

    ctx.font = '${textFontSize}px $fontFamily';
    final words = text.split(' ');
    String currentLine = '';
    final maxWidth = right - left;

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final textWidth = ctx.measureText(testLine).width;
      if (textWidth > maxWidth && currentLine.isNotEmpty) {
        ctx.fillText(currentLine, right, currentY);
        currentY += lineHeight;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      ctx.fillText(currentLine, right, currentY);
      currentY += lineHeight;
    }
    return currentY - startY;
  }

  static void _drawOfficialStampWeb(
      dynamic ctx, ParentCommunicationModel communication, double x, double y) {
    String statusColor, statusText;
    switch (communication.status) {
      case CommunicationStatus.approved:
        statusColor = successColor;
        statusText = 'معتمد';
        break;
      case CommunicationStatus.rejected:
        statusColor = errorColor;
        statusText = 'مرفوض';
        break;
      default:
        statusColor = '#F57C00'; // برتقالي
        statusText = 'قيد المراجعة';
    }
    // رسم دائرة الختم
    ctx.strokeStyle = statusColor;
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.arc(x, y, 40, 0, 2 * Math.pi);
    ctx.stroke();
    // كتابة نص الختم
    ctx.fillStyle = statusColor;
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    ctx.textAlign = 'center';
    ctx.fillText(statusText, x, y + 5);
    ctx.textAlign = 'right';
  }

  static void _drawFooterWeb(
      dynamic ctx,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    ctx.strokeStyle = lightGreyColor;
    ctx.lineWidth = 1;
    // --- تم تصحيح الخطأ هنا ---
    ctx.setLineDash(<num>[5, 5]);
    ctx.beginPath();
    ctx.moveTo(x + 20, y);
    ctx.lineTo(x + width - 20, y);
    ctx.stroke();
    // --- تم تصحيح الخطأ هنا ---
    ctx.setLineDash(<num>[]);

    ctx.fillStyle = secondaryColor;
    ctx.font = '${smallFontSize}px $fontFamily';
    ctx.fillText('تاريخ الإنشاء: ${_formatDate(communication.createdAt)}',
        x + 20, y + 30);
    ctx.fillText('التوقيع:', x + 20, y + 50);
    ctx.fillText(
        '................................................', x + 80, y + 50);
  }

  // --- دوال مساعدة للموبايل (التنسيق الاحترافي) ---

  /// رسم قسم احترافي مع عنوان وبيانات للموبايل
  static double _drawProfessionalSectionMobile(
      Canvas canvas,
      TextPainter textPainter,
      String sectionTitle,
      List<List<String>> data,
      double rightMargin,
      double leftMargin,
      double startY) {
    double currentY = startY;

    // رسم عنوان القسم
    _drawTextMobile(
        canvas,
        textPainter,
        sectionTitle,
        templateWidth - rightMargin,
        currentY,
        18,
        Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000),
        FontWeight.bold);
    currentY += 8;

    // رسم خط تحت العنوان
    final linePaint = Paint()
      ..color =
          Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(leftMargin, currentY),
        Offset(templateWidth - rightMargin, currentY), linePaint);
    currentY += 25;

    // رسم البيانات في جدول احترافي
    for (final row in data) {
      if (row.length >= 2) {
        // رسم خلفية للصف (لون فاتح متناوب)
        final isEvenRow = data.indexOf(row) % 2 == 0;
        if (isEvenRow) {
          final backgroundPaint = Paint()..color = const Color(0xFFF8F9FA);
          canvas.drawRect(
              Rect.fromLTWH(leftMargin, currentY - 18,
                  templateWidth - leftMargin - rightMargin, 22),
              backgroundPaint);
        }

        // رسم التسمية
        _drawTextMobile(
            canvas,
            textPainter,
            '${row[0]}:',
            templateWidth - rightMargin,
            currentY,
            14,
            Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000),
            FontWeight.bold);

        // رسم القيمة
        _drawTextMobile(
            canvas,
            textPainter,
            row[1],
            templateWidth - rightMargin - 180,
            currentY,
            14,
            Colors.black87,
            FontWeight.bold);

        currentY += 24;
      }
    }

    return currentY;
  }

  /// رسم قسم نصي احترافي للموبايل
  static double _drawProfessionalTextSectionMobile(
      Canvas canvas,
      TextPainter textPainter,
      String sectionTitle,
      String content,
      double rightMargin,
      double leftMargin,
      double startY) {
    double currentY = startY;

    // رسم عنوان القسم
    _drawTextMobile(
        canvas,
        textPainter,
        sectionTitle,
        templateWidth - rightMargin,
        currentY,
        18,
        Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000),
        FontWeight.bold);
    currentY += 8;

    // رسم خط تحت العنوان
    final linePaint = Paint()
      ..color =
          Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(leftMargin, currentY),
        Offset(templateWidth - rightMargin, currentY), linePaint);
    currentY += 25;

    // حساب ارتفاع المحتوى
    final contentHeight = _calculateTextHeightMobile(textPainter, content,
        templateWidth - leftMargin - rightMargin - 40, 14);

    // رسم خلفية للمحتوى
    final backgroundPaint = Paint()..color = const Color(0xFFF8F9FA);
    canvas.drawRect(
        Rect.fromLTWH(leftMargin, currentY - 10,
            templateWidth - leftMargin - rightMargin, contentHeight + 20),
        backgroundPaint);

    // رسم إطار للمحتوى
    final borderPaint = Paint()
      ..color = const Color(0xFFE9ECEF)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawRect(
        Rect.fromLTWH(leftMargin, currentY - 10,
            templateWidth - leftMargin - rightMargin, contentHeight + 20),
        borderPaint);

    // رسم المحتوى
    currentY += _drawWrappedTextMobile(canvas, textPainter, content,
        leftMargin + 20, templateWidth - rightMargin - 20, currentY, 20);

    return currentY + 10;
  }

  /// رسم تذييل احترافي للموبايل
  static void _drawProfessionalFooterMobile(
      Canvas canvas,
      TextPainter textPainter,
      ParentCommunicationModel communication,
      double rightMargin,
      double leftMargin,
      double y) {
    // رسم خط فاصل
    final linePaint = Paint()
      ..color =
          Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(leftMargin, y),
        Offset(templateWidth - rightMargin, y), linePaint);

    // رسم التاريخ في الوسط
    _drawTextMobile(
        canvas,
        textPainter,
        'التاريخ: ${_formatDate(DateTime.now())}',
        templateWidth / 2,
        y + 30,
        12,
        Colors.grey[600]!,
        FontWeight.normal,
        textAlign: TextAlign.center);
  }

  /// حساب ارتفاع النص المطلوب للموبايل
  static double _calculateTextHeightMobile(
      TextPainter textPainter, String text, double maxWidth, double fontSize) {
    textPainter.text = TextSpan(
        text: text,
        style: TextStyle(
            fontSize: fontSize,
            fontFamily: fontFamily,
            color: Colors.black87,
            fontWeight: FontWeight.bold));
    textPainter.layout(maxWidth: maxWidth);
    return textPainter.height;
  }

  /// رسم نص متعدد الأسطر مع التفاف للموبايل
  static double _drawWrappedTextMobile(
      Canvas canvas,
      TextPainter textPainter,
      String text,
      double left,
      double right,
      double startY,
      double lineHeight) {
    final words = text.split(' ');
    String currentLine = '';
    double currentY = startY;
    final maxWidth = right - left;

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      textPainter.text = TextSpan(
          text: testLine,
          style: const TextStyle(
              fontSize: bodyFontSize,
              fontFamily: fontFamily,
              color: Colors.black87,
              fontWeight: FontWeight.bold));
      textPainter.layout();
      if (textPainter.width > maxWidth && currentLine.isNotEmpty) {
        _drawTextMobile(canvas, textPainter, currentLine, right, currentY,
            bodyFontSize, Colors.black87, FontWeight.bold);
        currentY += lineHeight;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      _drawTextMobile(canvas, textPainter, currentLine, right, currentY,
          bodyFontSize, Colors.black87, FontWeight.bold);
      currentY += lineHeight;
    }
    return currentY - startY;
  }

  /// رسم حقل متعدد الأسطر على القالب للموبايل
  static double _drawMultilineFieldOnTemplateMobile(
      Canvas canvas,
      TextPainter textPainter,
      String label,
      String text,
      double left,
      double right,
      double startY,
      double lineHeight) {
    // رسم التسمية
    _drawTextMobile(
        canvas,
        textPainter,
        label,
        right,
        startY,
        headerFontSize,
        Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000),
        FontWeight.bold);
    double currentY = startY + lineHeight;

    // رسم النص متعدد الأسطر بخط عريض
    final words = text.split(' ');
    String currentLine = '';
    final maxWidth = right - left - 100; // ترك مساحة للهامش

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      textPainter.text = TextSpan(
          text: testLine,
          style: const TextStyle(
              fontSize: bodyFontSize,
              fontFamily: fontFamily,
              color: Colors.black87,
              fontWeight: FontWeight.bold));
      textPainter.layout();
      if (textPainter.width > maxWidth && currentLine.isNotEmpty) {
        _drawTextMobile(canvas, textPainter, currentLine, right - 50, currentY,
            bodyFontSize, Colors.black87, FontWeight.bold);
        currentY += lineHeight;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      _drawTextMobile(canvas, textPainter, currentLine, right - 50, currentY,
          bodyFontSize, Colors.black87, FontWeight.bold);
      currentY += lineHeight;
    }
    return currentY - startY;
  }

  static void _drawMainBorderMobile(
      Canvas canvas, double x, double y, double width, double height) {
    final borderPaint = Paint()
      ..color =
          Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Rect.fromLTWH(x, y, width, height), borderPaint);
  }

  static void _drawHeaderMobile(
      Canvas canvas,
      TextPainter textPainter,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    final headerPaint = Paint()
      ..color =
          Color(int.parse(primaryColor.substring(1), radix: 16) + 0xFF000000);
    canvas.drawRect(Rect.fromLTWH(x, y, width, 100), headerPaint);

    _drawTextMobile(canvas, textPainter, 'تقرير تواصل مع ولي الأمر',
        x + width / 2, y + 40, titleFontSize, Colors.white, FontWeight.bold,
        textAlign: TextAlign.center);
    _drawTextMobile(canvas, textPainter, 'المدرسة: [اسم المدرسة]',
        x + width / 2, y + 70, headerFontSize, Colors.white, FontWeight.normal,
        textAlign: TextAlign.center);
  }

  static void _drawInfoSectionMobile(
      Canvas canvas,
      TextPainter textPainter,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    _drawTwoColumnTextMobile(canvas, textPainter, 'اسم الطالب:',
        communication.studentName, x + 20, y, width - 40, 25);
    _drawTwoColumnTextMobile(canvas, textPainter, 'الصف:',
        communication.classGrade, x + 20, y + 25, width - 40, 25);
    _drawTwoColumnTextMobile(canvas, textPainter, 'المعلم:',
        communication.teacherName, x + 20, y + 50, width - 40, 25);
    final formattedDate =
        '${communication.communicationDate.day}/${communication.communicationDate.month}/${communication.communicationDate.year}';
    _drawTwoColumnTextMobile(canvas, textPainter, 'التاريخ:', formattedDate,
        x + 20, y + 75, width - 40, 25);
  }

  static void _drawTwoColumnTextMobile(
      Canvas canvas,
      TextPainter textPainter,
      String label,
      String value,
      double x,
      double y,
      double width,
      double lineHeight) {
    _drawTextMobile(canvas, textPainter, label, x, y, headerFontSize,
        Colors.black87, FontWeight.bold);
    _drawTextMobile(canvas, textPainter, value, x + width / 2, y, bodyFontSize,
        Colors.black54, FontWeight.bold); // تغيير إلى bold
  }

  static void _drawDetailsSectionMobile(
      Canvas canvas,
      TextPainter textPainter,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    _drawTwoColumnTextMobile(canvas, textPainter, 'سبب التواصل:',
        communication.reasonArabic, x + 20, y, width - 40, 25);
    _drawTwoColumnTextMobile(canvas, textPainter, 'طريقة التواصل:',
        communication.methodArabic, x + 20, y + 25, width - 40, 25);
    _drawTwoColumnTextMobile(canvas, textPainter, 'المبادر:',
        communication.initiatorArabic, x + 20, y + 50, width - 40, 25);
  }

  static void _drawDividerMobile(
      Canvas canvas, double x, double y, double width) {
    final linePaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;
    canvas.drawLine(Offset(x + 20, y), Offset(x + width - 20, y), linePaint);
  }

  static double _drawMultilineTextMobile(
      Canvas canvas,
      TextPainter textPainter,
      String label,
      String text,
      double left,
      double right,
      double startY,
      double lineHeight,
      double labelFontSize,
      double textFontSize) {
    _drawTextMobile(canvas, textPainter, label, right, startY, labelFontSize,
        Colors.black87, FontWeight.bold);
    double currentY = startY + lineHeight;

    final words = text.split(' ');
    String currentLine = '';
    final maxWidth = right - left;

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      textPainter.text = TextSpan(
          text: testLine,
          style: TextStyle(
              fontSize: textFontSize,
              fontFamily: fontFamily,
              color: Colors.black54));
      textPainter.layout();
      if (textPainter.width > maxWidth && currentLine.isNotEmpty) {
        _drawTextMobile(canvas, textPainter, currentLine, right, currentY,
            textFontSize, Colors.black54, FontWeight.bold); // تغيير إلى bold
        currentY += lineHeight;
        currentLine = word;
      } else {
        currentLine = testLine;
      }
    }
    if (currentLine.isNotEmpty) {
      _drawTextMobile(canvas, textPainter, currentLine, right, currentY,
          textFontSize, Colors.black54, FontWeight.bold); // تغيير إلى bold
      currentY += lineHeight;
    }
    return currentY - startY;
  }

  static void _drawOfficialStampMobile(Canvas canvas,
      ParentCommunicationModel communication, double x, double y) {
    Color statusColor;
    String statusText;
    switch (communication.status) {
      case CommunicationStatus.approved:
        statusColor = Colors.green[800]!;
        statusText = 'معتمد';
        break;
      case CommunicationStatus.rejected:
        statusColor = Colors.red[800]!;
        statusText = 'مرفوض';
        break;
      default:
        statusColor = Colors.orange[800]!;
        statusText = 'قيد المراجعة';
    }
    final stampPaint = Paint()
      ..color = statusColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(x, y), 40, stampPaint);

    final textPainter = TextPainter(
        textDirection: TextDirection.rtl, textAlign: TextAlign.center);
    _drawTextMobile(canvas, textPainter, statusText, x, y + 5, headerFontSize,
        statusColor, FontWeight.bold,
        textAlign: TextAlign.center);
  }

  static void _drawFooterMobile(
      Canvas canvas,
      TextPainter textPainter,
      ParentCommunicationModel communication,
      double x,
      double y,
      double width) {
    final linePaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;
    canvas.drawLine(Offset(x + 20, y), Offset(x + width - 20, y), linePaint);

    _drawTextMobile(
        canvas,
        textPainter,
        'تاريخ الإنشاء: ${_formatDate(communication.createdAt)}',
        x + 20,
        y + 30,
        smallFontSize,
        Colors.grey[600]!,
        FontWeight.normal);
    _drawTextMobile(canvas, textPainter, 'التوقيع:', x + 20, y + 50,
        smallFontSize, Colors.grey[600]!, FontWeight.normal);
    _drawTextMobile(
        canvas,
        textPainter,
        '................................................',
        x + 80,
        y + 50,
        smallFontSize,
        Colors.grey[600]!,
        FontWeight.normal);
  }

  // --- دوال مشتركة ---

  static void _drawTextMobile(
      Canvas canvas,
      TextPainter textPainter,
      String text,
      double x,
      double y,
      double fontSize,
      Color color,
      FontWeight fontWeight,
      {TextAlign textAlign = TextAlign.right}) {
    textPainter.text = TextSpan(
        text: text,
        style: TextStyle(
            fontSize: fontSize,
            color: color,
            fontWeight: fontWeight,
            fontFamily: fontFamily));
    textPainter.textAlign = textAlign;
    textPainter.layout();

    double offsetX = x;
    if (textAlign == TextAlign.right) {
      offsetX = x - textPainter.width;
    } else if (textAlign == TextAlign.center) {
      offsetX = x - (textPainter.width / 2);
    }
    textPainter.paint(canvas, Offset(offsetX, y - textPainter.height));
  }

  static Future<bool> _saveAndShareMobile(
      Uint8List bytes, ParentCommunicationModel communication) async {
    if (kIsWeb) return false;
    try {
      final fileName = _generateFilename(communication);
      final directory = await getApplicationDocumentsDirectory();
      final file = io.File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)],
          text:
              'تقرير التواصل مع ولي أمر الطالب: ${communication.studentName}');
      return true;
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في حفظ ومشاركة الملف: $e');
      debugPrint('Stack trace: $stackTrace');
      return false;
    }
  }

  static void _downloadCanvasWeb(dynamic canvas, String filename) {
    if (!kIsWeb) return;
    final dataUrl = canvas.toDataUrl('image/png');
    final anchor = html.AnchorElement(href: dataUrl)
      ..download = filename
      ..click();
  }

  static String _generateFilename(ParentCommunicationModel communication) {
    final date = communication.communicationDate;
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final studentName = communication.studentName.replaceAll(' ', '_');
    final statusText = communication.statusArabic.replaceAll(' ', '_');
    return 'تقرير_تواصل_${studentName}_${dateStr}_$statusText.png';
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
