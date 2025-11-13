import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import 'local_notification_service.dart';
import '../utils/app_logger.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static NotificationService get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'notifications';
  final LocalNotificationService _localNotificationService =
      LocalNotificationService.instance;

  // Get notifications for a specific user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to load notifications: $e');
    }
  }

  // Create a new notification
  Future<void> createNotification(NotificationModel notification) async {
    try {
      await _firestore
          .collection(_collection)
          .add(notification.toMap());
    } catch (e) {
      throw Exception('Failed to create notification: $e');
    }
  }

  // Update notification (mark as read, etc.)
  Future<void> updateNotification(String notificationId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(notificationId)
          .update(updates);
    } catch (e) {
      throw Exception('Failed to update notification: $e');
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await updateNotification(notificationId, {'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  // Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(notificationId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  // Delete all notifications for a user
  Future<void> deleteAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();
      
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete all notifications: $e');
    }
  }

  // Get unread notifications count
  Future<int> getUnreadCount(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get unread count: $e');
    }
  }

  // Send notification to specific user
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notification = NotificationModel(
        id: '', // Will be set by Firestore
        userId: userId,
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        data: data,
      );

      await createNotification(notification);

      // إرسال إشعار محلي للمعلمين عند وصول طلب ملاحظة
      if (type == NotificationType.studentObservationRequest) {
        await _sendLocalNotification(
          userId: userId,
          title: title,
          body: body,
          data: data,
        );
      }
    } catch (e) {
      AppLogger.error('خطأ في إرسال الإشعار: $e');
      throw Exception('Failed to send notification: $e');
    }
  }

  /// إرسال إشعار محلي (يعمل حتى عندما يكون التطبيق مغلقاً)
  Future<void> _sendLocalNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      AppLogger.info('📤 محاولة إرسال إشعار محلي للمعلم: $userId');
      AppLogger.info('📤 العنوان: $title');
      AppLogger.info('📤 المحتوى: $body');
      
      // استخدام reportId من data إذا كان متوفراً، وإلا استخدام userId
      // هذا يضمن أن كل طلب ملاحظة له إشعار فريد
      int notificationId;
      if (data != null && data.containsKey('reportId')) {
        final reportId = data['reportId'] as String;
        notificationId = reportId.hashCode.abs() % 2147483647;
        AppLogger.info('📋 استخدام reportId لتوليد notificationId: $notificationId');
      } else {
        // استخدام timestamp + userId لضمان التفرد
        notificationId = (DateTime.now().millisecondsSinceEpoch + userId.hashCode).abs() % 2147483647;
        AppLogger.info('📋 استخدام timestamp + userId لتوليد notificationId: $notificationId');
      }
      
      // التأكد من أن notificationId صحيح (ليس سالباً)
      if (notificationId < 0) {
        notificationId = notificationId.abs();
      }
      
      await _localNotificationService.showNotification(
        id: notificationId,
        title: title,
        body: body,
        payload: data,
      );

      AppLogger.info('✅ تم إرسال إشعار محلي للمعلم بنجاح: $userId');
    } catch (e, stackTrace) {
      AppLogger.error('❌ خطأ في إرسال الإشعار المحلي: $e');
      AppLogger.error('❌ Stack trace: $stackTrace');
      // لا نرمي خطأ هنا لأن الإشعار المحلي ليس ضرورياً
    }
  }

  // Send broadcast notification to all users
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
    required NotificationType type,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Get all users
      final usersSnapshot = await _firestore.collection('users').get();
      
      final batch = _firestore.batch();
      
      for (final userDoc in usersSnapshot.docs) {
        final notification = NotificationModel(
          id: '', // Will be set by Firestore
          userId: userDoc.id,
          title: title,
          body: body,
          type: type,
          createdAt: DateTime.now(),
          data: data,
        );

        final notificationRef = _firestore.collection(_collection).doc();
        batch.set(notificationRef, notification.toMap());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send broadcast notification: $e');
    }
  }

  // Listen to notifications in real-time
  Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromFirestore(doc))
            .toList());
  }

  // Listen to unread count in real-time
  Stream<int> getUnreadCountStream(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Clean up old notifications (older than 30 days)
  Future<void> cleanupOldNotifications() async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('createdAt', isLessThan: Timestamp.fromDate(thirtyDaysAgo))
          .get();

      final batch = _firestore.batch();
      
      for (final doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to cleanup old notifications: $e');
    }
  }
}
