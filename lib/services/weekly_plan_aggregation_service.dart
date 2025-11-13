import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import '../models/aggregated_weekly_plan_model.dart';
import 'firebase_service.dart';
import '../utils/constants.dart';

/// خدمة تجميع الخطط الأسبوعية وإنشاء جدول موحد
class WeeklyPlanAggregationService {
  static final WeeklyPlanAggregationService _instance =
      WeeklyPlanAggregationService._internal();
  factory WeeklyPlanAggregationService() => _instance;
  WeeklyPlanAggregationService._internal();

  static WeeklyPlanAggregationService get instance => _instance;

  final FirebaseService _firebase = FirebaseService.instance;

  /// الحصول على جميع الفصول المتاحة لمرحلة معينة
  List<Map<String, dynamic>> _getAllAvailableClasses(
      EducationLevel educationLevel) {
    final List<Map<String, dynamic>> classes = [];
    final grades =
        AppConstants.gradesByLevel[educationLevel.toString().split('.').last] ??
            [];

    for (final grade in grades) {
      for (final section in AppConstants.defaultSections) {
        classes.add({
          'educationLevel': educationLevel,
          'grade': grade,
          'section': section,
          'classKey':
              '${educationLevel.toString().split('.').last}_${grade}_$section',
        });
      }
    }

    return classes;
  }

  /// تجميع الخطط الأسبوعية لمرحلة معينة مع إنشاء جداول فارغة للفصول بدون خطط
  Future<List<AggregatedWeeklyPlan>> aggregateWeeklyPlansByLevel({
    required EducationLevel educationLevel,
    int? weekNumber,
    bool includeEmptyClasses = true,
  }) async {
    try {
      final targetWeek = weekNumber ?? 1;

      // الحصول على جميع الفصول المتاحة لهذه المرحلة
      final availableClasses = _getAllAvailableClasses(educationLevel);

      // جلب جميع الخطط للمرحلة فقط ثم التصفية محلياً لتجنب مشكلة الفهرس المركب
      final query = _firebase.weeklyPlansCollection.where('educationLevel',
          isEqualTo: educationLevel.toString().split('.').last);

      final snapshot = await query.get();
      final allPlans = snapshot.docs
          .map((doc) => WeeklyPlanModel.fromFirestore(doc))
          .toList();

      // تصفية محلية حسب رقم الأسبوع
      final plans =
          allPlans.where((plan) => plan.weekNumber == targetWeek).toList();

      // تم العثور على ${plans.length} خطة أسبوعية للأسبوع المحدد

      // تجميع الخطط حسب الفصل
      final Map<String, List<WeeklyPlanModel>> groupedPlans = {};

      for (final plan in plans) {
        final classKey =
            '${educationLevel.toString().split('.').last}_${plan.grade}_${plan.section}';

        if (!groupedPlans.containsKey(classKey)) {
          groupedPlans[classKey] = [];
        }

        groupedPlans[classKey]!.add(plan);
      }

      // إنشاء جداول للفصول حسب الخيار المحدد
      final List<AggregatedWeeklyPlan> result = [];

      if (includeEmptyClasses) {
        // إنشاء جداول لجميع الفصول (مع الفارغة)
        for (final classInfo in availableClasses) {
          final classKey = classInfo['classKey'] as String;
          final plansForClass = groupedPlans[classKey] ?? [];

          // دمج الخطط في جدول موحد (أو إنشاء جدول فارغ)
          final schedule = plansForClass.isNotEmpty
              ? _mergeWeeklyPlans(plansForClass)
              : _createEmptySchedule();

          result.add(AggregatedWeeklyPlan(
            classKey: classKey,
            educationLevel: classInfo['educationLevel'] as EducationLevel,
            grade: classInfo['grade'] as int,
            section: classInfo['section'] as String,
            weekNumber: targetWeek,
            schedule: schedule,
            sourcePlans: plansForClass,
            aggregationDate: DateTime.now(),
          ));
        }
      } else {
        // إنشاء جداول فقط للفصول التي بها خطط
        for (final classKey in groupedPlans.keys) {
          final plansForClass = groupedPlans[classKey]!;

          // البحث عن معلومات الفصل
          final classInfo = availableClasses.firstWhere(
            (info) => info['classKey'] == classKey,
            orElse: () => {
              'classKey': classKey,
              'educationLevel': plansForClass.first.educationLevel,
              'grade': plansForClass.first.grade,
              'section': plansForClass.first.section,
            },
          );

          // دمج الخطط في جدول موحد
          final schedule = _mergeWeeklyPlans(plansForClass);

          result.add(AggregatedWeeklyPlan(
            classKey: classKey,
            educationLevel: classInfo['educationLevel'] as EducationLevel,
            grade: classInfo['grade'] as int,
            section: classInfo['section'] as String,
            weekNumber: targetWeek,
            schedule: schedule,
            sourcePlans: plansForClass,
            aggregationDate: DateTime.now(),
          ));
        }
      }

      // ترتيب النتائج حسب الصف والفصل
      result.sort((a, b) {
        final gradeComparison = a.grade.compareTo(b.grade);
        if (gradeComparison != 0) return gradeComparison;
        return a.section.compareTo(b.section);
      });

      return result;
    } catch (e) {
      throw Exception('خطأ في تجميع الخطط الأسبوعية: $e');
    }
  }

  /// إنشاء جدول فارغ
  Map<WeekDay, Map<int, WeeklyPlanEntry>> _createEmptySchedule() {
    final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule = {};

    // تهيئة الجدول الفارغ
    for (final day in WeekDay.values) {
      schedule[day] = {};
    }

    return schedule;
  }

