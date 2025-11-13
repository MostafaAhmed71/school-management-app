import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io' as io if (dart.library.io) 'dart:io';
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart'
    if (dart.library.io) 'package:share_plus/share_plus.dart';
import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import '../models/student_observation_report_model.dart';
import '../utils/helpers.dart';
import 'web_template_loader.dart';
import 'hostinger_upload_service.dart';

/// Web implementation of StudentObservationExportService
/// (migrated from other legacy files into a proper impl file)
class StudentObservationExportService {
  // --- نظام التصميم الموحد (Theme) ---

  /// تصدير تقرير ملاحظة الطالب بتصميم احترافي
  static Future<void> exportStudentObservationReportProfessionally(
    StudentObservationReportModel report,
  ) async {
    try {
      debugPrint('📤 تصدير تقرير ملاحظة الطالب: ${report.studentName}');

      if (kIsWeb) {
        await _exportForWeb(report);
      } else {
        await _exportForMobile(report);
      }

      debugPrint('✅ تم تصدير التقرير بنجاح');
    } catch (e) {
      debugPrint('❌ خطأ في تصدير التقرير: $e');
      throw Exception('خطأ في تصدير تقرير الملاحظات: $e');
    }
  }

  /// تصدير للويب
  static Future<void> _exportForWeb(
      StudentObservationReportModel report) async {
    final observations = report.completedObservations.toList();

    final canvas = html.CanvasElement(
      width: _ReportTheme.pageWidth,
      height: _ReportTheme.pageHeight,
    );
    final ctx = canvas.context2D;

    await _loadTemplateBackground(ctx);
    _drawStudentInfoCard(ctx, report);
    final tableEndY = _drawObservationsTable(ctx, observations);
    _drawSignatureSection(ctx, tableEndY);

    final filename = _generateFilename(report);
    _downloadCanvas(canvas, filename);
  }

  /// تصدير للـ Android/iOS
  static Future<void> _exportForMobile(
      StudentObservationReportModel report) async {
    final observations = report.completedObservations.toList();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // رسم الخلفية
    await _loadTemplateBackgroundMobile(canvas);

    // رسم معلومات الطالب
    _drawStudentInfoCardMobile(canvas, report);

    // رسم الجدول
    final tableEndY = _drawObservationsTableMobile(canvas, observations);

    // رسم قسم التوقيع
    _drawSignatureSectionMobile(canvas, tableEndY);

    // تحويل إلى صورة
    final picture = recorder.endRecording();
    final image =
        await picture.toImage(_ReportTheme.pageWidth, _ReportTheme.pageHeight);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    // حفظ ومشاركة الملف
    final filename = _generateFilename(report);
    await _saveAndShareMobile(pngBytes, filename);
  }

