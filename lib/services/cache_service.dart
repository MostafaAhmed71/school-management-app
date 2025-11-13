import 'dart:async';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';

/// خدمة التخزين المؤقت لتحسين الأداء
class CacheService {
  static CacheService? _instance;
  static CacheService get instance => _instance ??= CacheService._();

  CacheService._();

  // تخزين مؤقت للواجبات
  final Map<String, List<HomeworkModel>> _homeworkCache = {};
  final Map<String, DateTime> _homeworkCacheTimestamp = {};

  // تخزين مؤقت للخطط الأسبوعية
  final Map<String, List<WeeklyPlanModel>> _weeklyPlanCache = {};
  final Map<String, DateTime> _weeklyPlanCacheTimestamp = {};

  // مدة انتهاء صلاحية التخزين المؤقت (5 دقائق)
  static const Duration _cacheExpiration = Duration(minutes: 5);

  /// التحقق من صحة التخزين المؤقت
  bool _isCacheValid(DateTime? timestamp) {
    if (timestamp == null) return false;
    return DateTime.now().difference(timestamp) < _cacheExpiration;
  }

  /// الحصول على الواجبات من التخزين المؤقت
  List<HomeworkModel>? getCachedHomeworks(String key) {
    if (_isCacheValid(_homeworkCacheTimestamp[key])) {
      return _homeworkCache[key];
    }
    return null;
  }

  /// حفظ الواجبات في التخزين المؤقت
  void cacheHomeworks(String key, List<HomeworkModel> homeworks) {
    _homeworkCache[key] = List.from(homeworks);
    _homeworkCacheTimestamp[key] = DateTime.now();
  }

  /// الحصول على الخطط الأسبوعية من التخزين المؤقت
  List<WeeklyPlanModel>? getCachedWeeklyPlans(String key) {
    if (_isCacheValid(_weeklyPlanCacheTimestamp[key])) {
      return _weeklyPlanCache[key];
    }
    return null;
  }

  /// حفظ الخطط الأسبوعية في التخزين المؤقت
  void cacheWeeklyPlans(String key, List<WeeklyPlanModel> plans) {
    _weeklyPlanCache[key] = List.from(plans);
    _weeklyPlanCacheTimestamp[key] = DateTime.now();
  }

  /// إنشاء مفتاح للواجبات حسب المعلم
  String getTeacherHomeworksKey(String teacherId) {
    return 'teacher_homeworks_$teacherId';
  }

  /// إنشاء مفتاح للواجبات حسب المستوى التعليمي
  String getEducationLevelHomeworksKey(EducationLevel level) {
    return 'education_level_homeworks_${level.toString().split('.').last}';
  }

  /// إنشاء مفتاح للخطط الأسبوعية حسب المعلم
  String getTeacherWeeklyPlansKey(String teacherId) {
    return 'teacher_weekly_plans_$teacherId';
  }

  /// إنشاء مفتاح للخطط الأسبوعية حسب المستوى التعليمي
  String getEducationLevelWeeklyPlansKey(EducationLevel level) {
    return 'education_level_weekly_plans_${level.toString().split('.').last}';
  }

  /// مسح التخزين المؤقت للواجبات
  void clearHomeworkCache([String? specificKey]) {
    if (specificKey != null) {
      _homeworkCache.remove(specificKey);
      _homeworkCacheTimestamp.remove(specificKey);
    } else {
      _homeworkCache.clear();
      _homeworkCacheTimestamp.clear();
    }
  }

  /// مسح التخزين المؤقت للخطط الأسبوعية
  void clearWeeklyPlanCache([String? specificKey]) {
    if (specificKey != null) {
      _weeklyPlanCache.remove(specificKey);
      _weeklyPlanCacheTimestamp.remove(specificKey);
    } else {
      _weeklyPlanCache.clear();
      _weeklyPlanCacheTimestamp.clear();
    }
  }

  /// مسح جميع التخزين المؤقت
  void clearAllCache() {
    clearHomeworkCache();
    clearWeeklyPlanCache();
  }

  /// إحصائيات التخزين المؤقت
  Map<String, dynamic> getCacheStats() {
    return {
      'homework_cache_size': _homeworkCache.length,
      'weekly_plan_cache_size': _weeklyPlanCache.length,
      'homework_cache_keys': _homeworkCache.keys.toList(),
      'weekly_plan_cache_keys': _weeklyPlanCache.keys.toList(),
    };
  }

  /// تنظيف التخزين المؤقت المنتهي الصلاحية
  void cleanExpiredCache() {
    final now = DateTime.now();

    // تنظيف تخزين الواجبات المنتهي الصلاحية
    final expiredHomeworkKeys = <String>[];
    for (final entry in _homeworkCacheTimestamp.entries) {
      if (now.difference(entry.value) >= _cacheExpiration) {
        expiredHomeworkKeys.add(entry.key);
      }
    }
    for (final key in expiredHomeworkKeys) {
      _homeworkCache.remove(key);
      _homeworkCacheTimestamp.remove(key);
    }

    // تنظيف تخزين الخطط الأسبوعية المنتهي الصلاحية
    final expiredWeeklyPlanKeys = <String>[];
    for (final entry in _weeklyPlanCacheTimestamp.entries) {
      if (now.difference(entry.value) >= _cacheExpiration) {
        expiredWeeklyPlanKeys.add(entry.key);
      }
    }
    for (final key in expiredWeeklyPlanKeys) {
      _weeklyPlanCache.remove(key);
      _weeklyPlanCacheTimestamp.remove(key);
    }
  }

  /// بدء تنظيف دوري للتخزين المؤقت
  Timer? _cleanupTimer;

  void startPeriodicCleanup() {
    _cleanupTimer?.cancel();
    _cleanupTimer = Timer.periodic(
      const Duration(minutes: 10),
      (_) => cleanExpiredCache(),
    );
  }

  /// إيقاف التنظيف الدوري
  void stopPeriodicCleanup() {
    _cleanupTimer?.cancel();
    _cleanupTimer = null;
  }

  /// تدمير الخدمة
  void dispose() {
    stopPeriodicCleanup();
    clearAllCache();
  }
}
