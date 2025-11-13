import 'package:flutter/material.dart';
import '../models/parent_communication_model.dart';
import '../services/parent_communication_service.dart';

/// مزود إدارة تقارير التواصل مع أولياء الأمور
class ParentCommunicationProvider with ChangeNotifier {
  final ParentCommunicationService _service = ParentCommunicationService();

  // حالة التحميل
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // رسالة الخطأ
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // قوائم التقارير
  List<ParentCommunicationModel> _teacherCommunications = [];
  List<ParentCommunicationModel> _pendingCommunications = [];
  List<ParentCommunicationModel> _allCommunications = [];

  List<ParentCommunicationModel> get teacherCommunications =>
      _teacherCommunications;
  List<ParentCommunicationModel> get pendingCommunications =>
      _pendingCommunications;
  List<ParentCommunicationModel> get allCommunications => _allCommunications;

  // إحصائيات
  Map<String, int> _stats = {};
  Map<String, int> get stats => _stats;

  // التقرير المحدد حالياً
  ParentCommunicationModel? _selectedCommunication;
  ParentCommunicationModel? get selectedCommunication => _selectedCommunication;

  /// تعيين حالة التحميل
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// تعيين رسالة الخطأ
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// إنشاء تقرير تواصل جديد
  Future<String?> createCommunication(
      ParentCommunicationModel communication) async {
    try {
      _setLoading(true);
      _setError(null);

      final id = await _service.createCommunication(communication);

      // إضافة التقرير للقائمة المحلية
      final newCommunication = communication.copyWith(id: id);
      _teacherCommunications.insert(0, newCommunication);

      notifyListeners();
      return id;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// تحديث تقرير التواصل
  Future<bool> updateCommunication(
      ParentCommunicationModel communication) async {
    try {
      _setLoading(true);
      _setError(null);

      await _service.updateCommunication(communication);

      // تحديث التقرير في القائمة المحلية
      final index =
          _teacherCommunications.indexWhere((c) => c.id == communication.id);
      if (index != -1) {
        _teacherCommunications[index] = communication;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// حذف تقرير التواصل
  Future<bool> deleteCommunication(String communicationId) async {
    try {
      _setLoading(true);
      _setError(null);

      await _service.deleteCommunication(communicationId);

      // حذف التقرير من القائمة المحلية
      _teacherCommunications.removeWhere((c) => c.id == communicationId);
      _pendingCommunications.removeWhere((c) => c.id == communicationId);
      _allCommunications.removeWhere((c) => c.id == communicationId);

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// جلب تقارير التواصل للمعلم
  void loadTeacherCommunications(String teacherId) {
    _service.getTeacherCommunications(teacherId).listen(
      (communications) {
        _teacherCommunications = communications;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  /// جلب التقارير المعلقة للمراجعة
  void loadPendingCommunications() {
    _service.getPendingCommunications().listen(
      (communications) {
        _pendingCommunications = communications;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  /// جلب جميع التقارير
  void loadAllCommunications() {
    _service.getAllCommunications().listen(
      (communications) {
        _allCommunications = communications;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  /// اعتماد تقرير التواصل
  Future<bool> approveCommunication(
    String communicationId,
    String approvedBy,
    String approvedByName,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      await _service.approveCommunication(
          communicationId, approvedBy, approvedByName);

      // تحديث حالة التقرير في القوائم المحلية
      _updateCommunicationStatus(communicationId, CommunicationStatus.approved);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// رفض تقرير التواصل
  Future<bool> rejectCommunication(
    String communicationId,
    String rejectionReason,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      await _service.rejectCommunication(communicationId, rejectionReason);

      // تحديث حالة التقرير في القوائم المحلية
      _updateCommunicationStatus(communicationId, CommunicationStatus.rejected);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// تحديث حالة التقرير إلى "تم الإرسال"
  Future<bool> markAsSent(String communicationId) async {
    try {
      _setLoading(true);
      _setError(null);

      await _service.markAsSent(communicationId);

      // تحديث حالة التقرير في القوائم المحلية
      _updateCommunicationStatus(communicationId, CommunicationStatus.sent);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// تحديث حالة التقرير في القوائم المحلية
  void _updateCommunicationStatus(
      String communicationId, CommunicationStatus newStatus) {
    // تحديث في قائمة المعلم
    final teacherIndex =
        _teacherCommunications.indexWhere((c) => c.id == communicationId);
    if (teacherIndex != -1) {
      _teacherCommunications[teacherIndex] =
          _teacherCommunications[teacherIndex]
              .copyWith(status: newStatus, updatedAt: DateTime.now());
    }

    // تحديث في قائمة المعلقة
    final pendingIndex =
        _pendingCommunications.indexWhere((c) => c.id == communicationId);
    if (pendingIndex != -1) {
      _pendingCommunications[pendingIndex] =
          _pendingCommunications[pendingIndex]
              .copyWith(status: newStatus, updatedAt: DateTime.now());
    }

    // تحديث في قائمة الكل
    final allIndex =
        _allCommunications.indexWhere((c) => c.id == communicationId);
    if (allIndex != -1) {
      _allCommunications[allIndex] = _allCommunications[allIndex]
          .copyWith(status: newStatus, updatedAt: DateTime.now());
    }

    notifyListeners();
  }

  /// البحث في التقارير
  Future<List<ParentCommunicationModel>> searchCommunications({
    String? studentName,
    String? teacherName,
    CommunicationStatus? status,
    CommunicationReason? reason,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final results = await _service.searchCommunications(
        studentName: studentName,
        teacherName: teacherName,
        status: status,
        reason: reason,
        startDate: startDate,
        endDate: endDate,
      );

      return results;
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /// جلب الإحصائيات
  Future<void> loadStats() async {
    try {
      _setLoading(true);
      _setError(null);

      _stats = await _service.getCommunicationStats();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// تعيين التقرير المحدد
  void setSelectedCommunication(ParentCommunicationModel? communication) {
    _selectedCommunication = communication;
    notifyListeners();
  }

  /// مسح رسالة الخطأ
  void clearError() {
    _setError(null);
  }

  /// إعادة تعيين المزود
  void reset() {
    _teacherCommunications.clear();
    _pendingCommunications.clear();
    _allCommunications.clear();
    _stats.clear();
    _selectedCommunication = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
