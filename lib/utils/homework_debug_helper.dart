import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/homework_model.dart';
import '../models/user_model.dart';
import 'app_logger.dart';

/// مساعد تشخيص مشاكل الواجبات
class HomeworkDebugHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// فحص شامل للواجبات في قاعدة البيانات
  static Future<void> diagnoseHomeworkIssues() async {
    try {
      AppLogger.debug('🔍 بدء تشخيص مشاكل الواجبات...');
      
      // 1. فحص جميع الواجبات
      await _checkAllHomeworks();
      
      // 2. فحص الواجبات لتاريخ محدد
      await _checkHomeworksForSpecificDate(DateTime(2025, 9, 3));
      
      // 3. اختبار استعلام التصدير
      await _testExportQuery();
      
      AppLogger.success('انتهى التشخيص');
      
    } catch (e) {
      AppLogger.error('خطأ في التشخيص: $e');
    }
  }

  /// فحص جميع الواجبات في قاعدة البيانات
  static Future<void> _checkAllHomeworks() async {
    AppLogger.debug('\n📊 فحص جميع الواجبات...');
    
    final snapshot = await _firestore.collection('homeworks').get();
    AppLogger.debug('إجمالي الواجبات: ${snapshot.docs.length}');
    
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final date = (data['date'] as Timestamp).toDate();
      
      AppLogger.debug('📝 واجب ${doc.id}:');
      AppLogger.debug('   التاريخ: $date');
      AppLogger.debug('   المستوى: ${data['educationLevel']}');
      AppLogger.debug('   الصف: ${data['grade']}');
      AppLogger.debug('   الفصول: ${data['sections']}');
      AppLogger.debug('   المادة: ${data['subject']}');
      AppLogger.debug('   النوع: ${data['type'] ?? '❌ مفقود'}');
      AppLogger.debug('   المعلم: ${data['teacherName']}');
      AppLogger.debug('   النص: ${data['homeworkText']}');
      AppLogger.debug('   ---');
    }
  }

  /// فحص الواجبات لتاريخ محدد
  static Future<void> _checkHomeworksForSpecificDate(DateTime targetDate) async {
    AppLogger.debug('\n📅 فحص الواجبات لتاريخ ${targetDate.day}/${targetDate.month}/${targetDate.year}...');
    
    final startOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final endOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day, 23, 59, 59);
    
    AppLogger.debug('نطاق البحث:');
    AppLogger.debug('   من: $startOfDay');
    AppLogger.debug('   إلى: $endOfDay');
    
    // استعلام مع تصفية التاريخ
    final snapshot = await _firestore
        .collection('homeworks')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .get();
    
    AppLogger.debug('النتائج: ${snapshot.docs.length} واجب');
    
    if (snapshot.docs.isEmpty) {
      AppLogger.error('لم يتم العثور على واجبات لهذا التاريخ');
      
      // فحص الواجبات القريبة من هذا التاريخ
      await _checkNearbyDates(targetDate);
    } else {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final date = (data['date'] as Timestamp).toDate();
        
        AppLogger.success('واجب موجود:');
        AppLogger.debug('   ID: ${doc.id}');
        AppLogger.debug('   التاريخ الدقيق: $date');
        AppLogger.debug('   المستوى: ${data['educationLevel']}');
        AppLogger.debug('   الصف: ${data['grade']}');
      }
    }
  }

  /// فحص التواريخ القريبة
  static Future<void> _checkNearbyDates(DateTime targetDate) async {
    AppLogger.debug('\n🔍 فحص التواريخ القريبة...');
    
    for (int i = -3; i <= 3; i++) {
      if (i == 0) continue; // تخطي التاريخ المستهدف
      
      final checkDate = targetDate.add(Duration(days: i));
      final startOfDay = DateTime(checkDate.year, checkDate.month, checkDate.day);
      final endOfDay = DateTime(checkDate.year, checkDate.month, checkDate.day, 23, 59, 59);
      
      final snapshot = await _firestore
          .collection('homeworks')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        AppLogger.debug('📅 ${checkDate.day}/${checkDate.month}/${checkDate.year}: ${snapshot.docs.length} واجب');
      }
    }
  }

  /// اختبار استعلام التصدير
  static Future<void> _testExportQuery() async {
    AppLogger.debug('\n🧪 اختبار استعلام التصدير...');
    
    // اختبار 1: بدون مرشحات
    await _runExportQuery(null, null, 'بدون مرشحات');
    
    // اختبار 2: مستوى متوسط فقط
    await _runExportQuery(EducationLevel.middle, null, 'مستوى متوسط فقط');
    
    // اختبار 3: تاريخ 3 سبتمبر فقط
    await _runExportQuery(null, DateTime(2025, 9, 3), 'تاريخ 3 سبتمبر فقط');
    
    // اختبار 4: مستوى متوسط + تاريخ 3 سبتمبر
    await _runExportQuery(EducationLevel.middle, DateTime(2025, 9, 3), 'مستوى متوسط + تاريخ 3 سبتمبر');
  }

  /// تشغيل استعلام التصدير
  static Future<void> _runExportQuery(
    EducationLevel? educationLevel,
    DateTime? date,
    String testName,
  ) async {
    AppLogger.debug('\n🔬 اختبار: $testName');
    
    try {
      Query query = _firestore.collection('homeworks');
      
      if (educationLevel != null) {
        final levelString = educationLevel.toString().split('.').last;
        query = query.where('educationLevel', isEqualTo: levelString);
        AppLogger.debug('   مرشح المستوى: $levelString');
      }
      
      if (date != null) {
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
        
        query = query
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
        
        AppLogger.debug('   مرشح التاريخ: $startOfDay إلى $endOfDay');
      }
      
      final snapshot = await query.orderBy('date', descending: false).get();
      
      AppLogger.debug('   النتيجة: ${snapshot.docs.length} واجب');
      
      if (snapshot.docs.isNotEmpty) {
        AppLogger.debug('   ✅ تم العثور على واجبات');
        for (final doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final docDate = (data['date'] as Timestamp).toDate();
          AppLogger.debug('     - ${doc.id}: ${data['educationLevel']}, $docDate');
        }
      } else {
        AppLogger.debug('   ❌ لم يتم العثور على واجبات');
      }
      
    } catch (e) {
      AppLogger.debug('   ❌ خطأ في الاستعلام: $e');
    }
  }

  /// إصلاح الواجبات المفقودة حقل النوع
  static Future<void> fixMissingTypeField() async {
    AppLogger.debug('\n🔧 إصلاح الواجبات المفقودة حقل النوع...');
    
    final snapshot = await _firestore.collection('homeworks').get();
    int fixedCount = 0;
    
    for (final doc in snapshot.docs) {
      final data = doc.data();
      
      if (!data.containsKey('type') || data['type'] == null) {
        await doc.reference.update({'type': 'grammar'});
        fixedCount++;
        AppLogger.success('تم إصلاح الواجب ${doc.id}');
      }
    }
    
    AppLogger.debug('🎉 تم إصلاح $fixedCount واجب');
  }

  /// اختبار تحويل النموذج من Firestore
  static Future<void> testModelConversion() async {
    AppLogger.debug('\n🧪 اختبار تحويل النموذج...');
    
    final snapshot = await _firestore.collection('homeworks').limit(1).get();
    
    if (snapshot.docs.isNotEmpty) {
      final doc = snapshot.docs.first;
      
      try {
        final homework = HomeworkModel.fromFirestore(doc);
        AppLogger.success('تم تحويل النموذج بنجاح');
        AppLogger.debug('   ID: ${homework.id}');
        AppLogger.debug('   المستوى: ${homework.educationLevel}');
        AppLogger.debug('   النوع: ${homework.type}');
        AppLogger.debug('   التاريخ: ${homework.date}');
      } catch (e) {
        AppLogger.error('خطأ في تحويل النموذج: $e');
        AppLogger.debug('   بيانات المستند: ${doc.data()}');
      }
    } else {
      AppLogger.error('لا توجد واجبات للاختبار');
    }
  }
}
