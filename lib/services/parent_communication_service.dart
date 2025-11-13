import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/parent_communication_model.dart';

/// خدمة إدارة تقارير التواصل مع أولياء الأمور
class ParentCommunicationService {
  static const String _collection = 'parent_communications';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// إنشاء تقرير تواصل جديد
  Future<String> createCommunication(
      ParentCommunicationModel communication) async {
    try {
      final docRef = await _firestore.collection(_collection).add(
            communication.toFirestore(),
          );
      return docRef.id;
    } catch (e) {
      throw Exception('فشل في إنشاء تقرير التواصل: $e');
    }
  }

  /// تحديث تقرير التواصل
  Future<void> updateCommunication(
      ParentCommunicationModel communication) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(communication.id)
          .update(communication.toFirestore());
    } catch (e) {
      throw Exception('فشل في تحديث تقرير التواصل: $e');
    }
  }

  /// حذف تقرير التواصل
  Future<void> deleteCommunication(String communicationId) async {
    try {
      await _firestore.collection(_collection).doc(communicationId).delete();
    } catch (e) {
      throw Exception('فشل في حذف تقرير التواصل: $e');
    }
  }

  /// الحصول على تقرير تواصل بالمعرف
  Future<ParentCommunicationModel?> getCommunicationById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return ParentCommunicationModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('فشل في جلب تقرير التواصل: $e');
    }
  }

  /// الحصول على تقارير التواصل للمعلم
  Stream<List<ParentCommunicationModel>> getTeacherCommunications(
      String teacherId) {
    return _firestore
        .collection(_collection)
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs
          .map((doc) => ParentCommunicationModel.fromFirestore(doc))
          .toList();
      // ترتيب البيانات محلياً لتجنب مشكلة الفهرس
      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    });
  }

  /// الحصول على تقارير التواصل المرسلة للمراجعة (للمدير)
  Stream<List<ParentCommunicationModel>> getPendingCommunications() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: 'submitted')
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs
          .map((doc) => ParentCommunicationModel.fromFirestore(doc))
          .toList();
      // ترتيب البيانات محلياً لتجنب مشكلة الفهرس
      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    });
  }

  /// الحصول على جميع تقارير التواصل (للمدير)
  Stream<List<ParentCommunicationModel>> getAllCommunications() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ParentCommunicationModel.fromFirestore(doc))
            .toList());
  }

  /// اعتماد تقرير التواصل
  Future<void> approveCommunication(
    String communicationId,
    String approvedBy,
    String approvedByName,
  ) async {
    try {
      await _firestore.collection(_collection).doc(communicationId).update({
        'status': 'approved',
        'approvedBy': approvedBy,
        'approvedByName': approvedByName,
        'approvedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('فشل في اعتماد تقرير التواصل: $e');
    }
  }

  /// رفض تقرير التواصل
  Future<void> rejectCommunication(
    String communicationId,
    String rejectionReason,
  ) async {
    try {
      await _firestore.collection(_collection).doc(communicationId).update({
        'status': 'rejected',
        'rejectionReason': rejectionReason,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('فشل في رفض تقرير التواصل: $e');
    }
  }

  /// تحديث حالة التقرير إلى "تم الإرسال"
  Future<void> markAsSent(String communicationId) async {
    try {
      await _firestore.collection(_collection).doc(communicationId).update({
        'status': 'sent',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('فشل في تحديث حالة التقرير: $e');
    }
  }

  /// البحث في تقارير التواصل
  Future<List<ParentCommunicationModel>> searchCommunications({
    String? studentName,
    String? teacherName,
    CommunicationStatus? status,
    CommunicationReason? reason,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      // تطبيق الفلاتر
      if (studentName != null && studentName.isNotEmpty) {
        query = query
            .where('studentName', isGreaterThanOrEqualTo: studentName)
            .where('studentName', isLessThan: '$studentName\uf8ff');
      }

      if (teacherName != null && teacherName.isNotEmpty) {
        query = query
            .where('teacherName', isGreaterThanOrEqualTo: teacherName)
            .where('teacherName', isLessThan: '$teacherName\uf8ff');
      }

      if (status != null) {
        query =
            query.where('status', isEqualTo: status.toString().split('.').last);
      }

      if (reason != null) {
        query =
            query.where('reason', isEqualTo: reason.toString().split('.').last);
      }

      if (startDate != null) {
        query = query.where('communicationDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        query = query.where('communicationDate',
            isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final snapshot = await query.get();
      final docs = snapshot.docs
          .map((doc) => ParentCommunicationModel.fromFirestore(doc))
          .toList();
      // ترتيب البيانات محلياً لتجنب مشكلة الفهرس
      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    } catch (e) {
      throw Exception('فشل في البحث في تقارير التواصل: $e');
    }
  }

  /// الحصول على إحصائيات تقارير التواصل
  Future<Map<String, int>> getCommunicationStats() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final communications = snapshot.docs
          .map((doc) => ParentCommunicationModel.fromFirestore(doc))
          .toList();

      final stats = <String, int>{
        'total': communications.length,
        'draft': 0,
        'submitted': 0,
        'approved': 0,
        'rejected': 0,
        'sent': 0,
      };

      for (final comm in communications) {
        switch (comm.status) {
          case CommunicationStatus.draft:
            stats['draft'] = (stats['draft'] ?? 0) + 1;
            break;
          case CommunicationStatus.submitted:
            stats['submitted'] = (stats['submitted'] ?? 0) + 1;
            break;
          case CommunicationStatus.approved:
            stats['approved'] = (stats['approved'] ?? 0) + 1;
            break;
          case CommunicationStatus.rejected:
            stats['rejected'] = (stats['rejected'] ?? 0) + 1;
            break;
          case CommunicationStatus.sent:
            stats['sent'] = (stats['sent'] ?? 0) + 1;
            break;
        }
      }

      return stats;
    } catch (e) {
      throw Exception('فشل في جلب إحصائيات تقارير التواصل: $e');
    }
  }

  /// الحصول على تقارير التواصل حسب الفترة الزمنية
  Future<List<ParentCommunicationModel>> getCommunicationsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('communicationDate',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('communicationDate',
              isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      final docs = snapshot.docs
          .map((doc) => ParentCommunicationModel.fromFirestore(doc))
          .toList();
      // ترتيب البيانات محلياً لتجنب مشكلة الفهرس
      docs.sort((a, b) => b.communicationDate.compareTo(a.communicationDate));
      return docs;
    } catch (e) {
      throw Exception('فشل في جلب تقارير التواصل حسب الفترة: $e');
    }
  }

  /// الحصول على تقارير التواصل للطالب
  Future<List<ParentCommunicationModel>> getStudentCommunications(
      String studentName) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('studentName', isEqualTo: studentName)
          .get();

      final docs = snapshot.docs
          .map((doc) => ParentCommunicationModel.fromFirestore(doc))
          .toList();
      // ترتيب البيانات محلياً لتجنب مشكلة الفهرس
      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    } catch (e) {
      throw Exception('فشل في جلب تقارير التواصل للطالب: $e');
    }
  }
}
