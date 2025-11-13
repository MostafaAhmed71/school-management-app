import 'package:flutter/material.dart';
import '../models/student_observation_report_model.dart';
import '../models/user_model.dart';
import '../services/student_observation_report_service.dart';
import '../utils/app_logger.dart';

class StudentObservationReportProvider extends ChangeNotifier {
  final StudentObservationReportService _service =
      StudentObservationReportService.instance;

  // حالة التحميل
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;

  // البيانات
  List<StudentObservationReportModel> _reports = [];
  List<StudentObservationReportModel> _pendingReports = [];
  StudentObservationReportModel? _selectedReport;
  Map<String, int> _statistics = {};

  // رسائل الخطأ
  String? _errorMessage;
  String? _successMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  List<StudentObservationReportModel> get reports => _reports;
  List<StudentObservationReportModel> get pendingReports => _pendingReports;
  StudentObservationReportModel? get selectedReport => _selectedReport;
  Map<String, int> get statistics => _statistics;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // تصفية التقارير
  List<StudentObservationReportModel> get completedReports => _reports
      .where((report) => report.status == ReportStatus.completed)
      .toList();

  List<StudentObservationReportModel> get pendingReportsOnly => _reports
      .where((report) => report.status == ReportStatus.pending)
      .toList();

  /// إنشاء تقرير جديد (الطريقة الحالية - بناءً على المواد والصف والفصل)
  Future<bool> createReport({
    required String studentName,
    required String requestedBy,
    required String requestedByName,
    required List<String> subjects,
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    String? parentPhone,
    String? parentName,
  }) async {
    _setCreating(true);
    _clearMessages();

    try {
      AppLogger.info('إنشاء تقرير ملاحظات جديد للطالب: $studentName');

      final reportId = await _service.createReport(
        studentName: studentName,
        requestedBy: requestedBy,
        requestedByName: requestedByName,
        subjects: subjects,
        educationLevel: educationLevel,
        grade: grade,
        section: section,
        parentPhone: parentPhone,
        parentName: parentName,
      );

      if (reportId != null) {
        _setSuccessMessage('تم إنشاء التقرير بنجاح');
        // إعادة تحميل التقارير
        await loadReportsForPrincipal(requestedBy);
        return true;
      } else {
        _setErrorMessage('فشل في إنشاء التقرير');
        return false;
      }
    } catch (e) {
      AppLogger.error('خطأ في إنشاء التقرير: $e');
      _setErrorMessage('حدث خطأ أثناء إنشاء التقرير');
      return false;
    } finally {
      _setCreating(false);
    }
  }

  /// إنشاء تقرير جديد (الطريقة الجديدة - بناءً على اختيار المعلمين)
  Future<bool> createReportByTeachers({
    required String studentName,
    required String requestedBy,
    required String requestedByName,
    required List<String> selectedTeacherIds,
    Map<String, List<String>>? selectedSubjectsByTeacher,
    int? grade,
    String? section,
    EducationLevel? educationLevel,
    String? parentPhone,
    String? parentName,
  }) async {
    _setCreating(true);
    _clearMessages();

    try {
      AppLogger.info(
          'إنشاء تقرير ملاحظات جديد للطالب: $studentName (طريقة اختيار المعلمين)');

      final reportId = await _service.createReport(
        studentName: studentName,
        requestedBy: requestedBy,
        requestedByName: requestedByName,
        selectedTeacherIds: selectedTeacherIds,
        selectedSubjectsByTeacher: selectedSubjectsByTeacher,
        grade: grade,
        section: section,
        educationLevel: educationLevel,
        parentPhone: parentPhone,
        parentName: parentName,
      );

      if (reportId != null) {
        _setSuccessMessage('تم إنشاء التقرير بنجاح');
        AppLogger.success('تم إنشاء التقرير بنجاح: $reportId');
        return true;
      } else {
        _setErrorMessage('فشل في إنشاء التقرير');
        AppLogger.error('فشل في إنشاء التقرير');
        return false;
      }
    } catch (e) {
      _setErrorMessage('خطأ في إنشاء التقرير: $e');
      AppLogger.error('خطأ في إنشاء التقرير: $e');
      return false;
    } finally {
      _setCreating(false);
    }
  }

  /// تحديث ملاحظات المعلم لمادة معينة
  Future<bool> updateTeacherObservation({
    required String reportId,
    required String teacherId,
    required String observations,
    String? subject, // المادة المراد تحديث ملاحظاتها
  }) async {
    _setUpdating(true);
    _clearMessages();

    try {
      AppLogger.info('تحديث ملاحظات المعلم: $teacherId للمادة: $subject');

      final success = await _service.updateTeacherObservation(
        reportId: reportId,
        teacherId: teacherId,
        observations: observations,
        subject: subject,
      );

      if (success) {
        _setSuccessMessage('تم حفظ الملاحظات بنجاح');
        // إعادة تحميل التقرير المحدد
        await loadReport(reportId);
        return true;
      } else {
        _setErrorMessage('فشل في حفظ الملاحظات');
        return false;
      }
    } catch (e) {
      AppLogger.error('خطأ في تحديث الملاحظات: $e');
      _setErrorMessage('حدث خطأ أثناء حفظ الملاحظات');
      return false;
    } finally {
      _setUpdating(false);
    }
  }

