import 'user_model.dart';
import 'homework_model.dart';
import 'weekly_plan_model.dart';
import '../utils/work_days_helper.dart';

/// نموذج بيانات مراقبة المعلم
class TeacherMonitoringData {
  final String teacherId;
  final String teacherName;
  final String email;
  final UserRole role;
  final EducationLevel? educationLevel;
  final List<String> subjects;
  final bool isActive;

  // بيانات الواجبات
  final int totalHomeworks;
  final DateTime? lastHomeworkDate;
  final String? lastHomeworkSubject;
  final List<HomeworkModel> recentHomeworks;

  // بيانات الخطط الأسبوعية
  final int totalWeeklyPlans;
  final DateTime? lastWeeklyPlanDate;
  final int? lastWeekNumber;
  final List<WeeklyPlanModel> recentWeeklyPlans;

  // إحصائيات إضافية
  final int homeworksThisWeek;
  final int homeworksThisMonth;
  final int weeklyPlansThisMonth;
  final bool hasRecentActivity; // نشاط في آخر 7 أيام

  TeacherMonitoringData({
    required this.teacherId,
    required this.teacherName,
    required this.email,
    required this.role,
    this.educationLevel,
    required this.subjects,
    required this.isActive,
    required this.totalHomeworks,
    this.lastHomeworkDate,
    this.lastHomeworkSubject,
    required this.recentHomeworks,
    required this.totalWeeklyPlans,
    this.lastWeeklyPlanDate,
    this.lastWeekNumber,
    required this.recentWeeklyPlans,
    required this.homeworksThisWeek,
    required this.homeworksThisMonth,
    required this.weeklyPlansThisMonth,
    required this.hasRecentActivity,
  });

  /// إنشاء من بيانات المستخدم والواجبات والخطط
  factory TeacherMonitoringData.fromUserAndData({
    required UserModel user,
    required List<HomeworkModel> homeworks,
    required List<WeeklyPlanModel> weeklyPlans,
  }) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final monthAgo = now.subtract(const Duration(days: 30));

    // تصفية الواجبات
    final recentHomeworks = homeworks.take(5).toList();
    final homeworksThisWeek =
        homeworks.where((h) => h.createdAt.isAfter(weekAgo)).length;
    final homeworksThisMonth =
        homeworks.where((h) => h.createdAt.isAfter(monthAgo)).length;

    // تصفية الخطط الأسبوعية
    final recentWeeklyPlans = weeklyPlans.take(5).toList();
    final weeklyPlansThisMonth =
        weeklyPlans.where((p) => p.createdAt.isAfter(monthAgo)).length;

    // تحديد النشاط الحديث
    final hasRecentActivity = homeworksThisWeek > 0 ||
        weeklyPlans.any((p) => p.updatedAt.isAfter(weekAgo));

