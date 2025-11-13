import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/admin_monitoring_model.dart';
import '../models/user_model.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../models/teacher_schedule_model.dart';
import '../services/firebase_service.dart';
import '../services/homework_service.dart';
import '../services/weekly_plan_service.dart';
import '../services/teacher_setup_service.dart';
import '../utils/app_logger.dart';
import '../utils/work_days_helper.dart';

class AdminMonitoringProvider with ChangeNotifier {
  final FirebaseService _firebase = FirebaseService.instance;
  final HomeworkService _homeworkService = HomeworkService.instance;
  final WeeklyPlanService _weeklyPlanService = WeeklyPlanService.instance;
  final TeacherSetupService _teacherSetupService = TeacherSetupService.instance;

  // حالة التحميل
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // البيانات الأساسية
  List<UserModel> _allUsers = [];
  List<HomeworkModel> _allHomeworks = [];
  List<WeeklyPlanModel> _allWeeklyPlans = [];
  List<TeacherScheduleModel> _allTeacherSchedules = [];

  // بيانات المراقبة المعالجة
  List<TeacherMonitoringData> _teachersData = [];
  List<TeacherMonitoringData> get teachersData => _teachersData;

  MonitoringStatistics? _statistics;
  MonitoringStatistics? get statistics => _statistics;

  // الفلتر الحالي
  MonitoringFilter _currentFilter = const MonitoringFilter();
  MonitoringFilter get currentFilter => _currentFilter;

  // البيانات المفلترة
  List<TeacherMonitoringData> _filteredTeachersData = [];
  List<TeacherMonitoringData> get filteredTeachersData => _filteredTeachersData;

  // الاشتراكات
  StreamSubscription<List<UserModel>>? _usersSubscription;
  StreamSubscription<List<HomeworkModel>>? _homeworksSubscription;
  StreamSubscription<List<WeeklyPlanModel>>? _weeklyPlansSubscription;
  StreamSubscription<List<TeacherScheduleModel>>? _teacherSchedulesSubscription;

  bool _disposed = false;

  // اختيار الأسبوع
  int? _selectedWeekNumber;
  int? get selectedWeekNumber => _selectedWeekNumber;

  @override
  void dispose() {
    _disposed = true;
    _usersSubscription?.cancel();
    _homeworksSubscription?.cancel();
    _weeklyPlansSubscription?.cancel();
    _teacherSchedulesSubscription?.cancel();
    super.dispose();
  }