  /// حفظ ومشاركة الملف على الموبايل
  static Future<void> _saveAndShareMobile(
      Uint8List bytes, String filename) async {
    if (kIsWeb) return;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = io.File('${directory.path}/$filename');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'تقرير ملاحظات الطالب');
    } catch (e) {
      throw Exception('فشل في حفظ ومشاركة الملف: $e');
    }
  }

  /// تصدير التقرير ورفعه إلى Hostinger ثم إرجاع رابط التحميل (للاستخدام على الويب)
  /// على Android/iOS: يحفظ الملف محلياً ويرجع مسار الملف
  static Future<String> exportAndUploadStudentObservationReportProfessionally(
    StudentObservationReportModel report,
  ) async {
    try {
      if (kIsWeb) {
        // تصدير ورفع للويب
        return await _exportAndUploadForWeb(report);
      } else {
        // تصدير وحفظ على الموبايل
        return await _exportAndSaveForMobile(report);
      }
    } catch (e) {
      debugPrint('❌ خطأ في تصدير ورفع التقرير: $e');
      throw Exception('خطأ في تصدير ورفع التقرير: $e');
    }
  }

  /// تصدير ورفع للويب
  static Future<String> _exportAndUploadForWeb(
      StudentObservationReportModel report) async {
    final observations = report.completedObservations.toList();

    final canvas = html.CanvasElement(
      width: _ReportTheme.pageWidth,
      height: _ReportTheme.pageHeight,
    );
    final ctx = canvas.context2D;

    await _loadTemplateBackground(ctx);
    _drawStudentInfoCard(ctx, report);
    final tableEndY = _drawObservationsTable(ctx, observations);
    _drawSignatureSection(ctx, tableEndY);

    final filename = _generateFilename(report);

    // الحصول على الـ Blob من الكانفاس
    final blob = await canvas.toBlob();

    // رفع الـ Blob إلى Hostinger
    final uploadService = HostingerUploadService.instance;
    // ignore: argument_type_not_assignable
    final downloadUrl = await uploadService.uploadFileDirect(blob, filename);

    return downloadUrl;
  }

  /// تصدير وحفظ على الموبايل (يرجع مسار الملف المحلي)
  static Future<String> _exportAndSaveForMobile(
      StudentObservationReportModel report) async {
    final observations = report.completedObservations.toList();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // رسم الخلفية
    await _loadTemplateBackgroundMobile(canvas);

    // رسم معلومات الطالب
    _drawStudentInfoCardMobile(canvas, report);

    // رسم الجدول
    final tableEndY = _drawObservationsTableMobile(canvas, observations);

    // رسم قسم التوقيع
    _drawSignatureSectionMobile(canvas, tableEndY);

    // تحويل إلى صورة
    final picture = recorder.endRecording();
    final image =
        await picture.toImage(_ReportTheme.pageWidth, _ReportTheme.pageHeight);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    // حفظ الملف
    final filename = _generateFilename(report);
    final directory = await getApplicationDocumentsDirectory();
    final file = io.File('${directory.path}/$filename');
    await file.writeAsBytes(pngBytes);

    // إرجاع مسار الملف المحلي (يمكن استخدامه لمشاركة الملف)
    return file.path;
  }

  // --- The rest of the implementation (helpers for drawing, theme, etc.) ---
  // For brevity in this file we keep the implementation compact but functional.

  static double _calculateRowHeight(html.CanvasRenderingContext2D ctx,
      String text, double maxWidth, String columnKey) {
    const double minRowHeight = 70.0;
    final double lineHeight = columnKey == 'observations' ? 18.0 : 16.0;
    const double verticalPadding = 14.0;

    final lines = _wrapText(ctx, text, maxWidth);
    final calculatedHeight = (lines.length * lineHeight) + verticalPadding;

    return calculatedHeight > minRowHeight ? calculatedHeight : minRowHeight;
  }

  static Future<void> _loadTemplateBackground(
      html.CanvasRenderingContext2D ctx) async {
    try {
      final templateImage = await WebTemplateLoader.loadTemplateImageWithRetry(
        'assets/templates/temp.jpeg',
      );
      ctx.drawImageScaled(
        templateImage,
        0,
        0,
        _ReportTheme.pageWidth.toDouble(),
        ctx.canvas.height!.toDouble(),
      );
    } catch (e) {
      _drawStyledFallbackBackground(ctx);
    }
  }

  static void _drawStyledFallbackBackground(html.CanvasRenderingContext2D ctx) {
    final canvasHeight = ctx.canvas.height!;
    final gradient = ctx.createLinearGradient(0, 0, 0, canvasHeight);
    gradient.addColorStop(0, '#FFFFFF');
    gradient.addColorStop(1, '#F7F9FC');
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, _ReportTheme.pageWidth, canvasHeight);
  }

  static void _drawStudentInfoCard(
    html.CanvasRenderingContext2D ctx,
    StudentObservationReportModel report,
  ) {
    const cardY =
        _ReportTheme.templateHeaderHeight + _ReportTheme.contentStartMargin;
    final formattedDate = _formatDate(report.createdAt);

    const cardX = _ReportTheme.studentInfoCardLeftMargin;

    ctx.fillStyle = '#ffffffff';
    _drawRoundedRect(ctx, cardX, cardY, _ReportTheme.studentInfoCardWidth,
        _ReportTheme.studentInfoCardHeight, 6);
    ctx.fill();

    ctx.strokeStyle = '#2C5282';
    ctx.lineWidth = 2;
    _drawRoundedRect(ctx, cardX, cardY, _ReportTheme.studentInfoCardWidth,
        _ReportTheme.studentInfoCardHeight, 6);
    ctx.stroke();

    String className;
    if (report.grade != null && report.educationLevel != null) {
      final gradeArabic =
          Helpers.getGradeArabic(report.grade!, report.educationLevel!);
      if (report.section != null) {
        className = '$gradeArabic - ${report.section}';
      } else {
        className = gradeArabic;
      }
    } else if (report.grade != null) {
      if (report.section != null) {
        className = 'الصف ${report.grade} - ${report.section}';
      } else {
        className = 'الصف ${report.grade}';
      }
    } else if (report.section != null) {
      className = 'فصل ${report.section}';
    } else {
      className = 'متعدد';
    }

    const topY = cardY + 15;
    _drawStudentInfoLine(ctx, topY, ' اسم الطالب :', report.studentName,
        'الصف:', className, 'التاريخ:', formattedDate, cardX, cardY);
  }

  static void _drawStudentInfoLine(
    html.CanvasRenderingContext2D ctx,
    double y,
    String label1,
    String value1,
    String label2,
    String value2,
    String label3,
    String value3,
    double cardX,
    double cardY,
  ) {
    final cardRightX = cardX + _ReportTheme.studentInfoCardWidth;
    final cardLeftX = cardX;
    final cardCenterX = cardLeftX + (_ReportTheme.studentInfoCardWidth / 2);

    final column1X = cardRightX - 100;
    final column2X = cardCenterX;
    final column3X = cardLeftX + 100;

    ctx.strokeStyle = '#E0E7EF';
    ctx.lineWidth = 1.5;

    final divider1X = (column1X + column2X) / 2;
    ctx.beginPath();
    ctx.moveTo(divider1X, cardY + 10);
    ctx.lineTo(divider1X, cardY + _ReportTheme.studentInfoCardHeight - 10);
    ctx.stroke();

    final divider2X = (column2X + column3X) / 2;
    ctx.beginPath();
    ctx.moveTo(divider2X, cardY + 10);
    ctx.lineTo(divider2X, cardY + _ReportTheme.studentInfoCardHeight - 10);
    ctx.stroke();

    ctx.textAlign = 'center';
    ctx.fillStyle = '#1976D2';
    ctx.font = 'bold 13px ${_ReportTheme.arabicFontFamily}';
    ctx.fillText(label1, column1X, y);

    ctx.fillStyle = '#000000';
    ctx.font = 'bold 16px ${_ReportTheme.arabicFontFamily}';
    ctx.fillText(value1, column1X, y + 20);

    ctx.fillStyle = '#1976D2';
    ctx.font = 'bold 13px ${_ReportTheme.arabicFontFamily}';
    ctx.textAlign = 'center';
    ctx.fillText(label2, column2X, y);

    ctx.fillStyle = '#000000';
    ctx.font = 'bold 16px ${_ReportTheme.arabicFontFamily}';
    ctx.fillText(value2, column2X, y + 20);

    ctx.fillStyle = '#1976D2';
    ctx.font = 'bold 13px ${_ReportTheme.arabicFontFamily}';
    ctx.textAlign = 'center';
    ctx.fillText(label3, column3X, y);

    ctx.fillStyle = '#000000';
    ctx.font = 'bold 16px ${_ReportTheme.arabicFontFamily}';
    ctx.fillText(value3, column3X, y + 20);
  }

  static double _drawObservationsTable(
    html.CanvasRenderingContext2D ctx,
    List<TeacherObservation> observations,
  ) {
    _drawTableHeader(ctx);
    double currentY = _ReportTheme.tableStartY + _ReportTheme.tableHeaderHeight;

    final rowHeights = <double>[];
    for (final observation in observations) {
      double maxCellHeight = 0;
      for (final column in _ReportTheme.tableColumns) {
        final text = _extractCellData(observation, column.key);
        final cellHeight =
            _calculateRowHeight(ctx, text, column.width, column.key);
        if (cellHeight > maxCellHeight) {
          maxCellHeight = cellHeight;
        }
      }
      rowHeights.add(maxCellHeight);
    }

    final totalRowsHeight =
        rowHeights.isNotEmpty ? rowHeights.reduce((a, b) => a + b) : 0.0;
    double scaleFactor = 1.0;
    const availableHeight = _ReportTheme.pageHeight -
        _ReportTheme.tableStartY -
        _ReportTheme.tableHeaderHeight -
        100;
    if (totalRowsHeight > availableHeight && totalRowsHeight > 0) {
      scaleFactor = availableHeight / totalRowsHeight;
    }

    for (int i = 0; i < observations.length; i++) {
      final scaledRowHeight = rowHeights[i] * scaleFactor;
      _drawTableRow(ctx, observations[i], currentY, i.isEven, scaledRowHeight);
      currentY += scaledRowHeight;
    }

    return currentY;
  }

  static void _drawTableHeader(html.CanvasRenderingContext2D ctx) {
    const headerY = _ReportTheme.tableStartY;

    ctx.fillStyle = _ReportTheme.tableHeaderColor;
    ctx.fillRect(_ReportTheme.contentMargin, headerY, _ReportTheme.contentWidth,
        _ReportTheme.tableHeaderHeight);

    ctx.fillStyle = _ReportTheme.headerTextColor;
    ctx.font = 'bold 14px ${_ReportTheme.arabicFontFamily}';
    ctx.textAlign = 'center';

    for (final column in _ReportTheme.tableColumns) {
      ctx.fillText(column.title, column.x, headerY + 25);
    }
  }

  static void _drawTableRow(
    html.CanvasRenderingContext2D ctx,
    TeacherObservation observation,
    double y,
    bool isEven,
    double rowHeight,
  ) {
    ctx.fillStyle =
        isEven ? _ReportTheme.tableRowColorAlt : _ReportTheme.tableRowColor;
    ctx.fillRect(
        _ReportTheme.contentMargin, y, _ReportTheme.contentWidth, rowHeight);

    ctx.strokeStyle = _ReportTheme.tableBorderColor;
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.moveTo(_ReportTheme.contentMargin, y + rowHeight);
    ctx.lineTo(
        _ReportTheme.pageWidth - _ReportTheme.contentMargin, y + rowHeight);
    ctx.stroke();

    ctx.fillStyle = _ReportTheme.primaryTextColor;
    ctx.font = 'bold 12px Arial';
    ctx.textAlign = 'center';

    for (final column in _ReportTheme.tableColumns) {
      final text = _extractCellData(observation, column.key);
      _drawCellContent(
          ctx, column.x, y, column.width, rowHeight, text, column.key);
    }
  }

  static void _drawSignatureSection(
      html.CanvasRenderingContext2D ctx, double tableEndY) {
    final sectionY = tableEndY + 20;

    ctx.strokeStyle = _ReportTheme.primaryTextColor;
    ctx.lineWidth = 1;
    ctx.setLineDash([5, 5]);
    ctx.beginPath();
    ctx.moveTo(_ReportTheme.contentMargin, sectionY);
    ctx.lineTo(_ReportTheme.pageWidth - _ReportTheme.contentMargin, sectionY);
    ctx.stroke();
    ctx.setLineDash([]);

    ctx.fillStyle = _ReportTheme.primaryTextColor;
    ctx.font = 'bold 14px ${_ReportTheme.arabicFontFamily}';
    ctx.textAlign = 'right';

    ctx.beginPath();
    ctx.moveTo(_ReportTheme.pageWidth - 200, sectionY + 40);
    ctx.lineTo(_ReportTheme.pageWidth - _ReportTheme.contentMargin - 20,
        sectionY + 40);
    ctx.stroke();

    ctx.fillText(
        'معتمد من مدير المدرسة',
        _ReportTheme.pageWidth - _ReportTheme.contentMargin - 20,
        sectionY + 60);
  }

  static void _drawCellContent(html.CanvasRenderingContext2D ctx, double x,
      double y, double width, double height, String text, String columnKey) {
    ctx.save();

    if (columnKey == 'observations') {
      ctx.font = 'bold 14px Arial';
    }

    final lines = _wrapText(ctx, text, width - 10);
    final double lineHeight = columnKey == 'observations' ? 18.0 : 16.0;
    const double topPadding = 12.0;
    final maxLines = ((height - topPadding) / lineHeight).floor();

    ctx.direction = 'rtl';

    for (int i = 0; i < lines.length && i < maxLines; i++) {
      ctx.fillText(lines[i], x, y + topPadding + (i * lineHeight));
    }

    ctx.restore();
  }

  static String _extractCellData(TeacherObservation observation, String key) {
    switch (key) {
      case 'subject':
        return observation.subject;
      case 'observations':
        return observation.observations?.isNotEmpty == true
            ? observation.observations!
            : 'لا توجد ملاحظات';
      case 'teacherName':
        return observation.teacherName;
      case 'phoneNumber':
        return observation.phoneNumber?.isNotEmpty == true
            ? observation.phoneNumber!
            : '-';
      default:
        return '';
    }
  }

  static void _drawRoundedRect(html.CanvasRenderingContext2D ctx, double x,
      double y, double width, double height, double radius) {
    ctx.beginPath();
    ctx.moveTo(x + radius, y);
    ctx.lineTo(x + width - radius, y);
    ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
    ctx.lineTo(x + width, y + height - radius);
    ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
    ctx.lineTo(x + radius, y + height);
    ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
    ctx.lineTo(x, y + radius);
    ctx.quadraticCurveTo(x, y, x + radius, y);
    ctx.closePath();
  }

  static List<String> _wrapText(
      html.CanvasRenderingContext2D ctx, String text, double maxWidth) {
    if (text.isEmpty) return [''];

    final words = text.split(' ');
    final lines = <String>[];
    String currentLine = '';

    for (final word in words) {
      final wordMetrics = ctx.measureText(word);

      if (wordMetrics != null && wordMetrics.width > maxWidth) {
        if (currentLine.isNotEmpty) {
          lines.add(currentLine);
          currentLine = '';
        }

        String remainingWord = word;
        while (remainingWord.isNotEmpty) {
          String chunk = '';
          for (int i = 1; i <= remainingWord.length; i++) {
            final testChunk = remainingWord.substring(0, i);
            final chunkMetrics = ctx.measureText(testChunk);
            if (chunkMetrics != null && chunkMetrics.width <= maxWidth) {
              chunk = testChunk;
            } else {
              break;
            }
          }

          if (chunk.isEmpty) {
            chunk = remainingWord.substring(0, 1);
          }

          lines.add(chunk);
          remainingWord = remainingWord.substring(chunk.length);
        }
      } else {
        final testLine = currentLine.isEmpty ? word : '$currentLine $word';
        final metrics = ctx.measureText(testLine);

        if (metrics != null && metrics.width <= maxWidth) {
          currentLine = testLine;
        } else {
          if (currentLine.isNotEmpty) {
            lines.add(currentLine);
          }
          currentLine = word;
        }
      }
    }

    if (currentLine.isNotEmpty) {
      lines.add(currentLine);
    }

    return lines.isEmpty ? [''] : lines;
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }

  static String _generateFilename(StudentObservationReportModel report) {
    // تنظيف اسم الطالب من الأحرف الخاصة
    final cleanStudentName = _cleanFileName(report.studentName);
    // استخدام تاريخ بسيط (سنة-شهر-يوم)
    final now = DateTime.now();
    final dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    // إضافة وقت بسيط (ساعة-دقيقة) لتجنب التكرار
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    return 'تقرير_ملاحظة_${cleanStudentName}_${dateStr}_$timeStr.png';
  }

  /// تنظيف اسم الملف من الأحرف الخاصة
  static String _cleanFileName(String name) {
    // استبدال المسافات بشرطة سفلية
    var cleaned = name.replaceAll(RegExp(r'\s+'), '_');
    // إزالة الأحرف الخاصة (الاحتفاظ بالأحرف العربية والإنجليزية والأرقام والشرطات)
    cleaned =
        cleaned.replaceAll(RegExp(r'[^\w\u0600-\u06FF_-]', unicode: true), '');
    // إزالة الشرطات المكررة
    cleaned = cleaned.replaceAll(RegExp(r'_+'), '_');
    // إزالة الشرطات من البداية والنهاية
    cleaned = cleaned.replaceAll(RegExp(r'^_+|_+$'), '');
    return cleaned.isEmpty ? 'student' : cleaned;
  }

  static void _downloadCanvas(html.CanvasElement canvas, String filename) {
    if (!kIsWeb) return;
    canvas.toBlob().then((blob) {
      final url = html.Url.createObjectUrl(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    });
  }

  /// تحميل ورسم القالب على الموبايل
  static Future<void> _loadTemplateBackgroundMobile(Canvas canvas) async {
    try {
      final ByteData data = await rootBundle.load('assets/templates/temp.jpeg');
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image image = frameInfo.image;

      final paint = Paint();
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(0, 0, _ReportTheme.pageWidth.toDouble(),
            _ReportTheme.pageHeight.toDouble()),
        paint,
      );
    } catch (e) {
      debugPrint('⚠️ فشل في تحميل القالب، استخدام خلفية بديلة: $e');
      // خلفية بديلة
      final gradientPaint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          Offset(0, _ReportTheme.pageHeight.toDouble()),
          [Colors.white, const Color(0xFFF7F9FC)],
        );
      canvas.drawRect(
        Rect.fromLTWH(0, 0, _ReportTheme.pageWidth.toDouble(),
            _ReportTheme.pageHeight.toDouble()),
        gradientPaint,
      );
    }
  }

  /// رسم معلومات الطالب على الموبايل
  static void _drawStudentInfoCardMobile(
    Canvas canvas,
    StudentObservationReportModel report,
  ) {
    const cardY =
        _ReportTheme.templateHeaderHeight + _ReportTheme.contentStartMargin;
    final formattedDate = _formatDate(report.createdAt);
    const cardX = _ReportTheme.studentInfoCardLeftMargin;

    // رسم البطاقة
    final cardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(cardX, cardY, _ReportTheme.studentInfoCardWidth,
          _ReportTheme.studentInfoCardHeight),
      const Radius.circular(6),
    );
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRRect(cardRect, bgPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF2C5282)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(cardRect, borderPaint);

    // معلومات الطالب
    String className;
    if (report.grade != null && report.educationLevel != null) {
      final gradeArabic =
          Helpers.getGradeArabic(report.grade!, report.educationLevel!);
      if (report.section != null) {
        className = '$gradeArabic - ${report.section}';
      } else {
        className = gradeArabic;
      }
    } else if (report.grade != null) {
      if (report.section != null) {
        className = 'الصف ${report.grade} - ${report.section}';
      } else {
        className = 'الصف ${report.grade}';
      }
    } else if (report.section != null) {
      className = 'فصل ${report.section}';
    } else {
      className = 'متعدد';
    }

    const topY = cardY + 15;
    _drawStudentInfoLineMobile(
        canvas,
        topY,
        ' اسم الطالب :',
        report.studentName,
        'الصف:',
        className,
        'التاريخ:',
        formattedDate,
        cardX,
        cardY);
  }

  /// رسم سطر معلومات الطالب على الموبايل
  static void _drawStudentInfoLineMobile(
    Canvas canvas,
    double y,
    String label1,
    String value1,
    String label2,
    String value2,
    String label3,
    String value3,
    double cardX,
    double cardY,
  ) {
    final cardRightX = cardX + _ReportTheme.studentInfoCardWidth;
    final cardLeftX = cardX;
    final cardCenterX = cardLeftX + (_ReportTheme.studentInfoCardWidth / 2);

    final column1X = cardRightX - 100;
    final column2X = cardCenterX;
    final column3X = cardLeftX + 100;

    // رسم الخطوط الفاصلة
    final dividerPaint = Paint()
      ..color = const Color(0xFFE0E7EF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final divider1X = (column1X + column2X) / 2;
    canvas.drawLine(
      Offset(divider1X, cardY + 10),
      Offset(divider1X, cardY + _ReportTheme.studentInfoCardHeight - 10),
      dividerPaint,
    );

    final divider2X = (column2X + column3X) / 2;
    canvas.drawLine(
      Offset(divider2X, cardY + 10),
      Offset(divider2X, cardY + _ReportTheme.studentInfoCardHeight - 10),
      dividerPaint,
    );

    // رسم النصوص
    const labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF1976D2),
      fontFamily: _ReportTheme.arabicFontFamily,
      height: 1.2,
    );
    const valueStyle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black,
      fontFamily: _ReportTheme.arabicFontFamily,
      height: 1.2,
    );

    // العمود الأول
    final label1Painter = TextPainter(
      text: TextSpan(text: label1, style: labelStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    label1Painter.layout();
    label1Painter.paint(canvas,
        Offset(column1X - label1Painter.width / 2, y - label1Painter.height));

    final value1Painter = TextPainter(
      text: TextSpan(text: value1, style: valueStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    value1Painter.layout();
    value1Painter.paint(
        canvas,
        Offset(
            column1X - value1Painter.width / 2, y + 20 - value1Painter.height));

    // العمود الثاني
    final label2Painter = TextPainter(
      text: TextSpan(text: label2, style: labelStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    label2Painter.layout();
    label2Painter.paint(canvas,
        Offset(column2X - label2Painter.width / 2, y - label2Painter.height));

    final value2Painter = TextPainter(
      text: TextSpan(text: value2, style: valueStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    value2Painter.layout();
    value2Painter.paint(
        canvas,
        Offset(
            column2X - value2Painter.width / 2, y + 20 - value2Painter.height));

    // العمود الثالث
    final label3Painter = TextPainter(
      text: TextSpan(text: label3, style: labelStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    label3Painter.layout();
    label3Painter.paint(canvas,
        Offset(column3X - label3Painter.width / 2, y - label3Painter.height));

    final value3Painter = TextPainter(
      text: TextSpan(text: value3, style: valueStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    value3Painter.layout();
    value3Painter.paint(
        canvas,
        Offset(
            column3X - value3Painter.width / 2, y + 20 - value3Painter.height));
  }

  /// رسم الجدول على الموبايل
  static double _drawObservationsTableMobile(
    Canvas canvas,
    List<TeacherObservation> observations,
  ) {
    _drawTableHeaderMobile(canvas);
    double currentY = _ReportTheme.tableStartY + _ReportTheme.tableHeaderHeight;

    for (final observation in observations) {
      final rowHeight = _calculateRowHeightMobile(observation);
      _drawTableRowMobile(canvas, observation, currentY,
          observations.indexOf(observation).isEven, rowHeight);
      currentY += rowHeight;
    }

    return currentY;
  }

  /// حساب ارتفاع الصف على الموبايل
  static double _calculateRowHeightMobile(TeacherObservation observation) {
    const double minRowHeight = 70.0;
    const double lineHeight = 18.0;
    const double verticalPadding = 14.0;

    final observationsText = observation.observations?.isNotEmpty == true
        ? observation.observations!
        : 'لا توجد ملاحظات';
    final lines = _wrapTextMobile(
        observationsText, _ReportTheme.tableColumns[1].width - 10);
    final calculatedHeight = (lines.length * lineHeight) + verticalPadding;

    return calculatedHeight > minRowHeight ? calculatedHeight : minRowHeight;
  }

  /// تقسيم النص على الموبايل
  static List<String> _wrapTextMobile(String text, double maxWidth) {
    if (text.isEmpty) return [''];

    final words = text.split(' ');
    final lines = <String>[];
    String currentLine = '';

    for (final word in words) {
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final textPainter = TextPainter(
        text: TextSpan(
          text: testLine,
          style: const TextStyle(
              fontSize: 14, fontFamily: _ReportTheme.arabicFontFamily),
        ),
        textDirection: TextDirection.rtl,
      );
      textPainter.layout();

      if (textPainter.width <= maxWidth) {
        currentLine = testLine;
      } else {
        if (currentLine.isNotEmpty) {
          lines.add(currentLine);
        }
        currentLine = word;
      }
    }

    if (currentLine.isNotEmpty) {
      lines.add(currentLine);
    }

    return lines.isEmpty ? [''] : lines;
  }

  /// رسم رأس الجدول على الموبايل
  static void _drawTableHeaderMobile(Canvas canvas) {
    const headerY = _ReportTheme.tableStartY;

    // خلفية الرأس
    final headerPaint = Paint()..color = const Color(0xFF2C5282);
    canvas.drawRect(
      const Rect.fromLTWH(_ReportTheme.contentMargin, headerY,
          _ReportTheme.contentWidth, _ReportTheme.tableHeaderHeight),
      headerPaint,
    );

    // نص العناوين
    const headerTextStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: _ReportTheme.arabicFontFamily,
      height: 1.2,
    );

    for (final column in _ReportTheme.tableColumns) {
      final painter = TextPainter(
        text: TextSpan(text: column.title, style: headerTextStyle),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      painter.layout();
      painter.paint(
        canvas,
        Offset(column.x - painter.width / 2, headerY + 25 - painter.height),
      );
    }
  }

  /// رسم صف من الجدول على الموبايل
  static void _drawTableRowMobile(
    Canvas canvas,
    TeacherObservation observation,
    double y,
    bool isEven,
    double rowHeight,
  ) {
    // خلفية الصف
    final rowPaint = Paint()
      ..color = isEven ? const Color(0xFFF8FAFB) : Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(
          _ReportTheme.contentMargin, y, _ReportTheme.contentWidth, rowHeight),
      rowPaint,
    );

    // خط تحت الصف
    final borderPaint = Paint()
      ..color = const Color(0xFFE0E7EF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(_ReportTheme.contentMargin, y + rowHeight),
      Offset(
          _ReportTheme.pageWidth - _ReportTheme.contentMargin, y + rowHeight),
      borderPaint,
    );

    // رسم محتوى الخلايا
    const cellTextStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF1A1A1A),
      fontFamily: _ReportTheme.arabicFontFamily,
      height: 1.2,
    );

    for (final column in _ReportTheme.tableColumns) {
      final text = _extractCellData(observation, column.key);
      _drawCellContentMobile(
          canvas, column.x, y, column.width, rowHeight, text, column.key);
    }
  }

  /// رسم محتوى الخلية على الموبايل
  static void _drawCellContentMobile(
    Canvas canvas,
    double x,
    double y,
    double width,
    double height,
    String text,
    String columnKey,
  ) {
    final fontSize = columnKey == 'observations' ? 14.0 : 12.0;
    final cellTextStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF1A1A1A),
      fontFamily: _ReportTheme.arabicFontFamily,
      height: 1.2,
    );

    final lines = _wrapTextMobile(text, width - 10);
    const double lineHeight = 18.0;
    const double topPadding = 12.0;
    final maxLines = ((height - topPadding) / lineHeight).floor();

    for (int i = 0; i < lines.length && i < maxLines; i++) {
      final linePainter = TextPainter(
        text: TextSpan(text: lines[i], style: cellTextStyle),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      linePainter.layout();
      linePainter.paint(
        canvas,
        Offset(x - linePainter.width / 2,
            y + topPadding + (i * lineHeight) - linePainter.height),
      );
    }
  }

  /// رسم قسم التوقيع على الموبايل
  static void _drawSignatureSectionMobile(Canvas canvas, double tableEndY) {
    final sectionY = tableEndY + 20;

    // خط فاصل
    final dividerPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final dashPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // رسم خط متقطع يدوياً
    for (double i = _ReportTheme.contentMargin;
        i < _ReportTheme.pageWidth - _ReportTheme.contentMargin;
        i += 10) {
      canvas.drawLine(
        Offset(i, sectionY),
        Offset(i + 5, sectionY),
        dashPaint,
      );
    }

    // خط التوقيع
    canvas.drawLine(
      Offset(_ReportTheme.pageWidth - 200, sectionY + 40),
      Offset(_ReportTheme.pageWidth - _ReportTheme.contentMargin - 20,
          sectionY + 40),
      dividerPaint,
    );

    // نص التوقيع
    final signaturePainter = TextPainter(
      text: const TextSpan(
        text: 'معتمد من مدير المدرسة',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1A1A1A),
          fontFamily: _ReportTheme.arabicFontFamily,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );
    signaturePainter.layout();
    signaturePainter.paint(
      canvas,
      Offset(_ReportTheme.pageWidth - _ReportTheme.contentMargin - 20,
          sectionY + 60 - signaturePainter.height),
    );
  }
}

class _ReportTheme {
  const _ReportTheme();

  static const int pageWidth = 794;
  static const int pageHeight = 1123;
  static const double contentMargin = 30.0;
  static const double contentWidth = pageWidth - (contentMargin * 2);
  static const double contentStartMargin = 30.0;
  static const double studentInfoCardWidth = 630.0;
  static const double studentInfoCardLeftMargin = 110.0;
  static const double templateHeaderHeight = 180.0;

  static const String arabicFontFamily =
      'Tajawal, Cairo, "Segoe UI", Tahoma, Arial, sans-serif';

  static const String primaryTextColor = '#1A1A1A';
  static const String headerTextColor = '#FFFFFF';
  static const String tableHeaderColor = '#2C5282';
  static const String tableRowColor = '#FFFFFF';
  static const String tableRowColorAlt = '#F8FAFB';
  static const String tableBorderColor = '#E0E7EF';

  static const double studentInfoCardHeight = 65.0;
  static const double contentSpacing = 130.0;
  static const double tableHeaderHeight = 40.0;
  static const double tableStartY = templateHeaderHeight +
      contentStartMargin +
      studentInfoCardHeight +
      contentSpacing;

  static const List<ColumnConfig> tableColumns = [
    ColumnConfig(
      key: 'subject',
      title: 'المادة',
      width: 150.0,
      x: 720.0,
    ),
    ColumnConfig(
      key: 'observations',
      title: 'الملاحظات',
      width: 370.0,
      x: 450.0,
    ),
    ColumnConfig(
      key: 'teacherName',
      title: 'اسم المعلم',
      width: 130.0,
      x: 200.0,
    ),
    ColumnConfig(
      key: 'phoneNumber',
      title: 'رقم الجوال',
      width: 90.0,
      x: 100.0,
    ),
  ];
}

class ColumnConfig {
  final String key;
  final String title;
  final double width;
  final double x;

  const ColumnConfig({
    required this.key,
    required this.title,
    required this.width,
    required this.x,
  });
}