  /// دمج عدة خطط أسبوعية في جدول موحد
  Map<WeekDay, Map<int, WeeklyPlanEntry>> _mergeWeeklyPlans(
      List<WeeklyPlanModel> plans) {
    final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule = {};

    // تهيئة الجدول
    for (final day in WeekDay.values) {
      schedule[day] = {};
    }

    // دمج جميع الخطط
    for (final plan in plans) {
      for (final entry in plan.entries) {
        if (!schedule[entry.day]!.containsKey(entry.period)) {
          schedule[entry.day]![entry.period] = entry;
        } else {
          // في حالة التعارض، نأخذ آخر خطة (الأحدث)
          final existingEntry = schedule[entry.day]![entry.period]!;
          final currentPlan =
              plans.firstWhere((p) => p.entries.contains(entry));
          final existingPlan =
              plans.firstWhere((p) => p.entries.contains(existingEntry));

          if (currentPlan.updatedAt.isAfter(existingPlan.updatedAt)) {
            schedule[entry.day]![entry.period] = entry;
          }
        }
      }
    }

    return schedule;
  }

  /// تجميع الخطط لجميع المراحل (للمدير فقط)
  Future<List<AggregatedWeeklyPlan>> aggregateAllWeeklyPlans({
    int? weekNumber,
    bool includeEmptyClasses = true,
  }) async {
    try {
      final List<AggregatedWeeklyPlan> allAggregated = [];

      for (final level in EducationLevel.values) {
        final levelPlans = await aggregateWeeklyPlansByLevel(
          educationLevel: level,
          weekNumber: weekNumber,
          includeEmptyClasses: includeEmptyClasses,
        );
        allAggregated.addAll(levelPlans);
      }

      return allAggregated;
    } catch (e) {
      throw Exception('خطأ في تجميع جميع الخطط الأسبوعية: $e');
    }
  }

  /// تجميع الخطة لفصل محدد
  Future<AggregatedWeeklyPlan?> aggregateWeeklyPlanForClass({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    int? weekNumber,
  }) async {
    try {
      final targetWeek = weekNumber ?? 1;

      // جلب الخطط للفصل المحدد باستخدام التصفية المحلية
      final snapshot = await _firebase.weeklyPlansCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .get();

      final plans = snapshot.docs
          .map((doc) => WeeklyPlanModel.fromFirestore(doc))
          .where((plan) =>
              plan.grade == grade &&
              plan.section == section &&
              plan.weekNumber == targetWeek)
          .toList();

      if (plans.isEmpty) {
        return null;
      }

      final classKey =
          '${educationLevel.toString().split('.').last}_${grade}_$section';
      final schedule = _mergeWeeklyPlans(plans);

      return AggregatedWeeklyPlan(
        classKey: classKey,
        educationLevel: educationLevel,
        grade: grade,
        section: section,
        weekNumber: targetWeek,
        schedule: schedule,
        sourcePlans: plans,
        aggregationDate: DateTime.now(),
      );
    } catch (e) {
      throw Exception('خطأ في تجميع خطة الفصل: $e');
    }
  }

  /// الحصول على إحصائيات الخطط الأسبوعية
  Future<Map<String, dynamic>> getWeeklyPlanStatistics({
    EducationLevel? educationLevel,
    int? weekNumber,
  }) async {
    try {
      final List<AggregatedWeeklyPlan> aggregated;

      if (educationLevel != null) {
        aggregated = await aggregateWeeklyPlansByLevel(
          educationLevel: educationLevel,
          weekNumber: weekNumber,
        );
      } else {
        aggregated = await aggregateAllWeeklyPlans(weekNumber: weekNumber);
      }

      final int totalClasses = aggregated.length;
      final int classesWithPlans =
          aggregated.where((item) => item.sourcePlans.isNotEmpty).length;
      final int totalConflicts = aggregated.fold(
          0, (total, item) => total + item.getConflicts().length);

      // إحصائيات المواد
      final Map<String, int> subjectStats = {};
      final Map<String, int> periodStats = {};

      for (final item in aggregated) {
        for (final dayEntry in item.schedule.entries) {
          for (final periodEntry in dayEntry.value.entries) {
            final entry = periodEntry.value;
            subjectStats[entry.subject] =
                (subjectStats[entry.subject] ?? 0) + 1;
            periodStats['الحصة ${periodEntry.key}'] =
                (periodStats['الحصة ${periodEntry.key}'] ?? 0) + 1;
          }
        }
      }

      return {
        'totalClasses': totalClasses,
        'classesWithPlans': classesWithPlans,
        'classesWithoutPlans': totalClasses - classesWithPlans,
        'totalConflicts': totalConflicts,
        'subjectStats': subjectStats,
        'periodStats': periodStats,
        'weekNumber': weekNumber ?? 1,
        'aggregationDate': DateTime.now(),
      };
    } catch (e) {
      throw Exception('خطأ في حساب إحصائيات الخطط الأسبوعية: $e');
    }
  }

  /// البحث في الخطط المجمعة
  List<AggregatedWeeklyPlan> searchAggregatedPlans(
    List<AggregatedWeeklyPlan> plans,
    String query,
  ) {
    if (query.isEmpty) return plans;

    final lowerQuery = query.toLowerCase();
    return plans.where((item) {
      // البحث في اسم الفصل
      if (item.displayName.toLowerCase().contains(lowerQuery)) {
        return true;
      }

      // البحث في محتوى الخطط
      return item.schedule.values.any((daySchedule) => daySchedule.values.any(
          (entry) =>
              entry.subject.toLowerCase().contains(lowerQuery) ||
              entry.lessonTopic.toLowerCase().contains(lowerQuery)));
    }).toList();
  }
}
