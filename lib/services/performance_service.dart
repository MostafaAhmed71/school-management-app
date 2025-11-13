import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subject_model.dart';
import '../models/lesson_topics_model.dart';
import '../models/teacher_setup_model.dart';
import '../services/firebase_service.dart';
import '../utils/app_logger.dart';

/// خدمة تحسين الأداء للتطبيق
class PerformanceService {
  static PerformanceService? _instance;
  static PerformanceService get instance =>
      _instance ??= PerformanceService._();

  PerformanceService._();

  final FirebaseService _firebase = FirebaseService.instance;

  // تخزين مؤقت للمواد
  static final Map<String, List<SubjectModel>> _subjectsCache = {};
  static final Map<String, DateTime> _subjectsCacheTime = {};

  // تخزين مؤقت لمواضيع الدروس
  static final Map<String, List<LessonTopicsModel>> _topicsCache = {};
  static final Map<String, DateTime> _topicsCacheTime = {};

  // تخزين مؤقت لإعدادات المعلم
  static final Map<String, TeacherSetupModel> _setupCache = {};
  static final Map<String, DateTime> _setupCacheTime = {};

  // مدة انتهاء صلاحية التخزين المؤقت (3 دقائق)
  static const Duration _cacheExpiration = Duration(minutes: 3);

  /// التحقق من صحة التخزين المؤقت
  bool _isCacheValid(DateTime? timestamp) {
    if (timestamp == null) return false;
    return DateTime.now().difference(timestamp) < _cacheExpiration;
  }

  /// تحميل المواد مع التخزين المؤقت والتحسين
  Future<List<SubjectModel>> loadSubjectsOptimized() async {
    const cacheKey = 'all_subjects';

    // التحقق من التخزين المؤقت
    if (_isCacheValid(_subjectsCacheTime[cacheKey])) {
      AppLogger.debug('📦 استخدام المواد من التخزين المؤقت');
      return _subjectsCache[cacheKey] ?? [];
    }

    try {
      AppLogger.debug('🔄 تحميل المواد من قاعدة البيانات...');

      // استعلام محسن مع حدود
      final querySnapshot = await _firebase.firestore
          .collection('subjects')
          .where('isActive', isEqualTo: true)
          .limit(50) // تحديد عدد النتائج
          .get()
          .timeout(const Duration(seconds: 8)); // مهلة زمنية

      final subjects = querySnapshot.docs
          .map((doc) {
            try {
              return SubjectModel.fromFirestore(doc);
            } catch (e) {
              AppLogger.error('خطأ في تحويل المادة ${doc.id}: $e');
              return null;
            }
          })
          .where((subject) => subject != null)
          .cast<SubjectModel>()
          .toList();

      // حفظ في التخزين المؤقت
      _subjectsCache[cacheKey] = subjects;
      _subjectsCacheTime[cacheKey] = DateTime.now();

      AppLogger.debug('✅ تم تحميل ${subjects.length} مادة');
      return subjects;
    } catch (e) {
      AppLogger.error('❌ خطأ في تحميل المواد: $e');

      // إرجاع البيانات المخزنة مؤقتاً حتى لو انتهت صلاحيتها
      return _subjectsCache[cacheKey] ?? [];
    }
  }

  /// تحميل مواضيع الدروس مع التحسين
  Future<List<LessonTopicsModel>> loadLessonTopicsOptimized(
      String teacherId) async {
    final cacheKey = 'topics_$teacherId';

    // التحقق من التخزين المؤقت
    if (_isCacheValid(_topicsCacheTime[cacheKey])) {
      AppLogger.debug('📦 استخدام مواضيع الدروس من التخزين المؤقت');
      return _topicsCache[cacheKey] ?? [];
    }

    try {
      AppLogger.debug('🔄 تحميل مواضيع الدروس...');

      final querySnapshot = await _firebase.firestore
          .collection('lesson_topics')
          .where('teacherId', isEqualTo: teacherId)
          .limit(100) // تحديد عدد النتائج
          .get()
          .timeout(const Duration(seconds: 8));

      final topics = querySnapshot.docs
          .map((doc) {
            try {
              return LessonTopicsModel.fromFirestore(doc);
            } catch (e) {
              AppLogger.error('خطأ في تحويل موضوع الدرس ${doc.id}: $e');
              return null;
            }
          })
          .where((topic) => topic != null)
          .cast<LessonTopicsModel>()
          .toList();

      // حفظ في التخزين المؤقت
      _topicsCache[cacheKey] = topics;
      _topicsCacheTime[cacheKey] = DateTime.now();

      AppLogger.debug('✅ تم تحميل ${topics.length} موضوع درس');
      return topics;
    } catch (e) {
      AppLogger.error('❌ خطأ في تحميل مواضيع الدروس: $e');
      return _topicsCache[cacheKey] ?? [];
    }
  }

