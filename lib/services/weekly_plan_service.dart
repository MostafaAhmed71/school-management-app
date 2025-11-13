import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import '../services/week_calculation_service.dart';
import '../utils/week_validation_helper.dart';
import 'firebase_service.dart';

class WeeklyPlanService {
  static WeeklyPlanService? _instance;
  static WeeklyPlanService get instance => _instance ??= WeeklyPlanService._();

  WeeklyPlanService._();

  final FirebaseService _firebase = FirebaseService.instance;
  final WeekCalculationService _weekService = WeekCalculationService.instance;

  // Create weekly plan with week validation
  Future<String> createWeeklyPlan(WeeklyPlanModel plan, {bool replaceConflicts = false}) async {
    try {
      // التحقق من صحة البيانات
      if (plan.entries.isEmpty) {
        throw Exception('لا يمكن حفظ خطة فارغة');
      }

      // التحقق من صحة رقم الأسبوع
      final weekValidation =
          WeekValidationHelper.validateWeekForCreation(plan.weekNumber);
      if (!weekValidation.isValid) {
        throw Exception(weekValidation.errorMessage ?? 'رقم الأسبوع غير صحيح');
      }

      if (replaceConflicts) {
        // حذف الحصص المتعارضة أولاً
        await _removeConflictingEntries(plan);
      } else {
        // Check for conflicts before creating
        await _checkForConflicts(plan);
      }

      // تحويل البيانات إلى Firestore
      final planData = plan.toFirestore();

      // إضافة البيانات إلى قاعدة البيانات
      final docRef = await _firebase.weeklyPlansCollection.add(planData);

      // التحقق من نجاح الإضافة
      if (docRef.id.isEmpty) {
        throw Exception('فشل في الحصول على معرف الخطة');
      }

      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في إنشاء الخطة الأسبوعية: $e');
    }
  }

