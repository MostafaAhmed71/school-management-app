import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:math' as math;
import 'dart:io' as io if (dart.library.io) 'dart:io';
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart'
    if (dart.library.io) 'package:share_plus/share_plus.dart';
import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import '../models/weekly_plan_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import '../models/user_model.dart';
import 'web_template_loader.dart';

/// خدمة تصدير الجدول الأسبوعي الاحترافية مطابقة للتصميم في الصورة
class ProfessionalWeeklyPlanExportService {
  static const String fontFamily = 'Cairo, Arial, sans-serif';
  // إعدادات القالب
  static const int templateWidth = 794;
  static const int templateHeight = 1123;
  // مواضع النصوص في الهيدر (مطابقة للصورة)
  static const double classInfoX = 400; // موضع معلومات الصف
  static const double classInfoY = 180; // الخطة الدراسية لصف
  static const double weekInfoY = 220; // الأسبوع
  // إعدادات الجدول (داخل القالب مطابق للصورة)
  static const double tableStartX =
      65; // بداية الجدول من اليسار (تحريك خفيف لليمين)
  static const double tableStartY = 255; // بداية الجدول من الأعلى (داخل القالب)
  static const double tableWidth = 675; // عرض الجدول الكامل (يملأ القالب)
  // ارتفاع الجدول سيتم حسابه ديناميكياً بناءً على عدد الصفوف
  static double get tableHeight =>
      headerRowHeight + (30 * dataRowHeight); // 5 أيام × 6 حصص = 30 صف
  // أعمدة الجدول (ترتيب من اليمين إلى اليسار: الدرس، المادة، الحصة، اليوم)
  static const double lessonColumnWidth =
      395; // عمود الدرس (الأوسع - أقصى اليمين)
  static const double subjectColumnWidth = 140; // عمود المادة
  static const double periodColumnWidth = 60; // عمود الحصة
  static const double dayColumnWidth = 80; // عمود اليوم (أقصى اليسار)
  // ارتفاع الصفوف (مطابق للصورة)
  static const double headerRowHeight = 40; // ارتفاع صف العناوين
  static const double dataRowHeight = 23; // ارتفاع صفوف البيانات (أصغر)
  // أيام الأسبوع وعدد الحصص لكل يوم
  static const Map<WeekDay, int> daysAndPeriods = {
    WeekDay.sunday: 6,
    WeekDay.monday: 6,
    WeekDay.tuesday: 6,
    WeekDay.wednesday: 6,
    WeekDay.thursday: 6, // 6 حصص لجميع الأيام (من الأحد إلى الخميس)
  };
  // إعدادات الخطوط (محسنة للوضوح)
  static const double headerFontSize = 16;
  static const double dataFontSize = 15; // زيادة حجم الخط للوضوح
  static const double titleFontSize = 20;
  static const double weekFontSize = 18;
  // الألوان (مطابقة للقالب الجديد)
  static const String headerBackgroundColor =
      '#5B9BD5'; // لون خلفية العناوين - أزرق مطابق للقالب
  static const String dayBackgroundColor =
      '#FFFFFF'; // خلفية بيضاء للأيام (بدون ألوان)
  static const String borderColor = '#5B9BD5'; // لون الحدود - أزرق مطابق للقالب
  static const String textColor = '#2C3E50'; // لون النص - أزرق داكن
  static const String alternateRowColor = '#FFFFFF'; // خلفية بيضاء (بدون تمييز)
  static const String orangeAccentColor = '#FF9500'; // اللون البرتقالي للتمييز
  /// تصدير الخطة الأسبوعية للفصل مع التصميم الاحترافي
  static Future<void> exportWeeklyPlanProfessionally(
      AggregatedWeeklyPlan aggregatedPlan) async {
    try {
      if (kIsWeb) {
        await _exportForWeb(aggregatedPlan);
      } else {
        await _exportForMobile(aggregatedPlan);
      }
    } catch (e) {
      debugPrint('❌ خطأ في تصدير الخطة الأسبوعية الاحترافية: $e');
      throw Exception('فشل في تصدير الخطة الأسبوعية الاحترافية: $e');
    }
  }

