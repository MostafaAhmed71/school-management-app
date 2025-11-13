import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/homework_model.dart';
import '../models/user_model.dart';
import 'app_logger.dart';

/// مساعد الإصلاح السريع للمشاكل الشائعة
class QuickFixHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// إصلاح سريع لجميع مشاكل الواجبات
  static Future<void> quickFixAllHomeworkIssues() async {
    AppLogger.debug('🚀 بدء الإصلاح السريع...');

    try {
      // 1. إصلاح حقل النوع المفقود
      await _fixMissingTypeField();

      // 2. فحص وإصلاح تنسيق التواريخ
      await _fixDateFormats();

      // 3. التحقق من صحة البيانات
      await _validateAllHomeworks();

      AppLogger.success('تم الإصلاح السريع بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في الإصلاح السريع: $e');
      rethrow;
    }
  }

  /// إصلاح حقل النوع المفقود
  static Future<void> _fixMissingTypeField() async {
    AppLogger.debug('🔧 إصلاح حقل النوع المفقود...');

    final snapshot = await _firestore.collection('homeworks').get();
    int fixedCount = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();

      if (!data.containsKey('type') ||
          data['type'] == null ||
          data['type'] == '') {
        // تحديد النوع بناءً على المادة أو استخدام قيمة افتراضية
        String type = 'grammar'; // قيمة افتراضية

        final subject = data['subject'] as String?;
        if (subject != null) {
          if (subject.contains('قراءة') || subject.contains('نص')) {
            type = 'reading';
          } else if (subject.contains('محادثة') || subject.contains('تعبير')) {
            type = 'conversation';
          }
        }

        await doc.reference.update({'type': type});
        fixedCount++;
        AppLogger.success('تم إصلاح الواجب ${doc.id} - النوع: $type');
      }
    }

    AppLogger.debug('🎉 تم إصلاح $fixedCount واجب');
  }

  /// فحص وإصلاح تنسيق التواريخ
  static Future<void> _fixDateFormats() async {
    AppLogger.debug('📅 فحص تنسيق التواريخ...');

    final snapshot = await _firestore.collection('homeworks').get();
    int checkedCount = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();

      try {
        // التحقق من أن التاريخ يمكن قراءته
        final date = (data['date'] as Timestamp).toDate();
        final createdAt = (data['createdAt'] as Timestamp).toDate();
        final updatedAt = (data['updatedAt'] as Timestamp).toDate();

        checkedCount++;
        AppLogger.debug('✓ الواجب ${doc.id} - التاريخ: $date');
      } catch (e) {
        AppLogger.error('مشكلة في تاريخ الواجب ${doc.id}: $e');

        // محاولة إصلاح التاريخ
        final now = DateTime.now();
        await doc.reference.update({
          'date': Timestamp.fromDate(now),
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        });

        AppLogger.success('تم إصلاح تاريخ الواجب ${doc.id}');
      }
    }

    AppLogger.debug('📊 تم فحص $checkedCount واجب');
  }

  /// التحقق من صحة جميع الواجبات
  static Future<void> _validateAllHomeworks() async {
    AppLogger.debug('🔍 التحقق من صحة البيانات...');

    final snapshot = await _firestore.collection('homeworks').get();
    int validCount = 0;
    int invalidCount = 0;

    for (final doc in snapshot.docs) {
      try {
        // محاولة تحويل البيانات إلى نموذج
        final homework = HomeworkModel.fromFirestore(doc);
        validCount++;
        AppLogger.debug('✓ الواجب ${homework.id} صحيح');
      } catch (e) {
        invalidCount++;
        AppLogger.error('الواجب ${doc.id} غير صحيح: $e');
        AppLogger.debug('   البيانات: ${doc.data()}');
      }
    }

    AppLogger.debug('📊 النتائج:');
    AppLogger.debug('   صحيح: $validCount');
    AppLogger.debug('   غير صحيح: $invalidCount');
  }

  /// اختبار استعلام التصدير مع تفاصيل
  static Future<void> testExportQueryDetailed({
    EducationLevel? educationLevel,
    DateTime? date,
  }) async {
    AppLogger.debug('🧪 اختبار استعلام التصدير المفصل...');
    AppLogger.debug('   المستوى: $educationLevel');
    AppLogger.debug('   التاريخ: $date');

    try {
      Query query = _firestore.collection('homeworks');

      // إضافة مرشح المستوى
      if (educationLevel != null) {
        final levelString = educationLevel.toString().split('.').last;
        query = query.where('educationLevel', isEqualTo: levelString);
        AppLogger.debug('✓ مرشح المستوى: $levelString');
      }

      // إضافة مرشح التاريخ
      if (date != null) {
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

        AppLogger.debug('📅 نطاق التاريخ:');
        AppLogger.debug('   من: $startOfDay');
        AppLogger.debug('   إلى: $endOfDay');
        AppLogger.debug('   Timestamp من: ${Timestamp.fromDate(startOfDay)}');
        AppLogger.debug('   Timestamp إلى: ${Timestamp.fromDate(endOfDay)}');

        query = query
            .where('date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }

      // تنفيذ الاستعلام
      final snapshot = await query.orderBy('date', descending: false).get();

      AppLogger.debug('📊 النتائج: ${snapshot.docs.length} واجب');

      if (snapshot.docs.isEmpty) {
        AppLogger.error('لم يتم العثور على واجبات');

        // فحص بدون مرشحات للمقارنة
        final allSnapshot = await _firestore.collection('homeworks').get();
        AppLogger.debug(
            '📊 إجمالي الواجبات في قاعدة البيانات: ${allSnapshot.docs.length}');

        // عرض عينة من الواجبات الموجودة
        for (final doc in allSnapshot.docs.take(3)) {
          final data = doc.data();
          final docDate = (data['date'] as Timestamp).toDate();
          AppLogger.debug('📝 عينة - ${doc.id}:');
          AppLogger.debug('   التاريخ: $docDate');
          AppLogger.debug('   المستوى: ${data['educationLevel']}');
          AppLogger.debug('   الصف: ${data['grade']}');
        }
      } else {
        AppLogger.success('تم العثور على واجبات:');
        for (final doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final docDate = (data['date'] as Timestamp).toDate();

          AppLogger.debug('📝 ${doc.id}:');
          AppLogger.debug('   التاريخ: $docDate');
          AppLogger.debug('   المستوى: ${data['educationLevel']}');
          AppLogger.debug('   الصف: ${data['grade']}');
          AppLogger.debug('   الفصول: ${data['sections']}');
          AppLogger.debug('   المادة: ${data['subject']}');
          AppLogger.debug('   النوع: ${data['type']}');
          AppLogger.debug('   ---');
        }
      }
    } catch (e) {
      AppLogger.error('خطأ في الاستعلام: $e');
      AppLogger.debug('   تفاصيل الخطأ: ${e.toString()}');
    }
  }
}
