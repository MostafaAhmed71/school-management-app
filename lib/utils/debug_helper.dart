import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import 'app_logger.dart';

/// مساعد للتشخيص وفحص البيانات في قاعدة البيانات
class DebugHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// فحص جميع الواجبات في قاعدة البيانات
  static Future<void> checkAllHomeworks() async {
    try {
      AppLogger.debug('=== فحص جميع الواجبات ===');

      final snapshot = await _firestore.collection('homeworks').get();
      AppLogger.debug('عدد الواجبات الإجمالي: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        AppLogger.warning('لا توجد واجبات في قاعدة البيانات');
        return;
      }

      for (int i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        try {
          final homework = HomeworkModel.fromFirestore(doc);
          AppLogger.debug('واجب ${i + 1}:');
          AppLogger.debug('  - ID: ${homework.id}');
          AppLogger.debug('  - المادة: ${homework.subject}');
          AppLogger.debug('  - المرحلة: ${homework.educationLevel}');
          AppLogger.debug('  - الصف: ${homework.grade}');
          AppLogger.debug('  - الشعب: ${homework.sections}');
          AppLogger.debug('  - التاريخ: ${homework.date}');
          AppLogger.debug('  - المعلم: ${homework.teacherName}');
          AppLogger.debug('  - موضوع الدرس: ${homework.lessonTopic}');
          AppLogger.debug('  ---');
        } catch (e) {
          AppLogger.debug('خطأ في تحليل الواجب ${doc.id}: $e');
        }
      }
    } catch (e) {
      AppLogger.debug('خطأ في فحص الواجبات: $e');
    }
  }

  /// فحص جميع الخطط الأسبوعية في قاعدة البيانات
  static Future<void> checkAllWeeklyPlans() async {
    try {
      AppLogger.debug('=== فحص جميع الخطط الأسبوعية ===');

      final snapshot = await _firestore.collection('weekly_plans').get();
      AppLogger.debug('عدد الخطط الأسبوعية الإجمالي: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        AppLogger.warning('لا توجد خطط أسبوعية في قاعدة البيانات');
        return;
      }

      for (int i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        try {
          final plan = WeeklyPlanModel.fromFirestore(doc);
          AppLogger.debug('خطة ${i + 1}:');
          AppLogger.debug('  - ID: ${plan.id}');
          AppLogger.debug('  - المرحلة: ${plan.educationLevel}');
          AppLogger.debug('  - الصف: ${plan.grade}');
          AppLogger.debug('  - الشعبة: ${plan.section}');
          AppLogger.debug('  - رقم الأسبوع: ${plan.weekNumber}');
          AppLogger.debug('  - المعلم: ${plan.teacherName}');
          AppLogger.debug('  - عدد الحصص: ${plan.entries.length}');
          AppLogger.debug('  - الحصص:');
          for (final entry in plan.entries) {
            AppLogger.debug(
                '    * ${_getDayName(entry.day)} - الحصة ${entry.period}: ${entry.subject} - ${entry.lessonTopic}');
          }
          AppLogger.debug('  ---');
        } catch (e) {
          AppLogger.debug('خطأ في تحليل الخطة ${doc.id}: $e');
        }
      }
    } catch (e) {
      AppLogger.debug('خطأ في فحص الخطط الأسبوعية: $e');
    }
  }

  /// فحص جميع المستخدمين في قاعدة البيانات
  static Future<void> checkAllUsers() async {
    try {
      AppLogger.debug('=== فحص جميع المستخدمين ===');

      final snapshot = await _firestore.collection('users').get();
      AppLogger.debug('عدد المستخدمين الإجمالي: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        AppLogger.warning('لا توجد مستخدمين في قاعدة البيانات');
        return;
      }

      for (int i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        try {
          final user = UserModel.fromFirestore(doc);
          AppLogger.debug('مستخدم ${i + 1}:');
          AppLogger.debug('  - ID: ${user.id}');
          AppLogger.debug('  - الاسم: ${user.name}');
          AppLogger.debug('  - البريد الإلكتروني: ${user.email}');
          AppLogger.debug('  - الدور: ${user.role}');
          AppLogger.debug('  - المرحلة: ${user.educationLevel ?? 'غير محدد'}');
          AppLogger.debug('  - المواد: ${user.subjects}');
          AppLogger.debug('  - نشط: ${user.isActive}');
          AppLogger.debug('  ---');
        } catch (e) {
          AppLogger.debug('خطأ في تحليل المستخدم ${doc.id}: $e');
        }
      }
    } catch (e) {
      AppLogger.debug('خطأ في فحص المستخدمين: $e');
    }
  }

  /// فحص الواجبات لتاريخ محدد
  static Future<void> checkHomeworksForDate(DateTime date) async {
    try {
      AppLogger.debug(
          '=== فحص الواجبات لتاريخ ${date.day}/${date.month}/${date.year} ===');

      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await _firestore.collection('homeworks').get();
      final allHomeworks =
          snapshot.docs.map((doc) => HomeworkModel.fromFirestore(doc)).toList();

      final homeworksForDate = allHomeworks.where((homework) {
        return homework.date
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            homework.date.isBefore(endOfDay);
      }).toList();

      AppLogger.debug('عدد الواجبات للتاريخ المحدد: ${homeworksForDate.length}');

      if (homeworksForDate.isEmpty) {
        AppLogger.warning('لا توجد واجبات للتاريخ المحدد');
        AppLogger.debug('الواجبات المتاحة:');
        for (final homework in allHomeworks) {
          AppLogger.debug(
              '  - ${homework.subject}: ${homework.date.day}/${homework.date.month}/${homework.date.year}');
        }
      } else {
        for (final homework in homeworksForDate) {
          AppLogger.debug(
              '  - ${homework.subject} (${homework.educationLevel} - ${homework.grade}/${homework.sections.join(',')})');
        }
      }
    } catch (e) {
      AppLogger.debug('خطأ في فحص الواجبات للتاريخ: $e');
    }
  }

  /// فحص الخطط الأسبوعية لأسبوع محدد
  static Future<void> checkWeeklyPlansForWeek(int weekNumber) async {
    try {
      AppLogger.debug('=== فحص الخطط الأسبوعية للأسبوع $weekNumber ===');

      final snapshot = await _firestore
          .collection('weekly_plans')
          .where('weekNumber', isEqualTo: weekNumber)
          .get();

      AppLogger.debug('عدد الخطط للأسبوع المحدد: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        AppLogger.warning('لا توجد خطط للأسبوع المحدد');

        // فحص جميع الأسابيع المتاحة
        final allSnapshot = await _firestore.collection('weekly_plans').get();
        final allPlans = allSnapshot.docs
            .map((doc) => WeeklyPlanModel.fromFirestore(doc))
            .toList();
        final availableWeeks =
            allPlans.map((plan) => plan.weekNumber).toSet().toList()..sort();

        AppLogger.debug('الأسابيع المتاحة: $availableWeeks');
      } else {
        for (final doc in snapshot.docs) {
          final plan = WeeklyPlanModel.fromFirestore(doc);
          AppLogger.debug(
              '  - ${plan.educationLevel} - ${plan.grade}/${plan.section} (${plan.entries.length} حصص)');
        }
      }
    } catch (e) {
      AppLogger.debug('خطأ في فحص الخطط الأسبوعية: $e');
    }
  }

  /// فحص شامل للبيانات
  static Future<void> fullDatabaseCheck() async {
    AppLogger.debug('🔍 بدء الفحص الشامل لقاعدة البيانات...');
    AppLogger.debug('');

    await checkAllUsers();
    AppLogger.debug('');

    await checkAllHomeworks();
    AppLogger.debug('');

    await checkAllWeeklyPlans();
    AppLogger.debug('');

    // فحص التاريخ الحالي (الواجبات اليومية)
    await checkHomeworksForDate(DateTime.now());
    AppLogger.debug('');

    // فحص الأسبوع الحالي
    await checkWeeklyPlansForWeek(1);
    AppLogger.debug('');

    AppLogger.success('انتهى الفحص الشامل');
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
}