    return TeacherMonitoringData(
      teacherId: user.id,
      teacherName: user.name,
      email: user.email,
      role: user.role,
      educationLevel: user.educationLevel,
      subjects: user.subjects,
      isActive: user.isActive,
      totalHomeworks: homeworks.length,
      lastHomeworkDate: homeworks.isNotEmpty ? homeworks.first.createdAt : null,
      lastHomeworkSubject:
          homeworks.isNotEmpty ? homeworks.first.subject : null,
      recentHomeworks: recentHomeworks,
      totalWeeklyPlans: weeklyPlans.length,
      lastWeeklyPlanDate:
          weeklyPlans.isNotEmpty ? weeklyPlans.first.updatedAt : null,
      lastWeekNumber:
          weeklyPlans.isNotEmpty ? weeklyPlans.first.weekNumber : null,
      recentWeeklyPlans: recentWeeklyPlans,
      homeworksThisWeek: homeworksThisWeek,
      homeworksThisMonth: homeworksThisMonth,
      weeklyPlansThisMonth: weeklyPlansThisMonth,
      hasRecentActivity: hasRecentActivity,
    );
  }

  /// حالة المعلم (نشط، متوسط، غير نشط) مع مراعاة أيام العمل
  TeacherActivityStatus get activityStatus {
    if (!isActive) return TeacherActivityStatus.inactive;
    if (hasRecentActivity && totalHomeworks > 0 && totalWeeklyPlans > 0) {
      return TeacherActivityStatus.active;
    }
    if (totalHomeworks > 0 || totalWeeklyPlans > 0) {
      return TeacherActivityStatus.moderate;
    }
    return TeacherActivityStatus.inactive;
  }

  /// هل المعلم متأخر في الواجبات (مع مراعاة أيام العمل)
  bool get isLateWithHomework {
    return WorkDaysHelper.isLateWithHomework(lastHomeworkDate);
  }

  /// هل المعلم متأخر في الخطط الأسبوعية (مع مراعاة أيام العمل)
  bool get isLateWithWeeklyPlan {
    return WorkDaysHelper.isLateWithWeeklyPlan(lastWeeklyPlanDate);
  }

  /// رسالة حالة التأخير للواجبات
  String get homeworkDelayMessage {
    return WorkDaysHelper.getHomeworkDelayMessage(lastHomeworkDate);
  }

  /// رسالة حالة التأخير للخطط الأسبوعية
  String get weeklyPlanDelayMessage {
    return WorkDaysHelper.getWeeklyPlanDelayMessage(lastWeeklyPlanDate);
  }

  /// هل المعلم يحتاج متابعة عاجلة (متأخر في الواجبات أو الخطط)
  bool get needsUrgentFollowUp {
    return isLateWithHomework || isLateWithWeeklyPlan;
  }

  /// رسالة شاملة عن حالة المعلم
  String get statusMessage {
    if (totalHomeworks == 0 && totalWeeklyPlans == 0) {
      return 'لم يضع أي واجبات أو خطط';
    } else if (isLateWithHomework && isLateWithWeeklyPlan) {
      return 'متأخر في الواجبات والخطط';
    } else if (isLateWithHomework) {
      return 'متأخر في الواجبات';
    } else if (isLateWithWeeklyPlan) {
      return 'متأخر في الخطط الأسبوعية';
    } else {
      return 'محدث';
    }
  }

  // ==================== المراقبة اليومية ====================

  /// هل وضع المعلم واجب اليوم
  bool get hasHomeworkToday {
    if (recentHomeworks.isEmpty) return false;
    return WorkDaysHelper.isHomeworkAddedToday(recentHomeworks.first.createdAt);
  }

  /// الواجبات المضافة اليوم
  List<HomeworkModel> get homeworksAddedToday {
    return WorkDaysHelper.getItemsAddedToday(
      recentHomeworks,
      (homework) => homework.createdAt,
    );
  }

  /// وقت آخر واجب تم إضافته اليوم
  DateTime? get lastHomeworkTimeToday {
    final todayHomeworks = homeworksAddedToday;
    return todayHomeworks.isNotEmpty ? todayHomeworks.first.createdAt : null;
  }

  /// رسالة حالة الواجبات اليومية
  String get dailyHomeworkStatus {
    final isWorkDay = WorkDaysHelper.isWorkDay(DateTime.now());
    return WorkDaysHelper.getDailyStatusMessage(hasHomeworkToday, isWorkDay);
  }

  /// رسالة تفصيلية عن الواجبات اليومية
  String get dailyHomeworkDetails {
    if (!WorkDaysHelper.isWorkDay(DateTime.now())) {
      return 'يوم عطلة - لا يتطلب واجبات';
    }

    if (hasHomeworkToday && lastHomeworkTimeToday != null) {
      final timeStr = WorkDaysHelper.formatTimeArabic(lastHomeworkTimeToday!);
      return 'آخر واجب اليوم: $timeStr';
    } else {
      final remaining = WorkDaysHelper.getTimeRemainingMessage();
      return 'لم يضع واجب اليوم - $remaining';
    }
  }

  // ==================== المراقبة الأسبوعية ====================

  /// هل وضع المعلم خطة هذا الأسبوع
  bool get hasWeeklyPlanThisWeek {
    if (recentWeeklyPlans.isEmpty) return false;
    return WorkDaysHelper.isWeeklyPlanAddedThisWeek(
        recentWeeklyPlans.first.updatedAt);
  }

  /// الخطط المضافة هذا الأسبوع
  List<WeeklyPlanModel> get weeklyPlansAddedThisWeek {
    return WorkDaysHelper.getItemsAddedThisWeek(
      recentWeeklyPlans,
      (plan) => plan.updatedAt,
    );
  }

  /// وقت آخر خطة تم إضافتها هذا الأسبوع
  DateTime? get lastWeeklyPlanTimeThisWeek {
    final thisWeekPlans = weeklyPlansAddedThisWeek;
    return thisWeekPlans.isNotEmpty ? thisWeekPlans.first.updatedAt : null;
  }

  /// رسالة حالة الخطط الأسبوعية
  String get weeklyPlanStatus {
    return WorkDaysHelper.getWeeklyStatusMessage(hasWeeklyPlanThisWeek);
  }

  /// رسالة تفصيلية عن الخطط الأسبوعية
  String get weeklyPlanDetails {
    if (hasWeeklyPlanThisWeek && lastWeeklyPlanTimeThisWeek != null) {
      final timeStr =
          WorkDaysHelper.formatDateTimeArabic(lastWeeklyPlanTimeThisWeek!);
      return 'آخر خطة هذا الأسبوع: $timeStr';
    } else {
      final remaining = WorkDaysHelper.getDaysRemainingInWeekMessage();
      return 'لم يضع خطة هذا الأسبوع - $remaining';
    }
  }

  // ==================== التصنيف الجديد ====================

  /// تصنيف المعلم حسب الحالة اليومية
  DailyStatus get dailyStatus {
    if (!WorkDaysHelper.isWorkDay(DateTime.now())) {
      return DailyStatus.weekend;
    } else if (hasHomeworkToday) {
      return DailyStatus.completed;
    } else {
      final remaining = WorkDaysHelper.getTimeRemainingInWorkDay();
      return remaining.inHours > 0 ? DailyStatus.pending : DailyStatus.missed;
    }
  }

  /// تصنيف المعلم حسب الحالة الأسبوعية
  WeeklyStatus get weeklyStatus {
    if (hasWeeklyPlanThisWeek) {
      return WeeklyStatus.completed;
    } else {
      final remaining = WorkDaysHelper.getDaysRemainingInWeek();
      return remaining > 0 ? WeeklyStatus.pending : WeeklyStatus.missed;
    }
  }

  /// نسبة الإنجاز (من 0 إلى 1)
  double get completionRate {
    final homeworkScore = totalHomeworks > 0 ? 0.5 : 0.0;
    final weeklyPlanScore = totalWeeklyPlans > 0 ? 0.5 : 0.0;
    return homeworkScore + weeklyPlanScore;
  }
}

