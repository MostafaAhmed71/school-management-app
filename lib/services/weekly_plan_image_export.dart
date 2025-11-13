import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'dart:typed_data';
import 'dart:io' as io if (dart.library.io) 'dart:io';
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart'
    if (dart.library.io) 'package:share_plus/share_plus.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import '../utils/helpers.dart';
import '../utils/design_system.dart';
import 'web_weekly_plan_export.dart'
    if (dart.library.html) 'web_weekly_plan_export.dart';

class WeeklyPlanImageExport {
  static Future<Uint8List> generateWeeklyPlanImage({
    required List<WeeklyPlanModel> weeklyPlans,
    required String schoolName,
    required String academicYear,
    String? teacherName,
    String? subject,
    int? grade,
    String? section,
    int? week,
  }) async {
    // تجميع البيانات حسب الأسبوع والصف والقسم
    final groupedPlans = _groupWeeklyPlans(weeklyPlans);
    final firstGroup = groupedPlans.values.first;
    final firstPlan = firstGroup.first;

    // إنشاء Widget للخطة الأسبوعية
    final widget = WeeklyPlanWidget(
      plans: firstGroup,
      schoolName: schoolName,
      academicYear: academicYear,
      firstPlan: firstPlan,
    );

    // تحويل Widget إلى صورة
    return await _widgetToImage(widget);
  }