  /// تصدير للويب
  static Future<void> _exportForWeb(AggregatedWeeklyPlan aggregatedPlan) async {
    final canvas =
        html.CanvasElement(width: templateWidth, height: templateHeight);
    final ctx = canvas.context2D;
    // تحميل القالب كخلفية
    await _loadAndDrawTemplate(ctx);
    // كتابة معلومات الصف والأسبوع
    _writeClassAndWeekInfo(ctx, aggregatedPlan);
    // رسم الجدول الأسبوعي الاحترافي
    _drawProfessionalWeeklyScheduleTable(ctx, aggregatedPlan);
    // تحميل الملف
    final dataUrl = canvas.toDataUrl('image/png');
    final anchor = html.AnchorElement(href: dataUrl);
    final gradeArabic =
        _getGradeArabic(aggregatedPlan.grade, aggregatedPlan.educationLevel);
    final weekText = _getArabicWeekText(aggregatedPlan.weekNumber);
    anchor.download =
        'خطة_أسبوعية_احترافية_${gradeArabic}_${aggregatedPlan.section}_$weekText.png';
    anchor.click();
  }

  /// تصدير للـ Android/iOS
  static Future<void> _exportForMobile(
      AggregatedWeeklyPlan aggregatedPlan) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // رسم الخلفية
    await _loadAndDrawTemplateMobile(canvas);

    // كتابة معلومات الصف والأسبوع
    _writeClassAndWeekInfoMobile(canvas, aggregatedPlan);

    // رسم الجدول الأسبوعي الاحترافي
    _drawProfessionalWeeklyScheduleTableMobile(canvas, aggregatedPlan);