/// حالة نشاط المعلم
enum TeacherActivityStatus {
  active, // نشط
  moderate, // متوسط
  inactive, // غير نشط
}

/// حالة المعلم اليومية
enum DailyStatus {
  completed, // أكمل واجب اليوم
  pending, // لم يكمل بعد ولكن لديه وقت
  missed, // فات الوقت ولم يكمل
  weekend, // يوم عطلة
}

/// حالة المعلم الأسبوعية
enum WeeklyStatus {
  completed, // أكمل خطة الأسبوع
  pending, // لم يكمل بعد ولكن لديه وقت
  missed, // فات الوقت ولم يكمل
}

/// إحصائيات المراقبة العامة
class MonitoringStatistics {
  final int totalTeachers;
  final int activeTeachers;
  final int inactiveTeachers;

  // إحصائيات الواجبات
  final int totalHomeworks;
  final int homeworksThisWeek;
  final int homeworksThisMonth;
  final int teachersWithHomeworks;
  final int teachersWithoutHomeworks;
  final int teachersWithRecentHomeworks;

  // إحصائيات الخطط الأسبوعية
  final int totalWeeklyPlans;
  final int weeklyPlansThisMonth;
  final int teachersWithWeeklyPlans;
  final int teachersWithoutWeeklyPlans;
  final int teachersWithRecentWeeklyPlans;

  // إحصائيات حسب المرحلة
  final Map<EducationLevel, int> teachersByLevel;
  final Map<EducationLevel, int> homeworksByLevel;
  final Map<EducationLevel, int> weeklyPlansByLevel;

