import 'package:flutter/foundation.dart';
import '../models/parent_observation_request_model.dart';
import '../services/parent_observation_request_service.dart';
import '../utils/app_logger.dart';

class ParentObservationRequestProvider with ChangeNotifier {
  final ParentObservationRequestService _service =
      ParentObservationRequestService.instance;

  List<ParentObservationRequestModel> _allRequests = [];
  List<ParentObservationRequestModel> _pendingRequests = [];
  List<ParentObservationRequestModel> _inProgressRequests = [];
  List<ParentObservationRequestModel> _completedRequests = [];

  bool _isLoading = false;
  String? _error;

  List<ParentObservationRequestModel> get allRequests => _allRequests;
  List<ParentObservationRequestModel> get pendingRequests => _pendingRequests;
  List<ParentObservationRequestModel> get inProgressRequests =>
      _inProgressRequests;
  List<ParentObservationRequestModel> get completedRequests =>
      _completedRequests;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> submitRequest({
    required String parentName,
    required String parentPhone,
    required List<StudentRequestInfo> students,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final requestId = await _service.submitRequest(
        parentName: parentName,
        parentPhone: parentPhone,
        students: students,
      );

      _isLoading = false;
      notifyListeners();

      return requestId != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      AppLogger.error('خطأ في إرسال الطلب من Provider', error: e);
      return false;
    }
  }

  Future<void> loadAllRequests() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _allRequests = await _service.getAllRequests();
      
      AppLogger.info('تم جلب ${_allRequests.length} طلب من قاعدة البيانات');

      _pendingRequests = _allRequests
          .where((req) => req.status == RequestStatus.pending)
          .toList();

      _inProgressRequests = _allRequests
          .where((req) => req.status == RequestStatus.inProgress)
          .toList();

      _completedRequests = _allRequests
          .where((req) => req.status == RequestStatus.completed)
          .toList();

      AppLogger.info('الطلبات الجديدة: ${_pendingRequests.length}');
      AppLogger.info('الطلبات المعالجة: ${_inProgressRequests.length}');
      AppLogger.info('الطلبات المكتملة: ${_completedRequests.length}');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      AppLogger.error('خطأ في تحميل الطلبات', error: e);
    }
  }

  Future<void> loadRequestsByStatus(RequestStatus status) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final requests = await _service.getRequestsByStatus(status);

      switch (status) {
        case RequestStatus.pending:
          _pendingRequests = requests;
          break;
        case RequestStatus.inProgress:
          _inProgressRequests = requests;
          break;
        case RequestStatus.completed:
          _completedRequests = requests;
          break;
        case RequestStatus.cancelled:
          break;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      AppLogger.error('خطأ في تحميل الطلبات حسب الحالة', error: e);
    }
  }

  Future<bool> updateRequestStatus({
    required String requestId,
    required RequestStatus status,
    String? processedBy,
    String? processedByName,
  }) async {
    try {
      final success = await _service.updateRequestStatus(
        requestId: requestId,
        status: status,
        processedBy: processedBy,
        processedByName: processedByName,
      );

      if (success) {
        await loadAllRequests();
      }

      return success;
    } catch (e) {
      AppLogger.error('خطأ في تحديث حالة الطلب من Provider', error: e);
      return false;
    }
  }

  Future<bool> linkRequestToReport({
    required String requestId,
    required String reportId,
  }) async {
    try {
      final success = await _service.linkRequestToReport(
        requestId: requestId,
        reportId: reportId,
      );

      if (success) {
        await loadAllRequests();
      }

      return success;
    } catch (e) {
      AppLogger.error('خطأ في ربط الطلب بالتقرير من Provider', error: e);
      return false;
    }
  }

  Future<bool> cancelRequest(String requestId) async {
    try {
      final success = await _service.cancelRequest(requestId);

      if (success) {
        await loadAllRequests();
      }

      return success;
    } catch (e) {
      AppLogger.error('خطأ في إلغاء الطلب من Provider', error: e);
      return false;
    }
  }

  Future<bool> deleteRequest(String requestId) async {
    try {
      final success = await _service.deleteRequest(requestId);

      if (success) {
        await loadAllRequests();
      }

      return success;
    } catch (e) {
      AppLogger.error('خطأ في حذف الطلب من Provider', error: e);
      return false;
    }
  }

  Future<ParentObservationRequestModel?> getRequestById(
      String requestId) async {
    try {
      return await _service.getRequestById(requestId);
    } catch (e) {
      AppLogger.error('خطأ في جلب الطلب من Provider', error: e);
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _allRequests = [];
    _pendingRequests = [];
    _inProgressRequests = [];
    _completedRequests = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