  /// تحميل جميع البيانات
  Future<void> loadMonitoringData() async {
    if (_disposed) return;

    try {
      _setLoading(true);
      _clearError();

      AppLogger.debug('بدء تحميل بيانات المراقبة...');

      // تحميل المستخدمين
      await _loadUsers();

      // تحميل الواجبات والخطط الأسبوعية
      await _loadHomeworksAndWeeklyPlans();

      // تحميل جدولة المعلمين
      await _loadTeacherSchedules();

      AppLogger.debug('تم تحميل بيانات المراقبة بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في تحميل بيانات المراقبة: $e');
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// تحميل المستخدمين
  Future<void> _loadUsers() async {
    _usersSubscription?.cancel();

    _usersSubscription = _firebase.usersCollection
        .where('role', whereIn: ['teacher', 'deputy'])
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList())
        .listen(
          (users) {
            if (!_disposed) {
              _allUsers = users;
              _processMonitoringData();
            }
          },
          onError: (error) {
            if (!_disposed) {
              AppLogger.error('خطأ في تحميل المستخدمين: $error');
              _setError(error.toString());
            }
          },
        );
  }

  /// تحميل الواجبات والخطط الأسبوعية
  Future<void> _loadHomeworksAndWeeklyPlans() async {
    // تحميل الواجبات
    _homeworksSubscription?.cancel();
    _homeworksSubscription = _homeworkService.getAllHomeworks().listen(
      (homeworks) {
        if (!_disposed) {
          _allHomeworks = homeworks;
          _processMonitoringData();
        }
      },
      onError: (error) {
        if (!_disposed) {
          AppLogger.error('خطأ في تحميل الواجبات: $error');
        }
      },
    );

    // تحميل الخطط الأسبوعية
    _weeklyPlansSubscription?.cancel();
    _weeklyPlansSubscription = _weeklyPlanService.getAllWeeklyPlans().listen(
      (weeklyPlans) {
        if (!_disposed) {
          _allWeeklyPlans = weeklyPlans;
          _processMonitoringData();
        }
      },
      onError: (error) {
        if (!_disposed) {
          AppLogger.error('خطأ في تحميل الخطط الأسبوعية: $error');
        }
      },
    );
  }

  /// تحميل جدولة المعلمين
  Future<void> _loadTeacherSchedules() async {
    _teacherSchedulesSubscription?.cancel();

    // جلب جميع جداول المعلمين النشطة
    _teacherSchedulesSubscription = _firebase.firestore
        .collection('teacher_schedules')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TeacherScheduleModel.fromFirestore(doc))
            .toList())
        .listen(
      (schedules) {
        if (!_disposed) {
          _allTeacherSchedules = schedules;
          _processMonitoringData();
        }
      },
      onError: (error) {
        if (!_disposed) {
          AppLogger.error('خطأ في تحميل جدولة المعلمين: $error');
        }
      },
    );
  }

  /// معالجة بيانات المراقبة
  void _processMonitoringData() {
    if (_allUsers.isEmpty) return;

    try {
      AppLogger.debug('معالجة بيانات المراقبة...');

      _teachersData = _allUsers.map((user) {
        // جلب واجبات المعلم
        final teacherHomeworks = _allHomeworks
            .where((h) => h.teacherId == user.id)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        // جلب خطط المعلم الأسبوعية
        final teacherWeeklyPlans = _allWeeklyPlans
            .where((p) => p.teacherId == user.id)
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

        return TeacherMonitoringData.fromUserAndData(
          user: user,
          homeworks: teacherHomeworks,
          weeklyPlans: teacherWeeklyPlans,
        );
      }).toList();

      // حساب الإحصائيات
      _statistics = MonitoringStatistics.fromTeachersData(_teachersData);

      // تطبيق الفلتر
      _applyCurrentFilter();

      AppLogger.debug('تم معالجة بيانات ${_teachersData.length} معلم');

      if (!_disposed) {
        notifyListeners();
      }
    } catch (e) {
      AppLogger.error('خطأ في معالجة بيانات المراقبة: $e');
      _setError(e.toString());
    }
  }

  /// تطبيق الفلتر
  void applyFilter(MonitoringFilter filter) {
    _currentFilter = filter;
    _applyCurrentFilter();
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// تطبيق الفلتر الحالي
  void _applyCurrentFilter() {
    _filteredTeachersData = _currentFilter.apply(_teachersData);
  }

  /// مسح الفلتر
  void clearFilter() {
    _currentFilter = const MonitoringFilter();
    _applyCurrentFilter();
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// البحث السريع
  void quickSearch(String query) {
    final filter = _currentFilter.copyWith(searchQuery: query);
    applyFilter(filter);
  }

  /// فلترة حسب المرحلة التعليمية
  void filterByEducationLevel(EducationLevel? level) {
    final filter = _currentFilter.copyWith(educationLevel: level);
    applyFilter(filter);
  }

  /// فلترة حسب حالة النشاط
  void filterByActivityStatus(TeacherActivityStatus? status) {
    final filter = _currentFilter.copyWith(activityStatus: status);
    applyFilter(filter);
  }

  /// الحصول على المعلمين بدون واجبات
  List<TeacherMonitoringData> get teachersWithoutHomeworks {
    return _teachersData.where((t) => t.totalHomeworks == 0).toList();
  }

  /// الحصول على المعلمين بدون خطط أسبوعية
  List<TeacherMonitoringData> get teachersWithoutWeeklyPlans {
    return _teachersData.where((t) => t.totalWeeklyPlans == 0).toList();
  }

  /// الحصول على المعلمين غير النشطين
  List<TeacherMonitoringData> get inactiveTeachers {
    return _teachersData
        .where((t) => t.activityStatus == TeacherActivityStatus.inactive)
        .toList();
  }

  /// الحصول على المعلمين النشطين
  List<TeacherMonitoringData> get activeTeachers {
    return _teachersData
        .where((t) => t.activityStatus == TeacherActivityStatus.active)
        .toList();
  }

  /// الحصول على بيانات معلم محدد
  TeacherMonitoringData? getTeacherData(String teacherId) {
    try {
      return _teachersData.firstWhere((t) => t.teacherId == teacherId);
    } catch (e) {
      return null;
    }
  }

  /// تحديث البيانات يدوياً
  Future<void> refreshData() async {
    await loadMonitoringData();
  }

  /// إجبار تحديث البيانات فوراً (للاستخدام عند عدم ظهور البيانات الجديدة)
  Future<void> forceRefresh() async {
    // إلغاء جميع الاشتراكات الحالية
    _usersSubscription?.cancel();
    _homeworksSubscription?.cancel();
    _weeklyPlansSubscription?.cancel();
    _teacherSchedulesSubscription?.cancel();

    // مسح البيانات المحلية
    _allUsers.clear();
    _allHomeworks.clear();
    _allWeeklyPlans.clear();
    _teachersData.clear();
    _filteredTeachersData.clear();
    _statistics = null;

    // إعادة تحميل البيانات من الصفر
    await loadMonitoringData();

    AppLogger.debug('تم إجبار تحديث بيانات المراقبة');
  }

  /// تحديد أسبوع معين للمراقبة
  void selectWeek(int? weekNumber) {
    _selectedWeekNumber = weekNumber;
    _processMonitoringData(); // إعادة معالجة البيانات للأسبوع المحدد
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// الحصول على الأسابيع المتاحة للاختيار
  List<int> get availableWeeks => WorkDaysHelper.getAvailableWeeks();

  /// الحصول على عرض الأسبوع المحدد
  String get selectedWeekDisplay {
    if (_selectedWeekNumber == null) {
      return 'الأسبوع الحالي';
    }
    return WorkDaysHelper.formatWeekDisplay(_selectedWeekNumber!);
  }

  /// إعداد حالة التحميل
  void _setLoading(bool loading) {
    _isLoading = loading;
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// إعداد الخطأ
  void _setError(String error) {
    _error = error;
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// مسح الخطأ
  void _clearError() {
    _error = null;
  }

  /// الحصول على إحصائيات سريعة
  Map<String, int> get quickStats {
    if (_statistics == null) return {};

    return {
      'total_teachers': _statistics!.totalTeachers,
      'active_teachers': _statistics!.activeTeachers,
      'teachers_with_homeworks': _statistics!.teachersWithHomeworks,
      'teachers_without_homeworks': _statistics!.teachersWithoutHomeworks,
      'teachers_with_weekly_plans': _statistics!.teachersWithWeeklyPlans,
      'teachers_without_weekly_plans': _statistics!.teachersWithoutWeeklyPlans,
      'total_homeworks': _statistics!.totalHomeworks,
      'homeworks_this_week': _statistics!.homeworksThisWeek,
      'total_weekly_plans': _statistics!.totalWeeklyPlans,
    };
  }

  /// هل البيانات محملة
  bool get hasData {
    return _teachersData.isNotEmpty;
  }

  /// عدد النتائج المفلترة
  int get filteredCount {
    return _filteredTeachersData.length;
  }

  /// عدد النتائج الإجمالي
  int get totalCount {
    return _teachersData.length;
  }

  // ==================== المراقبة اليومية ====================

  /// المعلمون الذين وضعوا واجبات اليوم
  List<TeacherMonitoringData> get teachersWithHomeworkToday {
    return _teachersData.where((t) => t.hasHomeworkToday).toList();
  }

  /// المعلمون الذين لم يضعوا واجبات اليوم
  List<TeacherMonitoringData> get teachersWithoutHomeworkToday {
    return _teachersData
        .where(
            (t) => !t.hasHomeworkToday && t.dailyStatus != DailyStatus.weekend)
        .toList();
  }

  /// المعلمون المتبقون (لديهم وقت لوضع واجبات اليوم)
  List<TeacherMonitoringData> get teachersPendingHomeworkToday {
    return _teachersData
        .where((t) => t.dailyStatus == DailyStatus.pending)
        .toList();
  }

  /// المعلمون الذين فاتهم وضع واجبات اليوم
  List<TeacherMonitoringData> get teachersMissedHomeworkToday {
    return _teachersData
        .where((t) => t.dailyStatus == DailyStatus.missed)
        .toList();
  }

  // ==================== المراقبة الأسبوعية ====================

  /// المعلمون الذين وضعوا خطط هذا الأسبوع
  List<TeacherMonitoringData> get teachersWithWeeklyPlanThisWeek {
    return _teachersData.where((t) => t.hasWeeklyPlanThisWeek).toList();
  }

  /// المعلمون الذين لم يضعوا خطط هذا الأسبوع
  List<TeacherMonitoringData> get teachersWithoutWeeklyPlanThisWeek {
    return _teachersData.where((t) => !t.hasWeeklyPlanThisWeek).toList();
  }

  /// المعلمون المتبقون (لديهم وقت لوضع خطط هذا الأسبوع)
  List<TeacherMonitoringData> get teachersPendingWeeklyPlanThisWeek {
    return _teachersData
        .where((t) => t.weeklyStatus == WeeklyStatus.pending)
        .toList();
  }

  /// المعلمون الذين فاتهم وضع خطط هذا الأسبوع
  List<TeacherMonitoringData> get teachersMissedWeeklyPlanThisWeek {
    return _teachersData
        .where((t) => t.weeklyStatus == WeeklyStatus.missed)
        .toList();
  }

  // ==================== الإحصائيات اليومية والأسبوعية ====================

  /// إحصائيات اليوم الحالي
  Map<String, int> get dailyStats {
    return {
      'total_teachers': _teachersData.length,
      'completed_today': teachersWithHomeworkToday.length,
      'pending_today': teachersPendingHomeworkToday.length,
      'missed_today': teachersMissedHomeworkToday.length,
      'weekend': _teachersData
          .where((t) => t.dailyStatus == DailyStatus.weekend)
          .length,
    };
  }

  /// إحصائيات الأسبوع الحالي
  Map<String, int> get weeklyStats {
    return {
      'total_teachers': _teachersData.length,
      'completed_this_week': teachersWithWeeklyPlanThisWeek.length,
      'pending_this_week': teachersPendingWeeklyPlanThisWeek.length,
      'missed_this_week': teachersMissedWeeklyPlanThisWeek.length,
    };
  }

  /// نسبة الإنجاز اليومية
  double get dailyCompletionRate {
    final workingTeachers =
        _teachersData.where((t) => t.dailyStatus != DailyStatus.weekend).length;
    if (workingTeachers == 0) return 1.0;
    return teachersWithHomeworkToday.length / workingTeachers;
  }

  /// نسبة الإنجاز الأسبوعية
  double get weeklyCompletionRate {
    if (_teachersData.isEmpty) return 0.0;
    return teachersWithWeeklyPlanThisWeek.length / _teachersData.length;
  }

  /// رسالة حالة اليوم
  String get dailyStatusMessage {
    final stats = dailyStats;
    final completed = stats['completed_today'] ?? 0;
    final total = stats['total_teachers'] ?? 0;
    final weekend = stats['weekend'] ?? 0;
    final workingTeachers = total - weekend;

    if (workingTeachers == 0) {
      return 'يوم عطلة - لا يوجد معلمون يعملون اليوم';
    } else if (completed == workingTeachers) {
      return 'ممتاز! جميع المعلمين وضعوا واجبات اليوم';
    } else {
      return '$completed من $workingTeachers معلم وضعوا واجبات اليوم';
    }
  }

  /// رسالة حالة الأسبوع
  String get weeklyStatusMessage {
    final stats = weeklyStats;
    final completed = stats['completed_this_week'] ?? 0;
    final total = stats['total_teachers'] ?? 0;

    if (completed == total) {
      return 'ممتاز! جميع المعلمين وضعوا خطط هذا الأسبوع';
    } else {
      return '$completed من $total معلم وضعوا خطط هذا الأسبوع';
    }
  }

  // ==================== وظائف الأسبوع المحدد ====================

  /// المعلمون الذين وضعوا خطط كاملة في الأسبوع المحدد
  List<TeacherMonitoringData> get teachersWithWeeklyPlanInSelectedWeek {
    if (_selectedWeekNumber == null) {
      return teachersWithWeeklyPlanThisWeek;
    }

    return _teachersData.where((teacher) {
      // البحث عن الخطة للأسبوع المحدد
      final weekPlan = teacher.recentWeeklyPlans
          .where((plan) => plan.weekNumber == _selectedWeekNumber)
          .firstOrNull;

      // التحقق من وجود الخطة واكتمالها
      final teacherSchedules = getTeacherSchedules(teacher.teacherId);
      return weekPlan != null &&
          WorkDaysHelper.isWeeklyPlanComplete(weekPlan,
              teacherSchedules: teacherSchedules);
    }).toList();
  }

  /// المعلمون الذين وضعوا خطط ناقصة في الأسبوع المحدد
  List<TeacherMonitoringData>
      get teachersWithIncompleteWeeklyPlanInSelectedWeek {
    if (_selectedWeekNumber == null) {
      return teachersWithIncompleteWeeklyPlanThisWeek;
    }

    return _teachersData.where((teacher) {
      // البحث عن الخطة للأسبوع المحدد
      final weekPlan = teacher.recentWeeklyPlans
          .where((plan) => plan.weekNumber == _selectedWeekNumber)
          .firstOrNull;

      // التحقق من وجود الخطة لكنها غير مكتملة
      final teacherSchedules = getTeacherSchedules(teacher.teacherId);
      return weekPlan != null &&
          !WorkDaysHelper.isWeeklyPlanComplete(weekPlan,
              teacherSchedules: teacherSchedules);
    }).toList();
  }

  /// المعلمون الذين وضعوا خطط ناقصة هذا الأسبوع
  List<TeacherMonitoringData> get teachersWithIncompleteWeeklyPlanThisWeek {
    return _teachersData.where((teacher) {
      // البحث عن الخطة للأسبوع الحالي
      final currentWeek = WorkDaysHelper.getWeekNumber(DateTime.now());
      final weekPlan = teacher.recentWeeklyPlans
          .where((plan) => plan.weekNumber == currentWeek)
          .firstOrNull;

      // التحقق من وجود الخطة لكنها غير مكتملة
      final teacherSchedules = getTeacherSchedules(teacher.teacherId);
      return weekPlan != null &&
          !WorkDaysHelper.isWeeklyPlanComplete(weekPlan,
              teacherSchedules: teacherSchedules);
    }).toList();
  }

  /// المعلمون الذين لم يضعوا خطط في الأسبوع المحدد
  List<TeacherMonitoringData> get teachersWithoutWeeklyPlanInSelectedWeek {
    if (_selectedWeekNumber == null) {
      return teachersWithoutWeeklyPlanThisWeek;
    }

    return _teachersData.where((teacher) {
      final status = WorkDaysHelper.getWeeklyStatusForWeek(
          teacher.recentWeeklyPlans, _selectedWeekNumber!);
      return status == WeeklyStatus.missed;
    }).toList();
  }

  /// المعلمون المتبقون في الأسبوع المحدد
  List<TeacherMonitoringData> get teachersPendingWeeklyPlanInSelectedWeek {
    if (_selectedWeekNumber == null) {
      return teachersPendingWeeklyPlanThisWeek;
    }

    return _teachersData.where((teacher) {
      final status = WorkDaysHelper.getWeeklyStatusForWeek(
          teacher.recentWeeklyPlans, _selectedWeekNumber!);
      return status == WeeklyStatus.pending;
    }).toList();
  }

  /// إحصائيات الأسبوع المحدد
  Map<String, int> get selectedWeekStats {
    if (_selectedWeekNumber == null) {
      return weeklyStats;
    }

    final completed = teachersWithWeeklyPlanInSelectedWeek.length;
    final incomplete = teachersWithIncompleteWeeklyPlanInSelectedWeek.length;
    final pending = teachersPendingWeeklyPlanInSelectedWeek.length;
    final missed = teachersWithoutWeeklyPlanInSelectedWeek.length;
    final total = _teachersData.length;

    return {
      'total_teachers': total,
      'completed_selected_week': completed,
      'incomplete_selected_week': incomplete,
      'pending_selected_week': pending,
      'missed_selected_week': missed,
    };
  }

  /// معدل إنجاز الأسبوع المحدد
  double get selectedWeekCompletionRate {
    final stats = selectedWeekStats;
    final total = stats['total_teachers'] ?? 0;
    final completed = stats['completed_selected_week'] ?? 0;

    if (total == 0) return 0.0;
    return completed / total;
  }

  /// رسالة حالة الأسبوع المحدد
  String get selectedWeekStatusMessage {
    if (_selectedWeekNumber == null) {
      return weeklyStatusMessage;
    }

    final stats = selectedWeekStats;
    final total = stats['total_teachers'] ?? 0;
    final completed = stats['completed_selected_week'] ?? 0;

    if (total == 0) return 'لا يوجد معلمون';

    final rate = (completed / total * 100).round();
    final weekDisplay = WorkDaysHelper.formatWeekDisplay(_selectedWeekNumber!);

    if (rate >= 90) {
      return 'أداء ممتاز في $weekDisplay! $rate% من المعلمين أكملوا خططهم';
    } else if (rate >= 70) {
      return 'أداء جيد في $weekDisplay - $rate% أكملوا خططهم';
    } else if (rate >= 50) {
      return 'أداء متوسط في $weekDisplay - $rate% أكملوا خططهم';
    } else {
      return 'يحتاج تحسين في $weekDisplay - $rate% فقط أكملوا خططهم';
    }
  }

  // ==================== وظائف مساعدة ====================

  /// الحصول على جداول معلم محدد
  List<TeacherScheduleModel> getTeacherSchedules(String teacherId) {
    return _allTeacherSchedules
        .where(
            (schedule) => schedule.teacherId == teacherId && schedule.isActive)
        .toList();
  }
}