  static Future<Uint8List> _widgetToImage(Widget widget) async {
    final repaintBoundary = RenderRepaintBoundary();
    final renderView = RenderView(
      view: WidgetsBinding.instance.platformDispatcher.views.first,
      child: RenderPositionedBox(
        alignment: Alignment.center,
        child: repaintBoundary,
      ),
      configuration: ViewConfiguration.fromView(
        WidgetsBinding.instance.platformDispatcher.views.first,
      ),
    );

    final pipelineOwner = PipelineOwner();
    final buildOwner = BuildOwner(focusManager: FocusManager());
    pipelineOwner.rootNode = renderView;
    renderView.prepareInitialFrame();

    final rootElement = RenderObjectToWidgetAdapter<RenderBox>(
      container: repaintBoundary,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 1200),
            devicePixelRatio: 2.0,
          ),
          child: Material(
            child: widget,
          ),
        ),
      ),
    ).attachToRenderTree(buildOwner);

    buildOwner.buildScope(rootElement);
    buildOwner.finalizeTree();
    pipelineOwner.flushLayout();
    pipelineOwner.flushCompositingBits();
    pipelineOwner.flushPaint();

    final image = await repaintBoundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static Map<String, List<WeeklyPlanModel>> _groupWeeklyPlans(
      List<WeeklyPlanModel> plans) {
    final grouped = <String, List<WeeklyPlanModel>>{};
    for (final plan in plans) {
      final key = '${plan.grade}-${plan.section}-${plan.weekNumber}';
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(plan);
    }
    return grouped;
  }

  // دالة لحفظ ومشاركة الصورة
  static Future<void> saveAndShareWeeklyPlan({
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
      if (kIsWeb) {
        // استخدام خدمة التصدير للويب
        await WebWeeklyPlanExport.exportAsImage(
          weeklyPlans: weeklyPlans,
          schoolName: schoolName,
          academicYear: academicYear,
          teacherName: teacherName,
          subject: subject,
          grade: grade,
          section: section,
          week: week,
        );
      } else {
        // تصدير للـ Android/iOS باستخدام Canvas مباشرة
        final imageBytes = await _generateWeeklyPlanImageMobile(
          weeklyPlans: weeklyPlans,
          schoolName: schoolName,
          academicYear: academicYear,
          teacherName: teacherName,
          subject: subject,
          grade: grade,
          section: section,
          week: week,
        );

        // حفظ ومشاركة الملف
        final filename = _generateFileName(grade, section, week);
        await _saveAndShareMobile(imageBytes, filename);
      }
    } catch (e) {
      debugPrint('❌ خطأ في تصدير الخطة الأسبوعية: $e');
      rethrow;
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
      await Share.shareXFiles([XFile(file.path)], text: 'الخطة الأسبوعية');
    } catch (e) {
      throw Exception('فشل في حفظ ومشاركة الملف: $e');
    }
  }

  /// إنشاء اسم الملف
  static String _generateFileName(int? grade, String? section, int? week) {
    final parts = <String>['خطة_أسبوعية'];

    if (grade != null) {
      parts.add('صف_$grade');
    }

    if (section != null) {
      parts.add('قسم_$section');
    }

    if (week != null) {
      parts.add('أسبوع_$week');
    }

    parts.add(DateTime.now().millisecondsSinceEpoch.toString());

    return '${parts.join('_')}.png';
  }

  /// إنشاء صورة الخطة الأسبوعية على الموبايل باستخدام Canvas
  static Future<Uint8List> _generateWeeklyPlanImageMobile({
    required List<WeeklyPlanModel> weeklyPlans,
    required String schoolName,
    required String academicYear,
    String? teacherName,
    String? subject,
    int? grade,
    String? section,
    int? week,
  }) async {
    const int width = 800;
    const int height = 1200;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // خلفية بيضاء
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), bgPaint);

    // رسم الهيدر
    _drawHeaderMobile(
        canvas, schoolName, academicYear, teacherName, grade, section, week);

    // رسم الجدول
    _drawWeeklyPlanTableMobile(canvas, weeklyPlans);

    // تحويل إلى صورة
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// رسم الهيدر على الموبايل
  static void _drawHeaderMobile(
    Canvas canvas,
    String schoolName,
    String academicYear,
    String? teacherName,
    int? grade,
    String? section,
    int? week,
  ) {
    double y = 40;

    // عنوان المدرسة
    final schoolPainter = TextPainter(
      text: TextSpan(
        text: schoolName,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1976D2),
          fontFamily: 'Cairo',
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    schoolPainter.layout(maxWidth: 760);
    schoolPainter.paint(canvas, Offset((800 - schoolPainter.width) / 2, y));
    y += 40;

    // العام الدراسي
    final yearPainter = TextPainter(
      text: TextSpan(
        text: 'العام الدراسي: $academicYear',
        style: const TextStyle(
          fontSize: 18,
          color: Color(0xFF424242),
          fontFamily: 'Cairo',
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    yearPainter.layout(maxWidth: 760);
    yearPainter.paint(canvas, Offset((800 - yearPainter.width) / 2, y));
    y += 30;

    // معلومات الصف والقسم
    if (grade != null && section != null) {
      final gradeText = 'الخطة الدراسية صف $grade - القسم: $section';
      final gradePainter = TextPainter(
        text: TextSpan(
          text: gradeText,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF424242),
            fontFamily: 'Cairo',
            height: 1.2,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      gradePainter.layout(maxWidth: 760);
      gradePainter.paint(canvas, Offset((800 - gradePainter.width) / 2, y));
      y += 30;
    }

    // رقم الأسبوع
    if (week != null) {
      final weekText = 'الأسبوع $week';
      final weekPainter = TextPainter(
        text: TextSpan(
          text: weekText,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF424242),
            fontFamily: 'Cairo',
            height: 1.2,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      weekPainter.layout(maxWidth: 760);
      weekPainter.paint(canvas, Offset((800 - weekPainter.width) / 2, y));
      y += 30;
    }

    // اسم المعلم
    if (teacherName != null) {
      final teacherPainter = TextPainter(
        text: TextSpan(
          text: 'المعلم: $teacherName',
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF424242),
            fontFamily: 'Cairo',
            height: 1.2,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      teacherPainter.layout(maxWidth: 760);
      teacherPainter.paint(canvas, Offset((800 - teacherPainter.width) / 2, y));
    }
  }

  /// رسم جدول الخطة الأسبوعية على الموبايل
  static void _drawWeeklyPlanTableMobile(
    Canvas canvas,
    List<WeeklyPlanModel> weeklyPlans,
  ) {
    const double startY = 200;
    const double cellWidth = 120.0;
    const double cellHeight = 40.0;
    const int periodsCount = 6;

    final days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'];

    // رسم رؤوس الأعمدة
    final headerBgPaint = Paint()..color = const Color(0xFF1976D2);
    final headerBorderPaint = Paint()
      ..color = const Color(0xFF1976D2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    const headerTextStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: 'Cairo',
      height: 1.2,
    );

    // رسم خلية "الحصة"
    canvas.drawRect(
        const Rect.fromLTWH(20, startY, cellWidth, cellHeight), headerBgPaint);
    canvas.drawRect(const Rect.fromLTWH(20, startY, cellWidth, cellHeight),
        headerBorderPaint);
    final periodHeaderPainter = TextPainter(
      text: TextSpan(text: 'الحصة', style: headerTextStyle),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    periodHeaderPainter.layout();
    periodHeaderPainter.paint(
      canvas,
      Offset(20 + (cellWidth - periodHeaderPainter.width) / 2,
          startY + (cellHeight - periodHeaderPainter.height) / 2),
    );

    // رسم أسماء الأيام
    for (int i = 0; i < days.length; i++) {
      final x = 20 + (i + 1) * cellWidth;
      canvas.drawRect(
          Rect.fromLTWH(x, startY, cellWidth, cellHeight), headerBgPaint);
      canvas.drawRect(
          Rect.fromLTWH(x, startY, cellWidth, cellHeight), headerBorderPaint);
      final dayPainter = TextPainter(
        text: TextSpan(text: days[i], style: headerTextStyle),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      dayPainter.layout();
      dayPainter.paint(
        canvas,
        Offset(x + (cellWidth - dayPainter.width) / 2,
            startY + (cellHeight - dayPainter.height) / 2),
      );
    }

    // رسم الحصص
    final cellBgPaint = Paint()..color = Colors.white;
    final cellBorderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const cellTextStyle = TextStyle(
      fontSize: 12,
      color: Colors.black,
      fontFamily: 'Cairo',
      height: 1.2,
    );

    for (int period = 1; period <= periodsCount; period++) {
      final y = startY + period * cellHeight;

      // رسم رقم الحصة
      canvas.drawRect(Rect.fromLTWH(20, y, cellWidth, cellHeight), cellBgPaint);
      canvas.drawRect(
          Rect.fromLTWH(20, y, cellWidth, cellHeight), cellBorderPaint);
      final periodPainter = TextPainter(
        text: TextSpan(text: 'الحصة $period', style: cellTextStyle),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      periodPainter.layout();
      periodPainter.paint(
        canvas,
        Offset(20 + (cellWidth - periodPainter.width) / 2,
            y + (cellHeight - periodPainter.height) / 2),
      );

      // رسم محتوى كل يوم
      for (int dayIndex = 0; dayIndex < days.length; dayIndex++) {
        final x = 20 + (dayIndex + 1) * cellWidth;
        canvas.drawRect(
            Rect.fromLTWH(x, y, cellWidth, cellHeight), cellBgPaint);
        canvas.drawRect(
            Rect.fromLTWH(x, y, cellWidth, cellHeight), cellBorderPaint);

        // البحث عن المحتوى المناسب
        final content = _findContentForCell(weeklyPlans, dayIndex, period);
        if (content.isNotEmpty) {
          final contentPainter = TextPainter(
            text: TextSpan(text: content, style: cellTextStyle),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            maxLines: 2,
          );
          contentPainter.layout(maxWidth: cellWidth - 10);
          contentPainter.paint(
            canvas,
            Offset(x + (cellWidth - contentPainter.width) / 2,
                y + (cellHeight - contentPainter.height) / 2),
          );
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
}

/// Widget لعرض الخطة الأسبوعية
class WeeklyPlanWidget extends StatelessWidget {
  final List<WeeklyPlanModel> plans;
  final String schoolName;
  final String academicYear;
  final WeeklyPlanModel firstPlan;

  const WeeklyPlanWidget({
    super.key,
    required this.plans,
    required this.schoolName,
    required this.academicYear,
    required this.firstPlan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 800,
      height: 1200,
      color: Colors.white,
      child: Stack(
        children: [
          // الخلفية (القالب)
          _buildBackground(),
          // المحتوى الرئيسي
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // الرأس
                _buildHeader(),
                const SizedBox(height: 30),
                // معلومات الخطة
                _buildPlanInfo(),
                const SizedBox(height: 30),
                // بطاقات الخطة الأسبوعية
                Expanded(
                  child: _buildWeeklyPlanCards(),
                ),
                const SizedBox(height: 30),
                // التوقيعات
                _buildSignatures(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return FutureBuilder<ui.Image?>(
      future: _loadTemplateImage(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          return Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: RawImage(
                image: snapshot.data,
                fit: BoxFit.cover,
              ),
            ),
          );
        }
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                DesignSystem.primary.withValues(alpha: 0.05),
                DesignSystem.secondary.withValues(alpha: 0.05),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<ui.Image?> _loadTemplateImage() async {
    try {
      final ByteData data =
          await rootBundle.load('assets/templates/plane temp.jpeg');
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      return frameInfo.image;
    } catch (e) {
      return null;
    }
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignSystem.primary.withValues(alpha: 0.1),
        border: Border.all(color: DesignSystem.primary, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            schoolName,
            style: DesignSystem.headlineLarge.copyWith(
              color: DesignSystem.primary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'الخطة الأسبوعية',
            style: DesignSystem.titleLarge.copyWith(
              color: DesignSystem.primary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'العام الدراسي: $academicYear',
            style: DesignSystem.bodyLarge.copyWith(
              color: DesignSystem.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlanInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignSystem.primaryContainer.withValues(alpha: 0.3),
        border: Border.all(color: DesignSystem.primary, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildInfoCard(
              'الصف',
              Helpers.getGradeArabic(
                  firstPlan.grade, firstPlan.educationLevel)),
          _buildInfoCard('القسم', firstPlan.section),
          _buildInfoCard('رقم الأسبوع', '${firstPlan.weekNumber}'),
          _buildInfoCard('المعلم', firstPlan.teacherName),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DesignSystem.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: DesignSystem.labelMedium.copyWith(
              color: DesignSystem.primary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: DesignSystem.bodyMedium.copyWith(
              color: DesignSystem.onSurface,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyPlanCards() {
    // تجميع جميع الإدخالات من جميع الخطط
    final allEntries = <WeeklyPlanEntry>[];
    for (final plan in plans) {
      allEntries.addAll(plan.entries);
    }

    // ترتيب الإدخالات حسب اليوم والحصة
    allEntries.sort((a, b) {
      final dayComparison = a.day.index.compareTo(b.day.index);
      if (dayComparison != 0) return dayComparison;
      return a.period.compareTo(b.period);
    });

    // ألوان البطاقات
    final cardColors = [
      Colors.red.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.cyan.shade400,
      Colors.brown.shade400,
    ];

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.8,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: allEntries.length > 6 ? 6 : allEntries.length,
      itemBuilder: (context, index) {
        final entry = allEntries[index];
        final color = cardColors[index % cardColors.length];

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // الشريط العلوي الملون
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
              ),

              // محتوى البطاقة
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // الصف العلوي يحتوي على الرقم والمادة
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // رقم البطاقة في دائرة
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),

                          // اسم المادة
                          Expanded(
                            child: Text(
                              entry.subject,
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // اسم المعلم
                      Text(
                        firstPlan.teacherName,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 8),

                      // اليوم والحصة
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'الحصة: ${entry.period}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              entry.dayArabic,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // موضوع الدرس
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: color.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'موضوع الدرس:',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.lessonTopic,
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.right,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSignatures() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: _buildSignatureBox('توقيع المعلم')),
        const SizedBox(width: 8),
        Expanded(child: _buildSignatureBox('توقيع المشرف التربوي')),
        const SizedBox(width: 8),
        Expanded(child: _buildSignatureBox('توقيع مدير المدرسة')),
      ],
    );
  }

  Widget _buildSignatureBox(String title) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        border: Border.all(color: DesignSystem.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: DesignSystem.surfaceVariant.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(7),
                bottomRight: Radius.circular(7),
              ),
            ),
            child: Text(
              title,
              style: DesignSystem.bodySmall.copyWith(
                color: DesignSystem.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