    // تحويل إلى صورة
    final picture = recorder.endRecording();
    final image = await picture.toImage(templateWidth, templateHeight);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    // حفظ ومشاركة الملف
    final gradeArabic =
        _getGradeArabic(aggregatedPlan.grade, aggregatedPlan.educationLevel);
    final weekText = _getArabicWeekText(aggregatedPlan.weekNumber);
    final filename =
        'خطة_أسبوعية_احترافية_${gradeArabic}_${aggregatedPlan.section}_$weekText.png';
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
      await Share.shareXFiles([XFile(file.path)],
          text: 'الخطة الأسبوعية الاحترافية');
    } catch (e) {
      throw Exception('فشل في حفظ ومشاركة الملف: $e');
    }
  }

  /// تحميل ورسم القالب كخلفية
  static Future<void> _loadAndDrawTemplate(
      html.CanvasRenderingContext2D ctx) async {
    try {
      // تسجيل محاولة تحميل القالب
      html.window.console
          .log('🔄 محاولة تحميل القالب: assets/templates/plane temp.jpeg');

      // استخدام القالب العادي للمتوسط والثانوي
      final templateImage = await WebTemplateLoader.loadTemplateImageWithRetry(
        'assets/templates/plane temp.jpeg',
      );

      // تسجيل نجاح التحميل
      html.window.console.log('✅ تم تحميل القالب بنجاح');
      html.window.console.log(
          '📏 أبعاد القالب: ${templateImage.width} x ${templateImage.height}');

      ctx.drawImageScaled(
        templateImage,
        0,
        0,
        templateWidth.toDouble(),
        templateHeight.toDouble(),
      );

      html.window.console.log('✅ تم رسم القالب على الكانفاس بنجاح');
    } catch (e) {
      // تسجيل تفصيلي للخطأ
      html.window.console.error('❌ فشل في تحميل القالب: $e');
      html.window.console.error('📍 نوع الخطأ: ${e.runtimeType}');

      // في حالة حدوث خطأ، نرسم خلفية بيضاء مع إشارة للخطأ
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, templateWidth, templateHeight);

      // رسم رسالة تشير إلى عدم تحميل القالب
      ctx.fillStyle = '#FF0000';
      ctx.font = 'bold 16px Arial';
      ctx.textAlign = 'center';
      ctx.fillText(
        'تعذر تحميل القالب - تم استخدام خلفية بديلة',
        templateWidth / 2,
        50,
      );

      html.window.console.warn('⚠️ تم استخدام خلفية بيضاء بديلة');
    }
  }

  /// تحميل ورسم القالب على الموبايل
  static Future<void> _loadAndDrawTemplateMobile(Canvas canvas) async {
    try {
      // محاولة تحميل القالب
      final ByteData data =
          await rootBundle.load('assets/templates/plane temp.jpeg');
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
      debugPrint('⚠️ فشل في تحميل القالب، استخدام خلفية بيضاء: $e');
      // خلفية بيضاء بديلة
      final paint = Paint()..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(
            0, 0, templateWidth.toDouble(), templateHeight.toDouble()),
        paint,
      );
    }
  }

  /// كتابة معلومات الصف والأسبوع بتصميم احترافي محسن
  static void _writeClassAndWeekInfo(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    // إعداد الخط للنصوص
    ctx.fillStyle = textColor;
    ctx.textAlign = 'center';
    // كتابة معلومات الصف بتصميم محسن
    ctx.font = 'bold ${titleFontSize + 2}px $fontFamily';

    final gradeArabic =
        _getGradeArabic(aggregatedPlan.grade, aggregatedPlan.educationLevel);
    final classInfo =
        'الخطة الدراسية صف $gradeArabic / ${aggregatedPlan.section}';
    ctx.fillText(classInfo, classInfoX, classInfoY);
    // كتابة رقم الأسبوع بلون مميز
    ctx.fillStyle = orangeAccentColor; // لون برتقالي للتمييز
    ctx.font = 'bold ${weekFontSize + 1}px $fontFamily';
    final weekText = _getArabicWeekText(aggregatedPlan.weekNumber);
    ctx.fillText(weekText, classInfoX, weekInfoY);
    // إعادة تعيين اللون
    ctx.fillStyle = textColor;
  }

  /// كتابة معلومات الصف والأسبوع على الموبايل
  static void _writeClassAndWeekInfoMobile(
      Canvas canvas, AggregatedWeeklyPlan aggregatedPlan) {
    final gradeArabic =
        _getGradeArabic(aggregatedPlan.grade, aggregatedPlan.educationLevel);
    final classInfo =
        'الخطة الدراسية صف $gradeArabic / ${aggregatedPlan.section}';

    // كتابة معلومات الصف
    final classPainter = TextPainter(
      text: TextSpan(
        text: classInfo,
        style: const TextStyle(
          fontSize: titleFontSize + 2,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2C3E50),
          fontFamily: fontFamily,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    classPainter.layout(maxWidth: 600);
    classPainter.paint(
      canvas,
      Offset(classInfoX - classPainter.width / 2, classInfoY),
    );

    // كتابة رقم الأسبوع
    final weekText = _getArabicWeekText(aggregatedPlan.weekNumber);
    final weekPainter = TextPainter(
      text: TextSpan(
        text: weekText,
        style: const TextStyle(
          fontSize: weekFontSize + 1,
          fontWeight: FontWeight.bold,
          color: Color(0xFFFF9500), // لون برتقالي
          fontFamily: fontFamily,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    weekPainter.layout(maxWidth: 600);
    weekPainter.paint(
      canvas,
      Offset(classInfoX - weekPainter.width / 2, weekInfoY),
    );
  }

  /// رسم الجدول الأسبوعي الاحترافي مطابق للتصميم في الصورة
  static void _drawProfessionalWeeklyScheduleTable(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    // رسم عناوين الأعمدة أولاً
    _drawTableHeaders(ctx);
    // رسم بيانات الجدول
    _drawTableData(ctx, aggregatedPlan);
    // رسم جميع الخطوط والحدود في النهاية لتظهر فوق كل شيء
    _drawAllTableBorders(ctx, aggregatedPlan);
  }

  /// رسم جميع الخطوط والحدود للجدول (يتم استدعاؤها في النهاية)
  static void _drawAllTableBorders(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    ctx.strokeStyle = borderColor;
    ctx.lineWidth = 2; // خطوط أكثر سماكة للمظهر الاحترافي
    // رسم الحدود الخارجية للجدول
    ctx.strokeRect(tableStartX, tableStartY, tableWidth, tableHeight);
    // خط تحت العناوين مع سماكة محسنة
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(tableStartX, tableStartY + headerRowHeight);
    ctx.lineTo(tableStartX + tableWidth, tableStartY + headerRowHeight);
    ctx.stroke();

    // رسم الخطوط الأفقية بين الحصص
    double currentY = tableStartY + headerRowHeight;

    // رسم الخطوط بين الحصص والخطوط العريضة بين الأيام
    for (int dayIndex = 0; dayIndex < WeekDay.values.length; dayIndex++) {
      const periodsCount = 6; // دائماً 6 حصص لجميع الأيام

      // رسم خط عريض فاصل بين الأيام (ماعدا اليوم الأول)
      if (dayIndex > 0) {
        ctx.lineWidth = 3.0; // خط عريض جداً للفصل بين الأيام
        ctx.beginPath();
        ctx.moveTo(tableStartX, currentY);
        ctx.lineTo(tableStartX + tableWidth, currentY);
        ctx.stroke();
      }

      // رسم الخطوط بين الحصص داخل اليوم الواحد (تتوقف قبل عمود اليوم)
      ctx.lineWidth = 0.8; // خطوط رفيعة بين الحصص
      for (int period = 1; period < periodsCount; period++) {
        currentY += dataRowHeight;
        ctx.beginPath();
        // الخط يبدأ من بداية الجدول ويتوقف قبل عمود اليوم
        ctx.moveTo(tableStartX, currentY);
        ctx.lineTo(
            tableStartX +
                lessonColumnWidth +
                subjectColumnWidth +
                periodColumnWidth,
            currentY);
        ctx.stroke();
      }

      // الانتقال إلى اليوم التالي
      currentY += dataRowHeight;
    }

    // رسم الخطوط العمودية بين الأعمدة بوضوح (من اليمين إلى اليسار)
    // لا نرسم خطوط داخل عمود اليوم لتجنب التداخل مع أسماء الأيام
    ctx.lineWidth = 1.5; // خطوط أوضح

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

  /// رسم عناوين الأعمدة (مطابق للصورة المرجعية)
  static void _drawTableHeaders(html.CanvasRenderingContext2D ctx) {
    // خلفية العناوين بلون أزرق متوسط
    ctx.fillStyle = headerBackgroundColor;
    ctx.fillRect(tableStartX, tableStartY, tableWidth, headerRowHeight);
    // نص العناوين بلون أبيض للتباين
    ctx.fillStyle = '#FFFFFF'; // نص أبيض على خلفية زرقاء
    ctx.font = 'bold ${headerFontSize}px $fontFamily';
    ctx.textAlign = 'center';
    const headerY = tableStartY + headerRowHeight / 2 + 6;
    // عنوان الدرس (العمود الأول من اليمين - الأوسع)
    ctx.fillText('الدرس', tableStartX + lessonColumnWidth / 2, headerY);
    // عنوان المادة (العمود الثاني من اليمين)
    ctx.fillText('المادة',
        tableStartX + lessonColumnWidth + subjectColumnWidth / 2, headerY);
    // عنوان الحصة (العمود الثالث من اليمين)
    ctx.fillText(
        'الحصة',
        tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth / 2,
        headerY);
    // عنوان اليوم (العمود الرابع من اليمين - أقصى اليسار)
    ctx.fillText(
        'اليوم',
        tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth +
            dayColumnWidth / 2,
        headerY);
  }

  /// رسم بيانات الجدول
  static void _drawTableData(
      html.CanvasRenderingContext2D ctx, AggregatedWeeklyPlan aggregatedPlan) {
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${dataFontSize}px $fontFamily';
    // إنشاء قائمة مرتبة من البيانات
    final List<_TableRowData> tableRows = [];
    // ترتيب البيانات حسب الأيام والحصص
    for (int dayIndex = 0; dayIndex < WeekDay.values.length; dayIndex++) {
      final day = WeekDay.values[dayIndex];
      final dayName = _getDayName(day);
      // فرض 6 حصص لجميع الأيام بغض النظر عن البيانات المرسلة
      const periodsCount = 6; // دائماً 6 حصص لجميع الأيام

      for (int period = 1; period <= periodsCount; period++) {
        final entry = aggregatedPlan.getEntry(day, period);

        tableRows.add(_TableRowData(
          day: dayName,
          period: period,
          subject: entry?.subject ?? '', // إذا لم توجد بيانات، ستكون فارغة
          lesson: entry?.lessonTopic ?? '', // إذا لم توجد بيانات، ستكون فارغة
          isFirstPeriodOfDay: period == 1,
        ));
      }
    }
    // رسم البيانات
    for (int i = 0; i < tableRows.length; i++) {
      final row = tableRows[i];
      final rowY = tableStartY + headerRowHeight + (i * dataRowHeight);
      _drawTableRow(ctx, row, rowY, i);
    }
    // رسم أسماء الأيام طولياً بعد رسم جميع الصفوف
    _drawVerticalDayNames(ctx, tableRows);
  }

  /// رسم الجدول الأسبوعي الاحترافي على الموبايل
  static void _drawProfessionalWeeklyScheduleTableMobile(
      Canvas canvas, AggregatedWeeklyPlan aggregatedPlan) {
    // رسم عناوين الأعمدة
    _drawTableHeadersMobile(canvas);
    // رسم بيانات الجدول
    _drawTableDataMobile(canvas, aggregatedPlan);
    // رسم جميع الخطوط والحدود
    _drawAllTableBordersMobile(canvas, aggregatedPlan);
  }

  /// رسم عناوين الأعمدة على الموبايل
  static void _drawTableHeadersMobile(Canvas canvas) {
    // خلفية العناوين
    final headerPaint = Paint()..color = const Color(0xFF5B9BD5);
    canvas.drawRect(
      const Rect.fromLTWH(
          tableStartX, tableStartY, tableWidth, headerRowHeight),
      headerPaint,
    );

    // نص العناوين
    const headerY = tableStartY + headerRowHeight / 2;
    const headerTextStyle = TextStyle(
      fontSize: headerFontSize,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: fontFamily,
      height: 1.2,
    );

    // عنوان الدرس
    final lessonPainter = TextPainter(
      text: TextSpan(text: 'الدرس', style: headerTextStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    lessonPainter.layout();
    lessonPainter.paint(
      canvas,
      Offset(tableStartX + lessonColumnWidth / 2 - lessonPainter.width / 2,
          headerY - lessonPainter.height / 2),
    );

    // عنوان المادة
    final subjectPainter = TextPainter(
      text: TextSpan(text: 'المادة', style: headerTextStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    subjectPainter.layout();
    subjectPainter.paint(
      canvas,
      Offset(
          tableStartX +
              lessonColumnWidth +
              subjectColumnWidth / 2 -
              subjectPainter.width / 2,
          headerY - subjectPainter.height / 2),
    );

    // عنوان الحصة
    final periodPainter = TextPainter(
      text: TextSpan(text: 'الحصة', style: headerTextStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    periodPainter.layout();
    periodPainter.paint(
      canvas,
      Offset(
          tableStartX +
              lessonColumnWidth +
              subjectColumnWidth +
              periodColumnWidth / 2 -
              periodPainter.width / 2,
          headerY - periodPainter.height / 2),
    );

    // عنوان اليوم
    final dayPainter = TextPainter(
      text: TextSpan(text: 'اليوم', style: headerTextStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    dayPainter.layout();
    dayPainter.paint(
      canvas,
      Offset(
          tableStartX +
              lessonColumnWidth +
              subjectColumnWidth +
              periodColumnWidth +
              dayColumnWidth / 2 -
              dayPainter.width / 2,
          headerY - dayPainter.height / 2),
    );
  }

  /// رسم بيانات الجدول على الموبايل
  static void _drawTableDataMobile(
      Canvas canvas, AggregatedWeeklyPlan aggregatedPlan) {
    final List<_TableRowData> tableRows = [];

    for (int dayIndex = 0; dayIndex < WeekDay.values.length; dayIndex++) {
      final day = WeekDay.values[dayIndex];
      final dayName = _getDayName(day);
      const periodsCount = 6;

      for (int period = 1; period <= periodsCount; period++) {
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
      _drawTableRowMobile(canvas, row, rowY, i);
    }

    // رسم أسماء الأيام طولياً
    _drawVerticalDayNamesMobile(canvas, tableRows);
  }

  /// رسم صف واحد على الموبايل
  static void _drawTableRowMobile(
      Canvas canvas, _TableRowData row, double rowY, int rowIndex) {
    final textY = rowY + dataRowHeight / 2;
    const dataTextStyle = TextStyle(
      fontSize: dataFontSize,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF2C3E50),
      fontFamily: fontFamily,
      height: 1.2,
    );

    // رسم الدرس
    if (row.lesson.isNotEmpty) {
      final lessonPainter = TextPainter(
        text: TextSpan(text: row.lesson, style: dataTextStyle),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        maxLines: 2,
      );
      lessonPainter.layout(maxWidth: lessonColumnWidth - 20);
      lessonPainter.paint(
        canvas,
        Offset(tableStartX + lessonColumnWidth - 10,
            textY - lessonPainter.height / 2),
      );
    }

    // رسم المادة
    if (row.subject.isNotEmpty) {
      final subjectPainter = TextPainter(
        text: TextSpan(text: row.subject, style: dataTextStyle),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        maxLines: 1,
      );
      subjectPainter.layout(maxWidth: subjectColumnWidth - 10);
      subjectPainter.paint(
        canvas,
        Offset(
            tableStartX +
                lessonColumnWidth +
                subjectColumnWidth / 2 -
                subjectPainter.width / 2,
            textY - subjectPainter.height / 2),
      );
    }

    // رسم رقم الحصة
    final periodArabic = _getPeriodArabic(row.period);
    final periodPainter = TextPainter(
      text: TextSpan(text: periodArabic, style: dataTextStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    periodPainter.layout();
    periodPainter.paint(
      canvas,
      Offset(
          tableStartX +
              lessonColumnWidth +
              subjectColumnWidth +
              periodColumnWidth / 2 -
              periodPainter.width / 2,
          textY - periodPainter.height / 2),
    );
  }

  /// رسم جميع الحدود على الموبايل
  static void _drawAllTableBordersMobile(
      Canvas canvas, AggregatedWeeklyPlan aggregatedPlan) {
    final borderPaint = Paint()
      ..color = const Color(0xFF5B9BD5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // الحدود الخارجية
    canvas.drawRect(
      Rect.fromLTWH(tableStartX, tableStartY, tableWidth, tableHeight),
      borderPaint,
    );

    // خط تحت العناوين
    canvas.drawLine(
      const Offset(tableStartX, tableStartY + headerRowHeight),
      const Offset(tableStartX + tableWidth, tableStartY + headerRowHeight),
      borderPaint,
    );

    // الخطوط الأفقية
    double currentY = tableStartY + headerRowHeight;
    final thinBorderPaint = Paint()
      ..color = const Color(0xFF5B9BD5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (int dayIndex = 0; dayIndex < WeekDay.values.length; dayIndex++) {
      if (dayIndex > 0) {
        final thickBorderPaint = Paint()
          ..color = const Color(0xFF5B9BD5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0;
        canvas.drawLine(
          Offset(tableStartX, currentY),
          Offset(tableStartX + tableWidth, currentY),
          thickBorderPaint,
        );
      }

      for (int period = 1; period < 6; period++) {
        currentY += dataRowHeight;
        canvas.drawLine(
          Offset(tableStartX, currentY),
          Offset(
              tableStartX +
                  lessonColumnWidth +
                  subjectColumnWidth +
                  periodColumnWidth,
              currentY),
          thinBorderPaint,
        );
      }
      currentY += dataRowHeight;
    }

    // الخطوط العمودية
    final verticalBorderPaint = Paint()
      ..color = const Color(0xFF5B9BD5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    double columnX = tableStartX + lessonColumnWidth;
    canvas.drawLine(
      Offset(columnX, tableStartY),
      Offset(columnX, tableStartY + tableHeight),
      verticalBorderPaint,
    );

    columnX += subjectColumnWidth;
    canvas.drawLine(
      Offset(columnX, tableStartY),
      Offset(columnX, tableStartY + tableHeight),
      verticalBorderPaint,
    );

    columnX += periodColumnWidth;
    canvas.drawLine(
      Offset(columnX, tableStartY),
      Offset(columnX, tableStartY + tableHeight),
      verticalBorderPaint,
    );
  }

  /// رسم أسماء الأيام طولياً على الموبايل
  static void _drawVerticalDayNamesMobile(
      Canvas canvas, List<_TableRowData> tableRows) {
    final Map<String, List<int>> dayRowIndices = {};
    for (int i = 0; i < tableRows.length; i++) {
      final dayName = tableRows[i].day;
      if (!dayRowIndices.containsKey(dayName)) {
        dayRowIndices[dayName] = [];
      }
      dayRowIndices[dayName]!.add(i);
    }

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
        const centerX = tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth +
            dayColumnWidth / 2;

        // خلفية شفافة
        final bgPaint = Paint()..color = Colors.white.withOpacity(0.8);
        const textWidth = 70.0;
        final textHeight = endY - startY;
        canvas.drawRect(
          Rect.fromLTWH(centerX - textWidth / 2, startY, textWidth, textHeight),
          bgPaint,
        );

        // رسم النص عمودياً
        canvas.save();
        canvas.translate(centerX, centerY);
        canvas.rotate(-math.pi / 2);
        final dayPainter = TextPainter(
          text: TextSpan(
            text: dayName,
            style: const TextStyle(
              fontSize: dataFontSize + 4,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: fontFamily,
              height: 1.2,
            ),
          ),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
        );
        dayPainter.layout();
        dayPainter.paint(
            canvas, Offset(-dayPainter.width / 2, -dayPainter.height / 2));
        canvas.restore();
      }
    }
  }

  /// رسم صف واحد من البيانات (محسن مع النص العمودي والحصص بالعربية)
  static void _drawTableRow(html.CanvasRenderingContext2D ctx,
      _TableRowData row, double rowY, int rowIndex) {
    final textY = rowY + dataRowHeight / 2 + 5;
    // خلفية بيضاء فقط (بدون ألوان متناوبة)
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(tableStartX, rowY, tableWidth, dataRowHeight);
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${dataFontSize}px $fontFamily';
    ctx.textAlign = 'center';
    // لا نرسم اسم اليوم هنا - سيتم رسمه في دالة منفصلة

    // رسم الدرس (العمود الأول من اليمين - محاذاة لليمين مع هامش)
    if (row.lesson.isNotEmpty) {
      ctx.fillStyle = textColor;
      ctx.font = 'bold ${dataFontSize}px $fontFamily';
      ctx.textAlign = 'right';
      const lessonX = tableStartX + lessonColumnWidth - 10; // هامش من اليمين
      ctx.fillText(row.lesson, lessonX, textY);
    }

    // رسم المادة (العمود الثاني من اليمين - وسط العمود)
    if (row.subject.isNotEmpty) {
      ctx.fillStyle = textColor;
      ctx.font = 'bold ${dataFontSize}px $fontFamily';
      ctx.textAlign = 'center';
      ctx.fillText(row.subject,
          tableStartX + lessonColumnWidth + subjectColumnWidth / 2, textY);
    }

    // رسم رقم الحصة بالعربية (العمود الثالث من اليمين - وسط العمود)
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${dataFontSize}px $fontFamily';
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

  /// رسم أسماء الأيام طولياً (عمودياً) في وسط كل مجموعة حصص
  static void _drawVerticalDayNames(
      html.CanvasRenderingContext2D ctx, List<_TableRowData> tableRows) {
    ctx.save();
    ctx.fillStyle = textColor;
    ctx.font = 'bold ${dataFontSize + 2}px $fontFamily';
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
        // حساب الموضع الوسطي للنص العمودي (من الحصة الأولى إلى السادسة)
        final firstRowIndex = rowIndices.first;
        final lastRowIndex = rowIndices.last;
        final startY =
            tableStartY + headerRowHeight + (firstRowIndex * dataRowHeight);
        final endY = tableStartY +
            headerRowHeight +
            ((lastRowIndex + 1) * dataRowHeight);
        final centerY = (startY + endY) / 2;
        // عمود اليوم الآن في أقصى اليسار
        const centerX = tableStartX +
            lessonColumnWidth +
            subjectColumnWidth +
            periodColumnWidth +
            dayColumnWidth / 2;

        // رسم خلفية شفافة لاسم اليوم (مدمجة مع الخلفية)
        ctx.fillStyle = 'rgba(255, 255, 255, 0.8)'; // خلفية بيضاء شبه شفافة
        const textWidth = 70; // عرض تقريبي للنص
        final textHeight = endY - startY;
        ctx.fillRect(centerX - textWidth / 2, startY, textWidth, textHeight);

        // رسم النص بدون حدود وبخط أكبر
        ctx.fillStyle = textColor;
        ctx.font = 'bold ${dataFontSize + 4}px $fontFamily'; // خط أكبر وأوضح
        ctx.textAlign = 'center';

        ctx.translate(centerX, centerY);
        ctx.rotate(-math.pi / 2); // تدوير 90 درجة عكس عقارب الساعة
        ctx.fillText(dayName, 0, 0); // رسم النص فقط بدون حدود
        ctx.setTransform(1, 0, 0, 1, 0, 0); // إعادة تعيين التحويل
      }
    }
    ctx.restore();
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
        return '$period'; // في حالة وجود حصص إضافية
    }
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
