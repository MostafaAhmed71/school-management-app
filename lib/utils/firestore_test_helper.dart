import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import 'app_logger.dart';

class FirestoreTestHelper {
  static final FirebaseService _firebase = FirebaseService.instance;

  /// اختبار الاتصال بـ Firestore
  static Future<Map<String, dynamic>> testFirestoreConnection() async {
    final results = <String, dynamic>{};

    try {
      // 1. فحص حالة المصادقة
      final user = _firebase.auth.currentUser;
      results['authentication'] = {
        'isAuthenticated': user != null,
        'userId': user?.uid,
        'email': user?.email,
      };

      if (user == null) {
        results['error'] = 'المستخدم غير مصادق';
        return results;
      }

      // 2. اختبار قراءة الفصول
      try {
        final sectionsSnapshot =
            await _firebase.firestore.collection('sections').limit(5).get();

        results['sections'] = {
          'success': true,
          'count': sectionsSnapshot.docs.length,
          'data': sectionsSnapshot.docs
              .map((doc) => {
                    'id': doc.id,
                    'data': doc.data(),
                  })
              .toList(),
        };
      } catch (e) {
        results['sections'] = {
          'success': false,
          'error': e.toString(),
        };
      }

      // 3. اختبار قراءة المواد
      try {
        final subjectsSnapshot =
            await _firebase.firestore.collection('subjects').limit(5).get();

        results['subjects'] = {
          'success': true,
          'count': subjectsSnapshot.docs.length,
          'data': subjectsSnapshot.docs
              .map((doc) => {
                    'id': doc.id,
                    'data': doc.data(),
                  })
              .toList(),
        };
      } catch (e) {
        results['subjects'] = {
          'success': false,
          'error': e.toString(),
        };
      }

      // 4. اختبار قراءة المستخدمين
      try {
        final usersSnapshot = await _firebase.firestore
            .collection('users')
            .where('email', isEqualTo: user.email)
            .limit(1)
            .get();

        results['users'] = {
          'success': true,
          'count': usersSnapshot.docs.length,
          'currentUserExists': usersSnapshot.docs.isNotEmpty,
        };
      } catch (e) {
        results['users'] = {
          'success': false,
          'error': e.toString(),
        };
      }

      // 5. اختبار كتابة بسيط (إنشاء مستند اختبار)
      try {
        final testDoc =
            _firebase.firestore.collection('test').doc('connection_test');
        await testDoc.set({
          'timestamp': FieldValue.serverTimestamp(),
          'userId': user.uid,
          'test': true,
        });

        // حذف المستند فوراً
        await testDoc.delete();

        results['write_test'] = {
          'success': true,
          'message': 'تم الكتابة والحذف بنجاح',
        };
      } catch (e) {
        results['write_test'] = {
          'success': false,
          'error': e.toString(),
        };
      }
    } catch (e) {
      results['general_error'] = e.toString();
    }

    return results;
  }

  /// طباعة نتائج الاختبار بشكل منسق
  static void printTestResults(Map<String, dynamic> results) {
    AppLogger.debug('\n🔍 === نتائج اختبار Firestore ===');

    // حالة المصادقة
    final auth = results['authentication'];
    if (auth != null) {
      AppLogger.debug('🔐 المصادقة:');
      AppLogger.debug('   - مصادق: ${auth['isAuthenticated']}');
      if (auth['isAuthenticated']) {
        AppLogger.debug('   - معرف المستخدم: ${auth['userId']}');
        AppLogger.debug('   - البريد الإلكتروني: ${auth['email']}');
      }
    }

    // الفصول
    final sections = results['sections'];
    if (sections != null) {
      AppLogger.debug('📚 الفصول:');
      if (sections['success']) {
        AppLogger.debug('   ✅ نجح - عدد الفصول: ${sections['count']}');
        if (sections['count'] > 0) {
          AppLogger.debug(
              '   - أسماء الفصول: ${sections['data'].map((s) => s['data']['name']).join(', ')}');
        }
      } else {
        AppLogger.debug('   ❌ فشل - ${sections['error']}');
      }
    }

    // المواد
    final subjects = results['subjects'];
    if (subjects != null) {
      AppLogger.debug('📖 المواد:');
      if (subjects['success']) {
        AppLogger.debug('   ✅ نجح - عدد المواد: ${subjects['count']}');
      } else {
        AppLogger.debug('   ❌ فشل - ${subjects['error']}');
      }
    }

    // المستخدمين
    final users = results['users'];
    if (users != null) {
      AppLogger.debug('👤 المستخدمين:');
      if (users['success']) {
        AppLogger.debug(
            '   ✅ نجح - المستخدم الحالي موجود: ${users['currentUserExists']}');
      } else {
        AppLogger.debug('   ❌ فشل - ${users['error']}');
      }
    }

    // اختبار الكتابة
    final writeTest = results['write_test'];
    if (writeTest != null) {
      AppLogger.debug('✏️ اختبار الكتابة:');
      if (writeTest['success']) {
        AppLogger.debug('   ✅ نجح - ${writeTest['message']}');
      } else {
        AppLogger.debug('   ❌ فشل - ${writeTest['error']}');
      }
    }

    AppLogger.debug('=== انتهاء الاختبار ===\n');
  }

  /// تشغيل اختبار شامل وطباعة النتائج
  static Future<void> runFullTest() async {
    AppLogger.debug('🚀 بدء اختبار Firestore...');
    final results = await testFirestoreConnection();
    printTestResults(results);
  }
}
