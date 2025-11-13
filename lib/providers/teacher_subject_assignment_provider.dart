import 'package:flutter/material.dart';
import '../models/teacher_subject_assignment_model.dart';
import '../models/user_model.dart';
import '../services/teacher_subject_assignment_service.dart';
import '../utils/app_logger.dart';

class TeacherSubjectAssignmentProvider extends ChangeNotifier {
  final TeacherSubjectAssignmentService _service =
      TeacherSubjectAssignmentService.instance;

  List<TeacherSubjectAssignmentModel> _assignments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TeacherSubjectAssignmentModel> get assignments => _assignments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// تحميل جميع الإسنادات
  Future<void> loadAssignments({bool forceRefresh = false}) async {
    _setLoading(true);
    _clearError();

    try {
      _assignments =
          await _service.getAllAssignments(forceRefresh: forceRefresh);
      AppLogger.info('تم تحميل ${_assignments.length} إسناد مواد');
      notifyListeners();
    } catch (e) {
      _setError('خطأ في تحميل إسنادات المواد: $e');
      AppLogger.error('خطأ في تحميل إسنادات المواد: $e');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// إسناد مواد للمعلم
  Future<bool> assignSubjectsToTeacher({
    required String teacherId,
    required String teacherName,
    required List<String> subjects,
    required EducationLevel educationLevel,
    required Map<int, List<String>> gradesWithSections,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _service.assignSubjectsToTeacher(
        teacherId: teacherId,
        teacherName: teacherName,
        subjects: subjects,
        educationLevel: educationLevel,
        gradesWithSections: gradesWithSections,
      );

      if (success) {
        await loadAssignments();
        return true;
      } else {
        _setError('فشل في إسناد المواد');
        return false;
      }
    } catch (e) {
      _setError('خطأ في إسناد المواد: $e');
      AppLogger.error('خطأ في إسناد المواد: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// الحصول على المعلمين الذين يدرسون مادة معينة
  Future<List<TeacherSubjectAssignmentModel>> getTeachersBySubject(
      String subject) async {
    try {
      return await _service.getTeachersBySubject(subject);
    } catch (e) {
      AppLogger.error('خطأ في جلب المعلمين للمادة: $e');
      return [];
    }
  }

  /// الحصول على المعلمين الذين يدرسون أي من المواد المحددة
  Future<List<TeacherSubjectAssignmentModel>> getTeachersBySubjects(
    List<String> subjects, {
    EducationLevel? educationLevel,
    int? grade,
    String? section,
  }) async {
    try {
      return await _service.getTeachersBySubjects(
        subjects,
        educationLevel: educationLevel,
        grade: grade,
        section: section,
      );
    } catch (e) {
      AppLogger.error('خطأ في جلب المعلمين للمواد: $e');
      return [];
    }
  }

  /// حذف إسناد
  Future<bool> deleteAssignment(String assignmentId) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _service.deleteAssignment(assignmentId);
      if (success) {
        await loadAssignments();
        return true;
      } else {
        _setError('فشل في حذف الإسناد');
        return false;
      }
    } catch (e) {
      _setError('خطأ في حذف الإسناد: $e');
      AppLogger.error('خطأ في حذف الإسناد: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