  /// تحميل التقارير للمدير
  Future<void> loadReportsForPrincipal(String principalId) async {
    _setLoading(true);
    _clearMessages();

    try {
      AppLogger.info('تحميل التقارير للمدير: $principalId');

      // الاستماع للتغييرات في الوقت الفعلي
      _service.getReportsForPrincipal(principalId).listen(
        (reports) {
          _reports = reports;
          _setLoading(false);
          notifyListeners();
        },
        onError: (error) {
          AppLogger.error('خطأ في تحميل التقارير: $error');
          _setErrorMessage('فشل في تحميل التقارير');
          _setLoading(false);
        },
      );

      // تحميل الإحصائيات
      await loadStatistics(principalId);
    } catch (e) {
      AppLogger.error('خطأ في تحميل التقارير: $e');
      _setErrorMessage('حدث خطأ أثناء تحميل التقارير');
      _setLoading(false);
    }
  }

  /// تحميل التقارير المعلقة للمعلم
  Future<void> loadPendingReportsForTeacher(String teacherId) async {
    _setLoading(true);
    _clearMessages();

    try {
      AppLogger.info('تحميل التقارير المعلقة للمعلم: $teacherId');

      // الاستماع للتغييرات في الوقت الفعلي
      _service.getPendingReportsForTeacher(teacherId).listen(
        (reports) {
          _pendingReports = reports;
          _setLoading(false);
          notifyListeners();
        },
        onError: (error) {
          AppLogger.error('خطأ في تحميل التقارير المعلقة: $error');
          _setErrorMessage('فشل في تحميل التقارير المعلقة');
          _setLoading(false);
        },
      );
    } catch (e) {
      AppLogger.error('خطأ في تحميل التقارير المعلقة: $e');
      _setErrorMessage('حدث خطأ أثناء تحميل التقارير المعلقة');
      _setLoading(false);
    }
  }

  /// تحميل تقرير محدد
  Future<void> loadReport(String reportId) async {
    try {
      AppLogger.info('تحميل التقرير: $reportId');

      final report = await _service.getReport(reportId);
      if (report != null) {
        _selectedReport = report;
        notifyListeners();
      } else {
        _setErrorMessage('التقرير غير موجود');
      }
    } catch (e) {
      AppLogger.error('خطأ في تحميل التقرير: $e');
      _setErrorMessage('حدث خطأ أثناء تحميل التقرير');
    }
  }

  /// تحميل الإحصائيات
  Future<void> loadStatistics(String principalId) async {
    try {
      AppLogger.info('تحميل إحصائيات التقارير');

      _statistics = await _service.getReportStatistics(principalId);
      notifyListeners();
    } catch (e) {
      AppLogger.error('خطأ في تحميل الإحصائيات: $e');
    }
  }

  /// حذف معلم من التقرير
  Future<bool> removeTeacherFromReport({
    required String reportId,
    required String teacherId,
  }) async {
    _setUpdating(true);
    _clearMessages();

    try {
      AppLogger.info('حذف المعلم: $teacherId من التقرير: $reportId');

      final success = await _service.removeTeacherFromReport(
        reportId: reportId,
        teacherId: teacherId,
      );

      if (success) {
        _setSuccessMessage('تم حذف المعلم من التقرير بنجاح');
        // إعادة تحميل التقرير المحدد
        await loadReport(reportId);
        return true;
      } else {
        _setErrorMessage('فشل في حذف المعلم من التقرير');
        return false;
      }
    } catch (e) {
      AppLogger.error('خطأ في حذف المعلم من التقرير: $e');
      _setErrorMessage('حدث خطأ أثناء حذف المعلم من التقرير');
      return false;
    } finally {
      _setUpdating(false);
    }
  }

  /// حذف تقرير
  Future<bool> deleteReport(String reportId) async {
    _setLoading(true);
    _clearMessages();

    try {
      AppLogger.info('حذف التقرير: $reportId');

      final success = await _service.deleteReport(reportId);
      if (success) {
        _setSuccessMessage('تم حذف التقرير بنجاح');
        // إزالة التقرير من القائمة المحلية
        _reports.removeWhere((report) => report.id == reportId);
        notifyListeners();
        return true;
      } else {
        _setErrorMessage('فشل في حذف التقرير');
        return false;
      }
    } catch (e) {
      AppLogger.error('خطأ في حذف التقرير: $e');
      _setErrorMessage('حدث خطأ أثناء حذف التقرير');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// تعيين التقرير المحدد
  void setSelectedReport(StudentObservationReportModel? report) {
    _selectedReport = report;
    notifyListeners();
  }

  /// مسح الرسائل
  void clearMessages() {
    _clearMessages();
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setCreating(bool creating) {
    _isCreating = creating;
    notifyListeners();
  }

  void _setUpdating(bool updating) {
    _isUpdating = updating;
    notifyListeners();
  }

  void _setErrorMessage(String message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  void _setSuccessMessage(String message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }
}
