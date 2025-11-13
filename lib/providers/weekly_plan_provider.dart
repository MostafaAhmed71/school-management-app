import 'dart:async';
import 'package:flutter/material.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import '../services/weekly_plan_service.dart';
import '../utils/education_level_filter_helper.dart';
import '../utils/app_logger.dart';

class WeeklyPlanProvider extends ChangeNotifier {
  final WeeklyPlanService _weeklyPlanService = WeeklyPlanService.instance;

  List<WeeklyPlanModel> _weeklyPlans = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _dataSubscription;
  bool _disposed = false;

  // Getters
  List<WeeklyPlanModel> get weeklyPlans => _weeklyPlans;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Check for conflicts before creating
  Future<ConflictCheckResult> checkForConflicts(WeeklyPlanModel plan) async {
    try {
      return await _weeklyPlanService.checkForConflictsDetailed(plan);
    } catch (e) {
      _setError(e.toString());
      return ConflictCheckResult(hasConflicts: false, conflicts: []);
    }
  }

  // Create weekly plan
  Future<bool> createWeeklyPlan(WeeklyPlanModel plan,
      {bool replaceConflicts = false}) async {
    try {
      _setLoading(true);
      _clearError();

      final planId = await _weeklyPlanService.createWeeklyPlan(plan,
          replaceConflicts: replaceConflicts);

      // Add to local list with the new ID
      final newPlan = WeeklyPlanModel(
        id: planId,
        teacherId: plan.teacherId,
        teacherName: plan.teacherName,
        educationLevel: plan.educationLevel,
        grade: plan.grade,
        section: plan.section,
        weekNumber: plan.weekNumber,
        entries: plan.entries,
        createdAt: plan.createdAt,
        updatedAt: plan.updatedAt,
      );
      _weeklyPlans.insert(0, newPlan);
      notifyListeners();

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update weekly plan
  Future<bool> updateWeeklyPlan(WeeklyPlanModel plan) async {
    try {
      _setLoading(true);
      _clearError();

      await _weeklyPlanService.updateWeeklyPlan(plan);

      // Update local list
      final index = _weeklyPlans.indexWhere((p) => p.id == plan.id);
      if (index != -1) {
        _weeklyPlans[index] = plan;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete weekly plan
  Future<bool> deleteWeeklyPlan(String planId) async {
    try {
      _setLoading(true);
      _clearError();

      await _weeklyPlanService.deleteWeeklyPlan(planId);

      // Remove from local list
      _weeklyPlans.removeWhere((p) => p.id == planId);
      notifyListeners();

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load teacher's weekly plans
  void loadTeacherWeeklyPlans(String teacherId) {
    _dataSubscription?.cancel();
    _dataSubscription =
        _weeklyPlanService.getTeacherWeeklyPlans(teacherId).listen(
      (plans) {
        if (!_disposed) {
          _weeklyPlans = plans;
          _safeNotifyListeners();
        }
      },
      onError: (error) {
        if (!_disposed) {
          _setError(error.toString());
        }
      },
    );
  }

  // Load weekly plans by education level
  void loadWeeklyPlansByEducationLevel(EducationLevel educationLevel,
      {UserModel? currentUser}) {
    _dataSubscription?.cancel();
    _dataSubscription = _weeklyPlanService
        .getWeeklyPlansByEducationLevel(educationLevel)
        .listen(
      (plans) {
        if (!_disposed) {
          // Apply additional client-side filtering for safety
          final filteredPlans =
              EducationLevelFilterHelper.filterWeeklyPlansByUserLevel(
            plans,
            currentUser,
          );

          _weeklyPlans = filteredPlans;
          _safeNotifyListeners();
        }
      },
      onError: (error) {
        if (!_disposed) {
          _setError(error.toString());
        }
      },
    );
  }

  // Load all weekly plans (with role-based filtering)
  void loadAllWeeklyPlans({UserModel? currentUser}) {
    _dataSubscription?.cancel();
    _dataSubscription = _weeklyPlanService.getAllWeeklyPlans().listen(
      (plans) {
        if (!_disposed) {
          // Apply filtering based on user role
          List<WeeklyPlanModel> filteredPlans = plans;

          if (currentUser?.role == UserRole.deputy &&
              currentUser?.educationLevel != null) {
            // Deputies should only see their education level content
            filteredPlans =
                EducationLevelFilterHelper.filterWeeklyPlansByUserLevel(
              plans,
              currentUser,
            );
          }

          _weeklyPlans = filteredPlans;
          _safeNotifyListeners();
        }
      },
      onError: (error) {
        if (!_disposed) {
          _setError(error.toString());
        }
      },
    );
  }

  // Get weekly plans for export
  Future<List<WeeklyPlanModel>> getWeeklyPlansForExport({
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    int? weekNumber,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      return await _weeklyPlanService.getWeeklyPlansForExport(
        educationLevel: educationLevel,
        grade: grade,
        section: section,
        weekNumber: weekNumber,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Get available periods
  Future<List<int>> getAvailablePeriods({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    required int weekNumber,
    required WeekDay day,
    String? excludeId,
  }) async {
    try {
      return await _weeklyPlanService.getAvailablePeriods(
        educationLevel: educationLevel,
        grade: grade,
        section: section,
        weekNumber: weekNumber,
        day: day,
        excludeId: excludeId,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get weekly plan summary
  Map<String, Map<int, WeeklyPlanEntry>> getWeeklyPlanSummary(
    WeeklyPlanModel plan,
  ) {
    return _weeklyPlanService.getWeeklyPlanSummary(plan);
  }

  // Filter plans by week number
  List<WeeklyPlanModel> filterPlansByWeek(int weekNumber) {
    return _weeklyPlans.where((plan) => plan.weekNumber == weekNumber).toList();
  }

  // Filter plans by grade and section
  List<WeeklyPlanModel> filterPlansByGradeAndSection({
    int? grade,
    String? section,
  }) {
    return _weeklyPlans.where((plan) {
      final bool matchesGrade = grade == null || plan.grade == grade;
      final bool matchesSection = section == null || plan.section == section;
      return matchesGrade && matchesSection;
    }).toList();
  }

  // Get plan by parameters
  WeeklyPlanModel? getPlanByParameters({
    required String teacherId,
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    required int weekNumber,
  }) {
    try {
      return _weeklyPlans.firstWhere((plan) =>
          plan.teacherId == teacherId &&
          plan.educationLevel == educationLevel &&
          plan.grade == grade &&
          plan.section == section &&
          plan.weekNumber == weekNumber);
    } catch (e) {
      return null;
    }
  }

  // Get weekly plan statistics
  Map<String, int> getWeeklyPlanStatistics() {
    final stats = <String, int>{
      'total': _weeklyPlans.length,
      'middle': 0,
      'high': 0,
    };

    for (final plan in _weeklyPlans) {
      switch (plan.educationLevel) {
        case EducationLevel.middle:
          stats['middle'] = stats['middle']! + 1;
          break;
        case EducationLevel.high:
          stats['high'] = stats['high']! + 1;
          break;
      }
    }

    return stats;
  }

  // Get weeks coverage for teacher
  Map<int, bool> getWeeksCoverage(String teacherId) {
    final coverage = <int, bool>{};

    // Initialize all weeks as not covered
    for (int i = 1; i <= 16; i++) {
      coverage[i] = false;
    }

    // Mark covered weeks
    for (final plan in _weeklyPlans) {
      if (plan.teacherId == teacherId) {
        coverage[plan.weekNumber] = true;
      }
    }

    return coverage;
  }

  // Validate weekly plan entries
  List<String> validateWeeklyPlan(WeeklyPlanModel plan) {
    final errors = <String>[];

    if (plan.entries.isEmpty) {
      errors.add('يجب إضافة حصة واحدة على الأقل');
      return errors;
    }

    // Check for duplicate periods in same day
    final dayPeriods = <String, Set<int>>{};

    for (final entry in plan.entries) {
      final dayKey = entry.day.toString();

      if (!dayPeriods.containsKey(dayKey)) {
        dayPeriods[dayKey] = <int>{};
      }

      if (dayPeriods[dayKey]!.contains(entry.period)) {
        errors.add('تكرار في الحصة ${entry.period} يوم ${entry.dayArabic}');
      } else {
        dayPeriods[dayKey]!.add(entry.period);
      }

      // Validate period range
      if (entry.period < 1 || entry.period > 6) {
        errors.add('رقم الحصة يجب أن يكون بين 1 و 6');
      }

      // Validate required fields
      if (entry.subject.trim().isEmpty) {
        errors.add(
            'يجب تحديد المادة للحصة ${entry.period} يوم ${entry.dayArabic}');
      }

      if (entry.lessonTopic.trim().isEmpty) {
        errors.add(
            'يجب تحديد موضوع الدرس للحصة ${entry.period} يوم ${entry.dayArabic}');
      }
    }

    return errors;
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (!_disposed) {
      _isLoading = loading;
      _safeNotifyListeners();
    }
  }

  void _setError(String error) {
    if (!_disposed) {
      _errorMessage = error;
      _safeNotifyListeners();
    }
  }

  void _clearError() {
    if (!_disposed) {
      _errorMessage = null;
      _safeNotifyListeners();
    }
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      try {
        notifyListeners();
      } catch (e) {
        // Widget is disposed, ignore the error
        AppLogger.debug(
            '⚠️ WeeklyPlanProvider: Attempted to notify listeners after disposal');
      }
    }
  }

  void clearError() {
    _clearError();
  }

  // Load weekly plans from Firestore
  Future<void> loadWeeklyPlans() async {
    try {
      _setLoading(true);
      _clearError();

      // Load all plans - this will be implemented based on user role
      _weeklyPlans = [];

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Filter weekly plans based on criteria
  List<WeeklyPlanModel> filterWeeklyPlans({
    required List<WeeklyPlanModel> plans,
    EducationLevel? level,
    int? grade,
    String? section,
    int? weekNumber,
    String? searchQuery,
  }) {
    var filtered = plans;

    if (level != null) {
      filtered = filtered.where((p) => p.educationLevel == level).toList();
    }

    if (grade != null) {
      filtered = filtered.where((p) => p.grade == grade).toList();
    }

    if (section != null) {
      filtered = filtered.where((p) => p.section == section).toList();
    }

    if (weekNumber != null) {
      filtered = filtered.where((p) => p.weekNumber == weekNumber).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered
          .where((p) =>
              p.teacherName.toLowerCase().contains(query) ||
              p.entries.any((entry) =>
                  entry.subject.toLowerCase().contains(query) ||
                  entry.lessonTopic.toLowerCase().contains(query)))
          .toList();
    }

    return filtered;
  }

  // Search weekly plans with advanced filters
  List<WeeklyPlanModel> searchWeeklyPlans({
    String? query,
    EducationLevel? educationLevel,
    String? grade,
    String? section,
    String? subject,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    List<WeeklyPlanModel> results = _weeklyPlans;

    // Filter by query
    if (query != null && query.isNotEmpty) {
      final queryLower = query.toLowerCase();
      results = results.where((plan) {
        return plan.grade.toString().contains(queryLower) ||
            plan.section.toLowerCase().contains(queryLower) ||
            plan.entries.any((entry) =>
                entry.subject.toLowerCase().contains(queryLower) ||
                entry.lessonTopic.toLowerCase().contains(queryLower));
      }).toList();
    }

    // Filter by education level
    if (educationLevel != null) {
      results = results
          .where((plan) => plan.educationLevel == educationLevel)
          .toList();
    }

    // Filter by grade
    if (grade != null) {
      results =
          results.where((plan) => plan.grade.toString() == grade).toList();
    }

    // Filter by section
    if (section != null) {
      results = results.where((plan) => plan.section == section).toList();
    }

    // Filter by subject
    if (subject != null) {
      results = results
          .where(
              (plan) => plan.entries.any((entry) => entry.subject == subject))
          .toList();
    }

    // Filter by date range (using createdAt since weekStartDate doesn't exist)
    if (startDate != null) {
      results = results
          .where((plan) => plan.createdAt
              .isAfter(startDate.subtract(const Duration(days: 1))))
          .toList();
    }
    if (endDate != null) {
      results = results
          .where((plan) =>
              plan.createdAt.isBefore(endDate.add(const Duration(days: 1))))
          .toList();
    }

    return results;
  }

  // تشخيص الخطط الأسبوعية
  Future<void> diagnoseWeeklyPlans() async {
    try {
      await _weeklyPlanService.diagnoseWeeklyPlans();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _dataSubscription?.cancel();
    super.dispose();
  }
}