  /// تحميل إعدادات المعلم مع التحسين
  Future<TeacherSetupModel?> loadTeacherSetupOptimized(String teacherId) async {
    final cacheKey = 'setup_$teacherId';

    // التحقق من التخزين المؤقت
    if (_isCacheValid(_setupCacheTime[cacheKey])) {
      AppLogger.debug('📦 استخدام إعدادات المعلم من التخزين المؤقت');
      return _setupCache[cacheKey];
    }

    try {
      AppLogger.debug('🔄 تحميل إعدادات المعلم...');

      final setupDoc = await _firebase.firestore
          .collection('teacher_setups')
          .doc(teacherId)
          .get()
          .timeout(const Duration(seconds: 8));

      if (!setupDoc.exists) {
        AppLogger.debug('❌ لا توجد إعدادات للمعلم');
        return null;
      }

      final setup = TeacherSetupModel.fromFirestore(setupDoc);

      // حفظ في التخزين المؤقت
      _setupCache[cacheKey] = setup;
      _setupCacheTime[cacheKey] = DateTime.now();

      AppLogger.debug('✅ تم تحميل إعدادات المعلم');
      return setup;
    } catch (e) {
      AppLogger.error('❌ خطأ في تحميل إعدادات المعلم: $e');
      return _setupCache[cacheKey];
    }
  }

  /// حفظ البيانات مع التحسين
  Future<bool> saveDataOptimized<T>({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
    String? cacheKey,
  }) async {
    try {
      AppLogger.debug('💾 حفظ البيانات في $collection/$docId');

      // حفظ مع مهلة زمنية
      await _firebase.firestore
          .collection(collection)
          .doc(docId)
          .set(data, SetOptions(merge: true))
          .timeout(const Duration(seconds: 10));

      // مسح التخزين المؤقت المرتبط
      if (cacheKey != null) {
        _clearSpecificCache(cacheKey);
      }

      AppLogger.debug('✅ تم حفظ البيانات بنجاح');
      return true;
    } catch (e) {
      AppLogger.error('❌ خطأ في حفظ البيانات: $e');
      return false;
    }
  }

  /// مسح تخزين مؤقت محدد
  void _clearSpecificCache(String cacheKey) {
    if (cacheKey.startsWith('subjects')) {
      _subjectsCache.remove(cacheKey);
      _subjectsCacheTime.remove(cacheKey);
    } else if (cacheKey.startsWith('topics')) {
      _topicsCache.remove(cacheKey);
      _topicsCacheTime.remove(cacheKey);
    } else if (cacheKey.startsWith('setup')) {
      _setupCache.remove(cacheKey);
      _setupCacheTime.remove(cacheKey);
    }
  }

  /// مسح جميع التخزين المؤقت
  void clearAllCache() {
    _subjectsCache.clear();
    _subjectsCacheTime.clear();
    _topicsCache.clear();
    _topicsCacheTime.clear();
    _setupCache.clear();
    _setupCacheTime.clear();
    AppLogger.debug('🧹 تم مسح جميع التخزين المؤقت');
  }

  /// مسح التخزين المؤقت المنتهي الصلاحية
  void cleanExpiredCache() {
    final now = DateTime.now();

    // تنظيف المواد
    _subjectsCacheTime.removeWhere((key, time) {
      final expired = now.difference(time) >= _cacheExpiration;
      if (expired) _subjectsCache.remove(key);
      return expired;
    });

    // تنظيف المواضيع
    _topicsCacheTime.removeWhere((key, time) {
      final expired = now.difference(time) >= _cacheExpiration;
      if (expired) _topicsCache.remove(key);
      return expired;
    });

    // تنظيف الإعدادات
    _setupCacheTime.removeWhere((key, time) {
      final expired = now.difference(time) >= _cacheExpiration;
      if (expired) _setupCache.remove(key);
      return expired;
    });

    AppLogger.debug('🧹 تم تنظيف التخزين المؤقت المنتهي الصلاحية');
  }

  /// الحصول على إحصائيات التخزين المؤقت
  Map<String, int> getCacheStats() {
    return {
      'subjects': _subjectsCache.length,
      'topics': _topicsCache.length,
      'setups': _setupCache.length,
    };
  }
}
