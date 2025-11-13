import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'cache_service.dart';

/// خدمة تحسين الأداء للاستعلامات
class PerformanceOptimizationService {
  static PerformanceOptimizationService? _instance;
  static PerformanceOptimizationService get instance =>
      _instance ??= PerformanceOptimizationService._();

  PerformanceOptimizationService._();

  final FirebaseService _firebase = FirebaseService.instance;
  final CacheService _cache = CacheService.instance;

  /// الحصول على واجبات المعلم مع التخزين المؤقت
  Stream<List<HomeworkModel>> getTeacherHomeworksOptimized(String teacherId) {
    final cacheKey = _cache.getTeacherHomeworksKey(teacherId);

    return _firebase.homeworksCollection
        .where('teacherId', isEqualTo: teacherId)
        .orderBy('date', descending: true)
        .limit(50) // تحديد عدد النتائج لتحسين الأداء
        .snapshots()
        .map((snapshot) {
      final homeworks = snapshot.docs
          .map((doc) {
            try {
              return HomeworkModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((homework) => homework != null)
          .cast<HomeworkModel>()
          .toList();

      // حفظ في التخزين المؤقت
      _cache.cacheHomeworks(cacheKey, homeworks);

      return homeworks;
    });
  }

  /// الحصول على واجبات المستوى التعليمي مع التخزين المؤقت
  Stream<List<HomeworkModel>> getEducationLevelHomeworksOptimized(
      EducationLevel educationLevel) {
    final cacheKey = _cache.getEducationLevelHomeworksKey(educationLevel);
    final levelString = educationLevel.toString().split('.').last;

    return _firebase.homeworksCollection
        .where('educationLevel', isEqualTo: levelString)
        .orderBy('date', descending: true)
        .limit(100) // تحديد عدد النتائج
        .snapshots()
        .map((snapshot) {
      final homeworks = snapshot.docs
          .map((doc) {
            try {
              return HomeworkModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((homework) => homework != null)
          .cast<HomeworkModel>()
          .toList();

      // حفظ في التخزين المؤقت
      _cache.cacheHomeworks(cacheKey, homeworks);

      return homeworks;
    });
  }

  /// الحصول على خطط المعلم الأسبوعية مع التخزين المؤقت
  Stream<List<WeeklyPlanModel>> getTeacherWeeklyPlansOptimized(
      String teacherId) {
    final cacheKey = _cache.getTeacherWeeklyPlansKey(teacherId);

    return _firebase.weeklyPlansCollection
        .where('teacherId', isEqualTo: teacherId)
        .orderBy('weekNumber', descending: false)
        .limit(30) // تحديد عدد النتائج
        .snapshots()
        .map((snapshot) {
      final plans = snapshot.docs
          .map((doc) {
            try {
              return WeeklyPlanModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((plan) => plan != null)
          .cast<WeeklyPlanModel>()
          .toList();

      // حفظ في التخزين المؤقت
      _cache.cacheWeeklyPlans(cacheKey, plans);

      return plans;
    });
  }

  /// الحصول على خطط المستوى التعليمي مع التخزين المؤقت
  Stream<List<WeeklyPlanModel>> getEducationLevelWeeklyPlansOptimized(
      EducationLevel educationLevel) {
    final cacheKey = _cache.getEducationLevelWeeklyPlansKey(educationLevel);
    final levelString = educationLevel.toString().split('.').last;

    return _firebase.weeklyPlansCollection
        .where('educationLevel', isEqualTo: levelString)
        .orderBy('weekNumber', descending: false)
        .limit(50) // تحديد عدد النتائج
        .snapshots()
        .map((snapshot) {
      final plans = snapshot.docs
          .map((doc) {
            try {
              return WeeklyPlanModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((plan) => plan != null)
          .cast<WeeklyPlanModel>()
          .toList();

      // حفظ في التخزين المؤقت
      _cache.cacheWeeklyPlans(cacheKey, plans);

      return plans;
    });
  }

  /// استعلام محسن للواجبات بالتاريخ
  Future<List<HomeworkModel>> getHomeworksByDateOptimized({
    required DateTime date,
    EducationLevel? educationLevel,
    String? teacherId,
  }) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    Query query = _firebase.homeworksCollection;

    // إضافة المرشحات حسب الأولوية
    if (teacherId != null) {
      query = query.where('teacherId', isEqualTo: teacherId);
    } else if (educationLevel != null) {
      query = query
          .where('educationLevel', isEqualTo: educationLevel.toString().split('.').last);
    }

    // تحديد عدد النتائج
    query = query.limit(50);

    final snapshot = await query.get();

    // تصفية التاريخ محلياً
    final homeworks = snapshot.docs
        .map((doc) {
          try {
            final homework = HomeworkModel.fromFirestore(doc);
            // فحص التاريخ
            if (homework.date.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
                homework.date.isBefore(endOfDay.add(const Duration(seconds: 1)))) {
              return homework;
            }
            return null;
          } catch (e) {
            return null;
          }
        })
        .where((homework) => homework != null)
        .cast<HomeworkModel>()
        .toList();

    // ترتيب محلي
    homeworks.sort((a, b) => a.date.compareTo(b.date));

    return homeworks;
  }

  /// استعلام محسن للخطط الأسبوعية
  Future<List<WeeklyPlanModel>> getWeeklyPlansByWeekOptimized({
    required int weekNumber,
    EducationLevel? educationLevel,
    String? teacherId,
  }) async {
    Query query = _firebase.weeklyPlansCollection;

    // إضافة المرشحات حسب الأولوية
    if (teacherId != null) {
      query = query.where('teacherId', isEqualTo: teacherId);
    } else if (educationLevel != null) {
      query = query
          .where('educationLevel', isEqualTo: educationLevel.toString().split('.').last);
    }

    // تحديد عدد النتائج
    query = query.limit(30);

    final snapshot = await query.get();

    // تصفية رقم الأسبوع محلياً
    final plans = snapshot.docs
        .map((doc) {
          try {
            final plan = WeeklyPlanModel.fromFirestore(doc);
            if (plan.weekNumber == weekNumber) {
              return plan;
            }
            return null;
          } catch (e) {
            return null;
          }
        })
        .where((plan) => plan != null)
        .cast<WeeklyPlanModel>()
        .toList();

    return plans;
  }

  /// تحسين استعلام البحث
  Future<List<HomeworkModel>> searchHomeworksOptimized({
    required String searchTerm,
    EducationLevel? educationLevel,
    String? teacherId,
  }) async {
    Query query = _firebase.homeworksCollection;

    // إضافة المرشحات الأساسية
    if (teacherId != null) {
      query = query.where('teacherId', isEqualTo: teacherId);
    } else if (educationLevel != null) {
      query = query
          .where('educationLevel', isEqualTo: educationLevel.toString().split('.').last);
    }

    // تحديد عدد النتائج للبحث
    query = query.limit(100);

    final snapshot = await query.get();

    // البحث محلياً في النصوص
    final searchTermLower = searchTerm.toLowerCase();
    final homeworks = snapshot.docs
        .map((doc) {
          try {
            final homework = HomeworkModel.fromFirestore(doc);
            // البحث في النصوص
            if (homework.subject.toLowerCase().contains(searchTermLower) ||
                homework.lessonTopic.toLowerCase().contains(searchTermLower) ||
                homework.homeworkText.toLowerCase().contains(searchTermLower)) {
              return homework;
            }
            return null;
          } catch (e) {
            return null;
          }
        })
        .where((homework) => homework != null)
        .cast<HomeworkModel>()
        .toList();

    // ترتيب حسب التاريخ
    homeworks.sort((a, b) => b.date.compareTo(a.date));

    return homeworks;
  }

  /// مسح التخزين المؤقت عند إنشاء/تحديث/حذف البيانات
  void invalidateCache({
    String? teacherId,
    EducationLevel? educationLevel,
  }) {
    if (teacherId != null) {
      _cache.clearHomeworkCache(_cache.getTeacherHomeworksKey(teacherId));
      _cache.clearWeeklyPlanCache(_cache.getTeacherWeeklyPlansKey(teacherId));
    }

    if (educationLevel != null) {
      _cache.clearHomeworkCache(_cache.getEducationLevelHomeworksKey(educationLevel));
      _cache.clearWeeklyPlanCache(_cache.getEducationLevelWeeklyPlansKey(educationLevel));
    }

    // مسح التخزين المؤقت العام
    if (teacherId == null && educationLevel == null) {
      _cache.clearAllCache();
    }
  }
}