  // Update weekly plan with week validation
  Future<void> updateWeeklyPlan(WeeklyPlanModel plan) async {
    try {
      // التحقق من صحة رقم الأسبوع للتعديل
      final weekValidation =
          WeekValidationHelper.validateWeekForEditing(plan.weekNumber);
      if (!weekValidation.isValid) {
        throw Exception(
            weekValidation.errorMessage ?? 'لا يمكن تعديل هذا الأسبوع');
      }

      // Check for conflicts before updating
      await _checkForConflicts(plan, excludeId: plan.id);

      await _firebase.weeklyPlansCollection
          .doc(plan.id)
          .update(plan.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث الخطة الأسبوعية: $e');
    }
  }

  // Delete weekly plan
  Future<void> deleteWeeklyPlan(String planId) async {
    try {
      await _firebase.weeklyPlansCollection.doc(planId).delete();
    } catch (e) {
      throw Exception('خطأ في حذف الخطة الأسبوعية: $e');
    }
  }

  // Get weekly plan by ID
  Future<WeeklyPlanModel?> getWeeklyPlanById(String planId) async {
    try {
      final doc = await _firebase.weeklyPlansCollection.doc(planId).get();
      if (doc.exists) {
        return WeeklyPlanModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب الخطة الأسبوعية: $e');
    }
  }

  // Get teacher's weekly plans
  Stream<List<WeeklyPlanModel>> getTeacherWeeklyPlans(String teacherId) {
    // استخدام التصفية المحلية للترتيب لتجنب مشكلة الفهرس المركب
    return _firebase.weeklyPlansCollection
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snapshot) {
      final plans = snapshot.docs
          .map((doc) {
            try {
              final plan = WeeklyPlanModel.fromFirestore(doc);
              return plan;
            } catch (e) {
              return null;
            }
          })
          .where((plan) => plan != null)
          .cast<WeeklyPlanModel>()
          .toList();

      // ترتيب محلي حسب رقم الأسبوع
      plans.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));

      return plans;
    });
  }

  // Get weekly plans by education level (for deputy/principal)
  Stream<List<WeeklyPlanModel>> getWeeklyPlansByEducationLevel(
    EducationLevel educationLevel,
  ) {
    final levelString = educationLevel.toString().split('.').last;

    // استخدام التصفية المحلية للترتيب لتجنب مشكلة الفهرس المركب
    return _firebase.weeklyPlansCollection
        .where('educationLevel', isEqualTo: levelString)
        .snapshots()
        .map((snapshot) {
      final plans = snapshot.docs
          .map((doc) {
            try {
              final plan = WeeklyPlanModel.fromFirestore(doc);
              return plan;
            } catch (e) {
              return null;
            }
          })
          .where((plan) => plan != null)
          .cast<WeeklyPlanModel>()
          .toList();

      // ترتيب محلي حسب رقم الأسبوع
      plans.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));

      return plans;
    });
  }

  // Get all weekly plans (for principal) - محسن للمراقبة اليومية والأسبوعية
  Stream<List<WeeklyPlanModel>> getAllWeeklyPlans() {
    // للمراقبة اليومية والأسبوعية، نحتاج جميع الخطط الحديثة
    // جلب الخطط من آخر شهرين فقط لتحسين الأداء
    final twoMonthsAgo = DateTime.now().subtract(const Duration(days: 60));

    return _firebase.weeklyPlansCollection
        .where('createdAt', isGreaterThan: twoMonthsAgo)
        .orderBy('createdAt', descending: true)
        .limit(200) // زيادة الحد لضمان عدم فقدان البيانات الحديثة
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

      return plans;
    });
  }

  // Get weekly plans for specific parameters
  Future<List<WeeklyPlanModel>> getWeeklyPlansForExport({
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    int? weekNumber,
  }) async {
    try {
      // استراتيجية بديلة: جلب جميع الخطط ثم التصفية محلياً لتجنب مشكلة الفهرس المركب
      if (educationLevel != null ||
          grade != null ||
          section != null ||
          weekNumber != null) {
        return await _getWeeklyPlansWithLocalFiltering(
          educationLevel: educationLevel,
          grade: grade,
          section: section,
          weekNumber: weekNumber,
        );
      }

      // إذا لم يتم تحديد أي مرشحات، جلب جميع الخطط
      final snapshot = await _firebase.weeklyPlansCollection
          .orderBy('weekNumber', descending: false)
          .get();

      final plans = snapshot.docs
          .map((doc) => WeeklyPlanModel.fromFirestore(doc))
          .toList();

      return plans;
    } catch (e) {
      throw Exception('خطأ في جلب الخطط الأسبوعية للتصدير: $e');
    }
  }

  // طريقة بديلة للتصفية المحلية
  Future<List<WeeklyPlanModel>> _getWeeklyPlansWithLocalFiltering({
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    int? weekNumber,
  }) async {
    // جلب جميع الخطط
    final snapshot = await _firebase.weeklyPlansCollection.get();

    // تحويل إلى نماذج
    final allPlans =
        snapshot.docs.map((doc) => WeeklyPlanModel.fromFirestore(doc)).toList();

    // التصفية المحلية
    final filteredPlans = allPlans.where((plan) {
      bool matches = true;

      if (educationLevel != null && plan.educationLevel != educationLevel) {
        matches = false;
      }

      if (grade != null && plan.grade != grade) {
        matches = false;
      }

      if (section != null && plan.section != section) {
        matches = false;
      }

      if (weekNumber != null && plan.weekNumber != weekNumber) {
        matches = false;
      }

      return matches;
    }).toList();

    // ترتيب النتائج
    filteredPlans.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));

    return filteredPlans;
  }

  // تشخيص قاعدة البيانات - للاستخدام عند الحاجة فقط
  Future<void> diagnoseWeeklyPlans() async {
    // هذه الدالة مخصصة للتشخيص عند الحاجة فقط
    // يمكن تفعيلها مؤقتاً عند الحاجة لتشخيص مشاكل قاعدة البيانات
  }

  // Check for schedule conflicts and return detailed information
  Future<ConflictCheckResult> checkForConflictsDetailed(WeeklyPlanModel plan,
      {String? excludeId}) async {
    final conflictDetails = <ConflictDetail>[];

    for (final entry in plan.entries) {
      final conflicts = await _checkPeriodConflict(
        educationLevel: plan.educationLevel,
        grade: plan.grade,
        section: plan.section,
        weekNumber: plan.weekNumber,
        day: entry.day,
        period: entry.period,
        excludeId: excludeId,
      );

      if (conflicts.isNotEmpty) {
        final conflictPlan = conflicts.first;
        conflictDetails.add(ConflictDetail(
          day: entry.day,
          period: entry.period,
          subject: entry.subject,
          lessonTopic: entry.lessonTopic,
          conflictingTeacherName: conflictPlan.teacherName,
          conflictingTeacherId: conflictPlan.teacherId,
          conflictingSubject: conflictPlan.entries
              .firstWhere((e) => e.day == entry.day && e.period == entry.period)
              .subject,
        ));
      }
    }

    return ConflictCheckResult(
      hasConflicts: conflictDetails.isNotEmpty,
      conflicts: conflictDetails,
    );
  }

  // Check for schedule conflicts (internal method)
  Future<void> _checkForConflicts(WeeklyPlanModel plan,
      {String? excludeId}) async {
    final result = await checkForConflictsDetailed(plan, excludeId: excludeId);

    if (result.hasConflicts) {
      final conflictMessages = result.conflicts.map((conflict) =>
          '• ${conflict.dayArabic} - الحصة ${conflict.period}: محجوزة للمعلم ${conflict.conflictingTeacherName} (${conflict.conflictingSubject})').toList();

      final errorMessage = '''
تعارض في الجدول الدراسي!

الحصص المتعارضة:
${conflictMessages.join('\n')}

يرجى تعديل الحصص المتعارضة أو اختيار حصص أخرى متاحة.
      '''.trim();

      throw Exception(errorMessage);
    }
  }

  // Remove conflicting entries from existing plans
  Future<void> _removeConflictingEntries(WeeklyPlanModel plan) async {
    final conflictResult = await checkForConflictsDetailed(plan);

    if (!conflictResult.hasConflicts) {
      return; // لا توجد تعارضات
    }

    // جمع معرفات الخطط المتعارضة
    final conflictingPlanIds = <String>{};

    for (final conflict in conflictResult.conflicts) {
      conflictingPlanIds.add(conflict.conflictingTeacherId);
    }

    // حذف الحصص المتعارضة من كل خطة
    for (final planId in conflictingPlanIds) {
      await _removeSpecificConflictingEntries(planId, plan);
    }
  }

  // Remove specific conflicting entries from a plan
  Future<void> _removeSpecificConflictingEntries(String planId, WeeklyPlanModel newPlan) async {
    try {
      final doc = await _firebase.weeklyPlansCollection.doc(planId).get();
      if (!doc.exists) return;

      final existingPlan = WeeklyPlanModel.fromFirestore(doc);

      // إزالة الحصص المتعارضة
      final updatedEntries = existingPlan.entries.where((existingEntry) {
        return !newPlan.entries.any((newEntry) =>
            existingEntry.day == newEntry.day &&
            existingEntry.period == newEntry.period &&
            existingPlan.educationLevel == newPlan.educationLevel &&
            existingPlan.grade == newPlan.grade &&
            existingPlan.section == newPlan.section &&
            existingPlan.weekNumber == newPlan.weekNumber);
      }).toList();

      // تحديث الخطة أو حذفها إذا لم تعد تحتوي على حصص
      if (updatedEntries.isEmpty) {
        await _firebase.weeklyPlansCollection.doc(planId).delete();
      } else {
        final updatedPlan = existingPlan.copyWith(
          entries: updatedEntries,
          updatedAt: DateTime.now(),
        );
        await _firebase.weeklyPlansCollection.doc(planId).update(updatedPlan.toFirestore());
      }
    } catch (e) {
      throw Exception('خطأ في إزالة الحصص المتعارضة: $e');
    }
  }

  // Check for period conflict
  Future<List<WeeklyPlanModel>> _checkPeriodConflict({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    required int weekNumber,
    required WeekDay day,
    required int period,
    String? excludeId,
  }) async {
    try {
      // استخدام التصفية المحلية لتجنب مشكلة الفهرس المركب
      final snapshot = await _firebase.weeklyPlansCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .get();

      final conflicts = <WeeklyPlanModel>[];

      for (final doc in snapshot.docs) {
        if (excludeId != null && doc.id == excludeId) continue;

        final plan = WeeklyPlanModel.fromFirestore(doc);

        // تطبيق التصفية المحلية
        if (plan.grade != grade ||
            plan.section != section ||
            plan.weekNumber != weekNumber) {
          continue;
        }

        // Check if any entry conflicts with the specified day and period
        final hasConflict = plan.entries
            .any((entry) => entry.day == day && entry.period == period);

        if (hasConflict) {
          conflicts.add(plan);
        }
      }

      return conflicts;
    } catch (e) {
      throw Exception('خطأ في التحقق من التعارض: $e');
    }
  }

  // Get available periods for a specific day
  Future<List<int>> getAvailablePeriods({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    required int weekNumber,
    required WeekDay day,
    String? excludeId,
  }) async {
    try {
      final allPeriods = List.generate(6, (index) => index + 1); // 1-6
      final conflicts = <int>[];

      // استخدام التصفية المحلية لتجنب مشكلة الفهرس المركب
      final snapshot = await _firebase.weeklyPlansCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .get();

      for (final doc in snapshot.docs) {
        if (excludeId != null && doc.id == excludeId) continue;

        final plan = WeeklyPlanModel.fromFirestore(doc);

        // تطبيق التصفية المحلية
        if (plan.grade != grade ||
            plan.section != section ||
            plan.weekNumber != weekNumber) {
          continue;
        }

        for (final entry in plan.entries) {
          if (entry.day == day) {
            conflicts.add(entry.period);
          }
        }
      }

      return allPeriods.where((period) => !conflicts.contains(period)).toList();
    } catch (e) {
      throw Exception('خطأ في جلب الحصص المتاحة: $e');
    }
  }

  // Get weekly plan summary for display
  Map<String, Map<int, WeeklyPlanEntry>> getWeeklyPlanSummary(
    WeeklyPlanModel plan,
  ) {
    final summary = <String, Map<int, WeeklyPlanEntry>>{};

    for (final day in WeekDay.values) {
      summary[day.toString().split('.').last] = {};

      for (int period = 1; period <= 6; period++) {
        final entry = plan.entries.firstWhere(
          (e) => e.day == day && e.period == period,
          orElse: () => WeeklyPlanEntry(
            day: day,
            period: period,
            subject: '',
            lessonTopic: '',
          ),
        );

        if (entry.subject.isNotEmpty) {
          summary[day.toString().split('.').last]![period] = entry;
        }
      }
    }

    return summary;
  }

  // Get weekly plans for a specific class
  Future<List<WeeklyPlanModel>> getWeeklyPlansForClass({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    required int weekNumber,
  }) async {
    try {
      // استخدام التصفية المحلية لتجنب مشكلة الفهرس المركب
      final snapshot = await _firebase.weeklyPlansCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .get();

      return snapshot.docs
          .map((doc) => WeeklyPlanModel.fromFirestore(doc))
          .where((plan) =>
              plan.grade == grade &&
              plan.section == section &&
              plan.weekNumber == weekNumber)
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب خطط الفصل: $e');
    }
  }
}

// Helper classes for conflict detection
class ConflictCheckResult {
  final bool hasConflicts;
  final List<ConflictDetail> conflicts;

  ConflictCheckResult({
    required this.hasConflicts,
    required this.conflicts,
  });
}

class ConflictDetail {
  final WeekDay day;
  final int period;
  final String subject;
  final String lessonTopic;
  final String conflictingTeacherName;
  final String conflictingTeacherId;
  final String conflictingSubject;

  ConflictDetail({
    required this.day,
    required this.period,
    required this.subject,
    required this.lessonTopic,
    required this.conflictingTeacherName,
    required this.conflictingTeacherId,
    required this.conflictingSubject,
  });

  String get dayArabic {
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
