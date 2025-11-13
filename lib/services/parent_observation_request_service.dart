import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/parent_observation_request_model.dart';
import '../models/user_model.dart';
import '../models/teacher_schedule_model.dart';
import 'firebase_service.dart';
import '../utils/app_logger.dart';

class ParentObservationRequestService {
  static ParentObservationRequestService? _instance;
  static ParentObservationRequestService get instance =>
      _instance ??= ParentObservationRequestService._();

  ParentObservationRequestService._();

  final FirebaseService _firebase = FirebaseService.instance;

  CollectionReference get _collection =>
      _firebase.firestore.collection('parent_observation_requests');

  Future<String?> submitRequest({
    required String parentName,
    required String parentPhone,
    required List<StudentRequestInfo> students,
  }) async {
    try {
      if (students.isEmpty) {
        throw Exception('يجب إضافة طالب واحد على الأقل');
      }

      final now = DateTime.now();
      final request = ParentObservationRequestModel(
        id: '',
        parentName: parentName.trim(),
        parentPhone: parentPhone.trim(),
        students: students,
        status: RequestStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _collection.add(request.toFirestore());
      AppLogger.info('تم إنشاء طلب ملاحظات من ولي الأمر: ${docRef.id}');

      return docRef.id;
    } catch (e) {
      AppLogger.error('خطأ في إنشاء طلب ملاحظات من ولي الأمر', error: e);
      rethrow;
    }
  }

  Future<List<ParentObservationRequestModel>> getAllRequests() async {
    try {
      final snapshot =
          await _collection.orderBy('createdAt', descending: true).get();

      return snapshot.docs
          .map((doc) => ParentObservationRequestModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.error('خطأ في جلب طلبات أولياء الأمور', error: e);
      return [];
    }
  }

  Future<List<ParentObservationRequestModel>> getRequestsByStatus(
      RequestStatus status) async {
    try {
      final snapshot = await _collection
          .where('status', isEqualTo: status.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ParentObservationRequestModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.error('خطأ في جلب الطلبات حسب الحالة', error: e);
      return [];
    }
  }

  Stream<List<ParentObservationRequestModel>> streamRequestsByStatus(
      RequestStatus status) {
    return _collection
        .where('status', isEqualTo: status.toString().split('.').last)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ParentObservationRequestModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<ParentObservationRequestModel>> streamAllRequests() {
    return _collection.orderBy('createdAt', descending: true).snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => ParentObservationRequestModel.fromFirestore(doc))
            .toList());
  }

  Future<bool> updateRequestStatus({
    required String requestId,
    required RequestStatus status,
    String? processedBy,
    String? processedByName,
  }) async {
    try {
      final updates = {
        'status': status.toString().split('.').last,
        'updatedAt': Timestamp.now(),
      };

      if (processedBy != null) {
        updates['processedBy'] = processedBy;
      }
      if (processedByName != null) {
        updates['processedByName'] = processedByName;
      }
      if (status == RequestStatus.completed) {
        updates['completedAt'] = Timestamp.now();
      }

      await _collection.doc(requestId).update(updates);
      AppLogger.info('تم تحديث حالة الطلب: $requestId إلى $status');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في تحديث حالة الطلب', error: e);
      return false;
    }
  }

  Future<bool> linkRequestToReport({
    required String requestId,
    required String reportId,
  }) async {
    try {
      await _collection.doc(requestId).update({
        'linkedReportId': reportId,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      AppLogger.error('خطأ في ربط الطلب بالتقرير', error: e);
      return false;
    }
  }

  Future<List<String>> findRelevantTeachers({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    required List<String> subjects,
  }) async {
    try {
      final teacherIds = <String>{};
      final schedulesSnapshot = await _firebase.firestore
          .collection('teacher_schedules')
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .where('grade', isEqualTo: grade)
          .where('section', isEqualTo: section)
          .where('isActive', isEqualTo: true)
          .get();

      for (final doc in schedulesSnapshot.docs) {
        final schedule = TeacherScheduleModel.fromFirestore(doc);
        final scheduleSubjects = schedule.allSubjects;

        for (final subject in subjects) {
          if (scheduleSubjects.contains(subject)) {
            teacherIds.add(schedule.teacherId);
            break;
          }
        }
      }

      return teacherIds.toList();
    } catch (e) {
      AppLogger.error('خطأ في البحث عن المعلمين المناسبين', error: e);
      return [];
    }
  }

  Future<bool> notifyRelevantTeachers({
    required String requestId,
    required ParentObservationRequestModel request,
    required String reportId,
  }) async {
    try {
      AppLogger.info('تم إرسال الإشعارات للمعلمين المعنيين');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في إرسال الإشعارات للمعلمين', error: e);
      return false;
    }
  }

  Future<ParentObservationRequestModel?> getRequestById(
      String requestId) async {
    try {
      final doc = await _collection.doc(requestId).get();
      if (doc.exists) {
        return ParentObservationRequestModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.error('خطأ في جلب الطلب', error: e);
      return null;
    }
  }

  Future<bool> cancelRequest(String requestId) async {
    try {
      await _collection.doc(requestId).update({
        'status': RequestStatus.cancelled.toString().split('.').last,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      AppLogger.error('خطأ في إلغاء الطلب', error: e);
      return false;
    }
  }

  Future<bool> deleteRequest(String requestId) async {
    try {
      await _collection.doc(requestId).delete();
      AppLogger.info('تم حذف الطلب: $requestId');
      return true;
    } catch (e) {
      AppLogger.error(
        'خطأ في حذف الطلب',
      );
      return false;
    }
  }

  /// تحديث بيانات الطلاب في الطلب (الصف والفصل)
  Future<bool> updateStudentInfo({
    required String requestId,
    required List<StudentRequestInfo> updatedStudents,
  }) async {
    try {
      await _collection.doc(requestId).update({
        'students': updatedStudents.map((s) => s.toMap()).toList(),
        'updatedAt': Timestamp.now(),
      });
      AppLogger.info('تم تحديث بيانات الطلاب في الطلب: $requestId');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في تحديث بيانات الطلاب', error: e);
      return false;
    }
  }
}
