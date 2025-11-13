import 'weekly_plan_model.dart';
import 'user_model.dart';
import '../utils/helpers.dart';

/// نموذج الخطة الأسبوعية المجمعة لفصل واحد
class AggregatedWeeklyPlan {
  final String classKey; // مثل: "ابتدائي_1_أ"
  final EducationLevel educationLevel;
  final int grade;
  final String section;
  final int weekNumber;
  final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule; // يوم -> حصة -> محتوى
  final List<WeeklyPlanModel> sourcePlans; // الخطط المصدرية
  final DateTime aggregationDate;

  AggregatedWeeklyPlan({
    required this.classKey,
    required this.educationLevel,
    required this.grade,
    required this.section,
    required this.weekNumber,
    required this.schedule,
    required this.sourcePlans,
    required this.aggregationDate,
  });

  String get displayName =>
      '${Helpers.getGradeArabic(grade, educationLevel)} ($section) - الأسبوع $weekNumber';

  /// الحصول على محتوى حصة معينة
  WeeklyPlanEntry? getEntry(WeekDay day, int period) {
    return schedule[day]?[period];
  }

  /// التحقق من وجود تعارض في الجدول
  List<String> getConflicts() {
    final List<String> conflicts = [];

    for (final dayEntry in schedule.entries) {
      for (final periodEntry in dayEntry.value.entries) {
        final day = dayEntry.key;
        final period = periodEntry.key;

        // البحث عن تعارضات في نفس الوقت
        final conflictingPlans = sourcePlans
            .where((plan) => plan.entries.any((entry) =>
                entry.day == day &&
                entry.period == period &&
                entry.subject != periodEntry.value.subject))
            .toList();

        if (conflictingPlans.length > 1) {
          conflicts.add('تعارض في ${_getDayArabic(day)} الحصة $period');
        }
      }
    }

    return conflicts;
  }

  String _getDayArabic(WeekDay day) {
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

  /// الحصول على المواد الفريدة في الخطة
  List<String> get uniqueSubjects {
    final Set<String> subjects = {};
    for (final daySchedule in schedule.values) {
      for (final entry in daySchedule.values) {
        subjects.add(entry.subject);
      }
    }
    return subjects.toList();
  }

  /// عدد الحصص المجدولة
  int get totalScheduledPeriods {
    return schedule.values
        .fold<int>(0, (sum, daySchedule) => sum + daySchedule.length);
  }

  /// التحقق من وجود حصص مجدولة
  bool get hasScheduledPeriods => totalScheduledPeriods > 0;

  /// الحصول على الحصص لمادة معينة
  List<MapEntry<WeekDay, int>> getPeriodsForSubject(String subject) {
    final List<MapEntry<WeekDay, int>> periods = [];

    for (final dayEntry in schedule.entries) {
      for (final periodEntry in dayEntry.value.entries) {
        if (periodEntry.value.subject == subject) {
          periods.add(MapEntry(dayEntry.key, periodEntry.key));
        }
      }
    }

    return periods;
  }

  /// تحويل إلى Map للتصدير
  Map<String, dynamic> toMap() {
    return {
      'classKey': classKey,
      'educationLevel': educationLevel.toString().split('.').last,
      'grade': grade,
      'section': section,
      'weekNumber': weekNumber,
      'schedule': _scheduleToMap(),
      'sourceplanCount': sourcePlans.length,
      'aggregationDate': aggregationDate.toIso8601String(),
      'displayName': displayName,
      'totalScheduledPeriods': totalScheduledPeriods,
      'uniqueSubjects': uniqueSubjects,
      'conflicts': getConflicts(),
    };
  }

  Map<String, dynamic> _scheduleToMap() {
    final Map<String, dynamic> scheduleMap = {};

    for (final dayEntry in schedule.entries) {
      final dayKey = dayEntry.key.toString().split('.').last;
      final Map<String, dynamic> daySchedule = {};

      for (final periodEntry in dayEntry.value.entries) {
        daySchedule[periodEntry.key.toString()] = periodEntry.value.toMap();
      }

      scheduleMap[dayKey] = daySchedule;
    }

    return scheduleMap;
  }

  /// إنشاء من Map
  factory AggregatedWeeklyPlan.fromMap(Map<String, dynamic> map) {
    return AggregatedWeeklyPlan(
      classKey: map['classKey'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString().split('.').last == map['educationLevel'],
        orElse: () => EducationLevel.middle,
      ),
      grade: map['grade'] ?? 1,
      section: map['section'] ?? 'أ',
      weekNumber: map['weekNumber'] ?? 1,
      schedule:
          _scheduleFromMap(map['schedule'] as Map<String, dynamic>? ?? {}),
      sourcePlans: [], // سيتم تعبئتها من مصدر آخر
      aggregationDate: DateTime.parse(
          map['aggregationDate'] ?? DateTime.now().toIso8601String()),
    );
  }

  static Map<WeekDay, Map<int, WeeklyPlanEntry>> _scheduleFromMap(
      Map<String, dynamic> scheduleMap) {
    final Map<WeekDay, Map<int, WeeklyPlanEntry>> schedule = {};

    for (final dayEntry in scheduleMap.entries) {
      final day = WeekDay.values.firstWhere(
        (d) => d.toString().split('.').last == dayEntry.key,
        orElse: () => WeekDay.sunday,
      );

      final Map<int, WeeklyPlanEntry> daySchedule = {};
      final dayData = dayEntry.value as Map<String, dynamic>;

      for (final periodEntry in dayData.entries) {
        final period = int.tryParse(periodEntry.key) ?? 1;
        daySchedule[period] =
            WeeklyPlanEntry.fromMap(periodEntry.value as Map<String, dynamic>);
      }

      schedule[day] = daySchedule;
    }

    return schedule;
  }

  /// نسخ مع تعديل
  AggregatedWeeklyPlan copyWith({
    String? classKey,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    int? weekNumber,
    Map<WeekDay, Map<int, WeeklyPlanEntry>>? schedule,
    List<WeeklyPlanModel>? sourcePlans,
    DateTime? aggregationDate,
  }) {
    return AggregatedWeeklyPlan(
      classKey: classKey ?? this.classKey,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      weekNumber: weekNumber ?? this.weekNumber,
      schedule: schedule ?? this.schedule,
      sourcePlans: sourcePlans ?? this.sourcePlans,
      aggregationDate: aggregationDate ?? this.aggregationDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AggregatedWeeklyPlan &&
        other.classKey == classKey &&
        other.educationLevel == educationLevel &&
        other.grade == grade &&
        other.section == section &&
        other.weekNumber == weekNumber &&
        other.aggregationDate == aggregationDate;
  }

  @override
  int get hashCode {
    return classKey.hashCode ^
        educationLevel.hashCode ^
        grade.hashCode ^
        section.hashCode ^
        weekNumber.hashCode ^
        aggregationDate.hashCode;
  }

  @override
  String toString() {
    return 'AggregatedWeeklyPlan(classKey: $classKey, displayName: $displayName, totalPeriods: $totalScheduledPeriods)';
  }
}