  MonitoringStatistics({
    required this.totalTeachers,
    required this.activeTeachers,
    required this.inactiveTeachers,
    required this.totalHomeworks,
    required this.homeworksThisWeek,
    required this.homeworksThisMonth,
    required this.teachersWithHomeworks,
    required this.teachersWithoutHomeworks,
    required this.teachersWithRecentHomeworks,
    required this.totalWeeklyPlans,
    required this.weeklyPlansThisMonth,
    required this.teachersWithWeeklyPlans,
    required this.teachersWithoutWeeklyPlans,
    required this.teachersWithRecentWeeklyPlans,
    required this.teachersByLevel,
    required this.homeworksByLevel,
    required this.weeklyPlansByLevel,
  });

  /// إنشاء من قائمة بيانات المعلمين
  factory MonitoringStatistics.fromTeachersData(
    List<TeacherMonitoringData> teachersData,
  ) {
    final totalTeachers = teachersData.length;
    final activeTeachers = teachersData
        .where((t) => t.activityStatus == TeacherActivityStatus.active)
        .length;
    final inactiveTeachers = teachersData
        .where((t) => t.activityStatus == TeacherActivityStatus.inactive)
        .length;

    final totalHomeworks = teachersData
        .map((t) => t.totalHomeworks)
        .fold(0, (sum, count) => sum + count);

    final homeworksThisWeek = teachersData
        .map((t) => t.homeworksThisWeek)
        .fold(0, (sum, count) => sum + count);

    final homeworksThisMonth = teachersData
        .map((t) => t.homeworksThisMonth)
        .fold(0, (sum, count) => sum + count);

    final teachersWithHomeworks =
        teachersData.where((t) => t.totalHomeworks > 0).length;

    final teachersWithoutHomeworks = totalTeachers - teachersWithHomeworks;

    final teachersWithRecentHomeworks =
        teachersData.where((t) => t.homeworksThisWeek > 0).length;

    final totalWeeklyPlans = teachersData
        .map((t) => t.totalWeeklyPlans)
        .fold(0, (sum, count) => sum + count);

    final weeklyPlansThisMonth = teachersData
        .map((t) => t.weeklyPlansThisMonth)
        .fold(0, (sum, count) => sum + count);

    final teachersWithWeeklyPlans =
        teachersData.where((t) => t.totalWeeklyPlans > 0).length;

    final teachersWithoutWeeklyPlans = totalTeachers - teachersWithWeeklyPlans;

    final teachersWithRecentWeeklyPlans =
        teachersData.where((t) => t.recentWeeklyPlans.isNotEmpty).length;

    // إحصائيات حسب المرحلة
    final teachersByLevel = <EducationLevel, int>{};
    final homeworksByLevel = <EducationLevel, int>{};
    final weeklyPlansByLevel = <EducationLevel, int>{};

    for (final level in EducationLevel.values) {
      teachersByLevel[level] =
          teachersData.where((t) => t.educationLevel == level).length;

      homeworksByLevel[level] = teachersData
          .where((t) => t.educationLevel == level)
          .map((t) => t.totalHomeworks)
          .fold(0, (sum, count) => sum + count);

      weeklyPlansByLevel[level] = teachersData
          .where((t) => t.educationLevel == level)
          .map((t) => t.totalWeeklyPlans)
          .fold(0, (sum, count) => sum + count);
    }

    return MonitoringStatistics(
      totalTeachers: totalTeachers,
      activeTeachers: activeTeachers,
      inactiveTeachers: inactiveTeachers,
      totalHomeworks: totalHomeworks,
      homeworksThisWeek: homeworksThisWeek,
      homeworksThisMonth: homeworksThisMonth,
      teachersWithHomeworks: teachersWithHomeworks,
      teachersWithoutHomeworks: teachersWithoutHomeworks,
      teachersWithRecentHomeworks: teachersWithRecentHomeworks,
      totalWeeklyPlans: totalWeeklyPlans,
      weeklyPlansThisMonth: weeklyPlansThisMonth,
      teachersWithWeeklyPlans: teachersWithWeeklyPlans,
      teachersWithoutWeeklyPlans: teachersWithoutWeeklyPlans,
      teachersWithRecentWeeklyPlans: teachersWithRecentWeeklyPlans,
      teachersByLevel: teachersByLevel,
      homeworksByLevel: homeworksByLevel,
      weeklyPlansByLevel: weeklyPlansByLevel,
    );
  }

