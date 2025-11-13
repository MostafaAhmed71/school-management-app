import 'dart:async';
import 'package:flutter/material.dart';
import '../models/homework_model.dart';
import '../models/user_model.dart';
import '../services/homework_service.dart';
import '../services/performance_optimization_service.dart';
import '../utils/education_level_filter_helper.dart';
import '../utils/app_logger.dart';

class HomeworkProvider extends ChangeNotifier {
  final HomeworkService _homeworkService = HomeworkService.instance;
  final PerformanceOptimizationService _performanceService =
      PerformanceOptimizationService.instance;

  List<HomeworkModel> _homeworks = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<HomeworkModel>>? _homeworkSubscription;
  bool _disposed = false;

  // Getters
  List<HomeworkModel> get homeworks => _homeworks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Create homework
  Future<bool> createHomework(HomeworkModel homework) async {
    try {
      _setLoading(true);
      _clearError();

      // Check if homework already exists
      final exists = await _homeworkService.homeworkExists(
        teacherId: homework.teacherId,
        educationLevel: homework.educationLevel,
        grade: homework.grade,
        sections: homework.sections,
        subject: homework.subject,
        date: homework.date,
      );

      if (exists) {
        _setError('يوجد واجب مشابه لنفس المادة والفصل في هذا التاريخ');
        return false;
      }

      await _homeworkService.createHomework(homework);

      // Note: Don't manually add to list here as stream subscription will handle it
      // The stream listener will automatically update _homeworks when Firebase notifies of changes

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update homework
  Future<bool> updateHomework(HomeworkModel homework) async {
    try {
      _setLoading(true);
      _clearError();

      if (!homework.canEdit()) {
        _setError('لا يمكن تعديل الواجب إلا في نفس اليوم');
        return false;
      }

      // Check if homework already exists (excluding current one)
      final exists = await _homeworkService.homeworkExists(
        teacherId: homework.teacherId,
        educationLevel: homework.educationLevel,
        grade: homework.grade,
        sections: homework.sections,
        subject: homework.subject,
        date: homework.date,
        excludeId: homework.id,
      );

      if (exists) {
        _setError('يوجد واجب مشابه لنفس المادة والفصل في هذا التاريخ');
        return false;
      }

      await _homeworkService.updateHomework(homework);

      // Note: Don't manually update local list here as stream subscription will handle it
      // The stream listener will automatically update _homeworks when Firebase notifies of changes

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete homework
  Future<bool> deleteHomework(String homeworkId) async {
    try {
      _setLoading(true);
      _clearError();

      await _homeworkService.deleteHomework(homeworkId);

      // Note: Don't manually remove from local list here as stream subscription will handle it
      // The stream listener will automatically update _homeworks when Firebase notifies of changes

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load teacher's homeworks
  void loadTeacherHomeworks(String teacherId) {
    // Cancel any existing subscription to prevent duplicates
    _homeworkSubscription?.cancel();

    _homeworkSubscription =
        _performanceService.getTeacherHomeworksOptimized(teacherId).listen(
      (homeworks) {
        if (!_disposed) {
          _homeworks = homeworks;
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

  // Load homeworks by education level
  void loadHomeworksByEducationLevel(EducationLevel educationLevel,
      {UserModel? currentUser}) {
    // Cancel any existing subscription to prevent duplicates
    _homeworkSubscription?.cancel();

    _homeworkSubscription = _performanceService
        .getEducationLevelHomeworksOptimized(educationLevel)
        .listen(
      (homeworks) {
        if (!_disposed) {
          // Apply additional client-side filtering for safety
          final filteredHomeworks =
              EducationLevelFilterHelper.filterHomeworkByUserLevel(
            homeworks,
            currentUser,
          );

          _homeworks = filteredHomeworks;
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

  // Load all homeworks (with role-based filtering)
  void loadAllHomeworks({UserModel? currentUser}) {
    // Cancel any existing subscription to prevent duplicates
    _homeworkSubscription?.cancel();

    _homeworkSubscription = _homeworkService.getAllHomeworks().listen(
      (homeworks) {
        if (!_disposed) {
          // Apply filtering based on user role
          List<HomeworkModel> filteredHomeworks = homeworks;

          if (currentUser?.role == UserRole.deputy &&
              currentUser?.educationLevel != null) {
            // Deputies should only see their education level content
            filteredHomeworks =
                EducationLevelFilterHelper.filterHomeworkByUserLevel(
              homeworks,
              currentUser,
            );
          }

          _homeworks = filteredHomeworks;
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

  // Get homeworks by date range
  Future<List<HomeworkModel>> getHomeworksByDateRange({
    required String teacherId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      return await _homeworkService.getHomeworksByDateRange(
        teacherId: teacherId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Get homeworks for export
  Future<List<HomeworkModel>> getHomeworksForExport({
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    DateTime? date,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      return await _homeworkService.getHomeworksForExport(
        educationLevel: educationLevel,
        grade: grade,
        section: section,
        date: date,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Group homeworks for template export
  Map<String, List<HomeworkModel>> groupHomeworksForTemplate(
    List<HomeworkModel> homeworks,
  ) {
    return _homeworkService.groupHomeworksForTemplate(homeworks);
  }

  // Filter homeworks by date
  List<HomeworkModel> filterHomeworksByDate(DateTime date) {
    final targetDate = DateTime(date.year, date.month, date.day);
    return _homeworks.where((homework) {
      final homeworkDate = DateTime(
        homework.date.year,
        homework.date.month,
        homework.date.day,
      );
      return homeworkDate.isAtSameMomentAs(targetDate);
    }).toList();
  }

  // Filter homeworks by grade and section
  List<HomeworkModel> filterHomeworksByGradeAndSection({
    int? grade,
    String? section,
  }) {
    return _homeworks.where((homework) {
      final bool matchesGrade = grade == null || homework.grade == grade;
      final bool matchesSection =
          section == null || homework.sections.contains(section);
      return matchesGrade && matchesSection;
    }).toList();
  }

  // Get homework statistics
  Map<String, int> getHomeworkStatistics() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday % 7));
    final monthStart = DateTime(now.year, now.month, 1);

    int todayCount = 0;
    int weekCount = 0;
    int monthCount = 0;

    for (final homework in _homeworks) {
      final homeworkDate = DateTime(
        homework.date.year,
        homework.date.month,
        homework.date.day,
      );

      if (homeworkDate.isAtSameMomentAs(today)) {
        todayCount++;
      }

      if (homeworkDate.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          homeworkDate.isBefore(today.add(const Duration(days: 1)))) {
        weekCount++;
      }

      if (homeworkDate.isAfter(monthStart.subtract(const Duration(days: 1))) &&
          homeworkDate.isBefore(today.add(const Duration(days: 1)))) {
        monthCount++;
      }
    }

    final stats = <String, int>{
      'total': todayCount, // Show today's homework count as total
      'today': todayCount,
      'thisWeek': weekCount,
      'thisMonth': monthCount,
    };

    return stats;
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
            '⚠️ HomeworkProvider: Attempted to notify listeners after disposal');
      }
    }
  }

  void clearError() {
    _clearError();
  }

  // Load homeworks from Firestore
  Future<void> loadHomeworks() async {
    try {
      _setLoading(true);
      _clearError();

      // This method is deprecated - use specific load methods instead
      // loadAllHomeworks(), loadTeacherHomeworks(), or loadHomeworksByEducationLevel()

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Filter homeworks based on criteria
  List<HomeworkModel> filterHomeworks({
    required List<HomeworkModel> homeworks,
    EducationLevel? level,
    int? grade,
    String? section,
    DateTime? date,
    String? searchQuery,
  }) {
    var filtered = homeworks;

    if (level != null) {
      filtered = filtered.where((h) => h.educationLevel == level).toList();
    }

    if (grade != null) {
      filtered = filtered.where((h) => h.grade == grade).toList();
    }

    if (section != null) {
      filtered = filtered.where((h) => h.sections.contains(section)).toList();
    }

    if (date != null) {
      filtered = filtered
          .where((h) =>
              h.date.year == date.year &&
              h.date.month == date.month &&
              h.date.day == date.day)
          .toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered
          .where((h) =>
              h.subject.toLowerCase().contains(query) ||
              h.lessonTopic.toLowerCase().contains(query) ||
              h.homeworkText.toLowerCase().contains(query) ||
              h.teacherName.toLowerCase().contains(query))
          .toList();
    }

    return filtered;
  }

  // Search homework with advanced filters
  List<HomeworkModel> searchHomework({
    String? query,
    EducationLevel? educationLevel,
    String? grade,
    String? section,
    String? subject,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    List<HomeworkModel> results = _homeworks;

    // Filter by query
    if (query != null && query.isNotEmpty) {
      final queryLower = query.toLowerCase();
      results = results.where((homework) {
        return homework.lessonTopic.toLowerCase().contains(queryLower) ||
            homework.homeworkText.toLowerCase().contains(queryLower) ||
            homework.subject.toLowerCase().contains(queryLower);
      }).toList();
    }

    // Filter by education level
    if (educationLevel != null) {
      results = results
          .where((homework) => homework.educationLevel == educationLevel)
          .toList();
    }

    // Filter by grade
    if (grade != null) {
      results = results
          .where((homework) => homework.grade.toString() == grade)
          .toList();
    }

    // Filter by section
    if (section != null) {
      results = results
          .where((homework) => homework.sections.contains(section))
          .toList();
    }

    // Filter by subject
    if (subject != null) {
      results =
          results.where((homework) => homework.subject == subject).toList();
    }

    // Filter by date range
    if (startDate != null) {
      results = results
          .where((homework) => homework.date
              .isAfter(startDate.subtract(const Duration(days: 1))))
          .toList();
    }
    if (endDate != null) {
      results = results
          .where((homework) =>
              homework.date.isBefore(endDate.add(const Duration(days: 1))))
          .toList();
    }

    return results;
  }

  @override
  void dispose() {
    _disposed = true;
    _homeworkSubscription?.cancel();
    super.dispose();
  }
}