  /// نسبة المعلمين النشطين
  double get activeTeachersPercentage {
    if (totalTeachers == 0) return 0.0;
    return activeTeachers / totalTeachers;
  }

  /// نسبة المعلمين الذين لديهم واجبات
  double get teachersWithHomeworksPercentage {
    if (totalTeachers == 0) return 0.0;
    return teachersWithHomeworks / totalTeachers;
  }

  /// نسبة المعلمين الذين لديهم خطط أسبوعية
  double get teachersWithWeeklyPlansPercentage {
    if (totalTeachers == 0) return 0.0;
    return teachersWithWeeklyPlans / totalTeachers;
  }
}

/// فلتر البحث والتصفية
class MonitoringFilter {
  final String? searchQuery;
  final EducationLevel? educationLevel;
  final TeacherActivityStatus? activityStatus;
  final bool? hasHomeworks;
  final bool? hasWeeklyPlans;
  final bool? hasRecentActivity;
  final UserRole? role;

  const MonitoringFilter({
    this.searchQuery,
    this.educationLevel,
    this.activityStatus,
    this.hasHomeworks,
    this.hasWeeklyPlans,
    this.hasRecentActivity,
    this.role,
  });

  /// تطبيق الفلتر على قائمة المعلمين
  List<TeacherMonitoringData> apply(List<TeacherMonitoringData> teachers) {
    return teachers.where((teacher) {
      // البحث النصي
      if (searchQuery != null && searchQuery!.isNotEmpty) {
        final query = searchQuery!.toLowerCase();
        if (!teacher.teacherName.toLowerCase().contains(query) &&
            !teacher.email.toLowerCase().contains(query)) {
          return false;
        }
      }

      // المرحلة التعليمية
      if (educationLevel != null && teacher.educationLevel != educationLevel) {
        return false;
      }

      // حالة النشاط
      if (activityStatus != null && teacher.activityStatus != activityStatus) {
        return false;
      }

      // وجود واجبات
      if (hasHomeworks != null) {
        if (hasHomeworks! && teacher.totalHomeworks == 0) return false;
        if (!hasHomeworks! && teacher.totalHomeworks > 0) return false;
      }

      // وجود خطط أسبوعية
      if (hasWeeklyPlans != null) {
        if (hasWeeklyPlans! && teacher.totalWeeklyPlans == 0) return false;
        if (!hasWeeklyPlans! && teacher.totalWeeklyPlans > 0) return false;
      }

      // النشاط الحديث
      if (hasRecentActivity != null &&
          teacher.hasRecentActivity != hasRecentActivity) {
        return false;
      }

      // الدور
      if (role != null && teacher.role != role) {
        return false;
      }

      return true;
    }).toList();
  }

  /// نسخ مع تعديل
  MonitoringFilter copyWith({
    String? searchQuery,
    EducationLevel? educationLevel,
    TeacherActivityStatus? activityStatus,
    bool? hasHomeworks,
    bool? hasWeeklyPlans,
    bool? hasRecentActivity,
    UserRole? role,
  }) {
    return MonitoringFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      educationLevel: educationLevel ?? this.educationLevel,
      activityStatus: activityStatus ?? this.activityStatus,
      hasHomeworks: hasHomeworks ?? this.hasHomeworks,
      hasWeeklyPlans: hasWeeklyPlans ?? this.hasWeeklyPlans,
      hasRecentActivity: hasRecentActivity ?? this.hasRecentActivity,
      role: role ?? this.role,
    );
  }

  /// مسح الفلتر
  MonitoringFilter clear() {
    return const MonitoringFilter();
  }

  /// هل الفلتر فارغ
  bool get isEmpty {
    return searchQuery == null &&
        educationLevel == null &&
        activityStatus == null &&
        hasHomeworks == null &&
        hasWeeklyPlans == null &&
        hasRecentActivity == null &&
        role == null;
  }
}
