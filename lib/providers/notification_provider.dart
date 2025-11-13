import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../services/local_notification_service.dart';
import '../utils/app_logger.dart';
import 'dart:async';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService.instance;
  final LocalNotificationService _localNotificationService =
      LocalNotificationService.instance;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<NotificationModel>>? _notificationsSubscription;
  String? _currentUserId;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get unread notifications count
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Get recent notifications (last 24 hours)
  List<NotificationModel> get recentNotifications =>
      _notifications.where((n) => n.isRecent).toList();

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Initialize notifications listener for a user
  Future<void> initializeNotificationsListener(String userId) async {
    try {
      _currentUserId = userId;
      
      // إلغاء الاشتراك السابق إن وجد
      await _notificationsSubscription?.cancel();

      // الاستماع للإشعارات من Firestore
      _notificationsSubscription = _notificationService
          .getNotificationsStream(userId)
          .listen(
        (notifications) {
          _handleNotificationsUpdate(notifications);
        },
        onError: (error) {
          AppLogger.error('خطأ في الاستماع للإشعارات: $error');
          _setError(error.toString());
        },
      );

      AppLogger.info('✅ تم تهيئة listener للإشعارات للمستخدم: $userId');
    } catch (e) {
      AppLogger.error('خطأ في تهيئة listener للإشعارات: $e');
      _setError(e.toString());
    }
  }

  // Handle notifications update from Firestore
  void _handleNotificationsUpdate(List<NotificationModel> newNotifications) {
    try {
      // التحقق من الإشعارات الجديدة
      final existingIds = _notifications.map((n) => n.id).toSet();
      
      for (final notification in newNotifications) {
        // إذا كان الإشعار جديداً ولم يكن مقروءاً
        if (!existingIds.contains(notification.id) && !notification.isRead) {
          AppLogger.info('🔔 إشعار جديد تم اكتشافه: ${notification.title}');
          
          // إرسال إشعار محلي إذا كان من نوع طلب ملاحظة
          if (notification.type == NotificationType.studentObservationRequest) {
            AppLogger.info('📤 إرسال إشعار محلي لطلب ملاحظة: ${notification.id}');
            _sendLocalNotificationForNewRequest(notification);
          }
        }
      }

      _notifications = newNotifications;
      notifyListeners();
    } catch (e) {
      AppLogger.error('خطأ في معالجة تحديث الإشعارات: $e');
    }
  }

  // إرسال إشعار محلي لطلب ملاحظة جديد
  Future<void> _sendLocalNotificationForNewRequest(
      NotificationModel notification) async {
    try {
      // التأكد من أن خدمة الإشعارات المحلية مهيأة
      if (!_localNotificationService.isInitialized) {
        AppLogger.warning('⚠️ خدمة الإشعارات المحلية غير مهيأة، محاولة التهيئة...');
        final initialized = await _localNotificationService.initialize();
        if (!initialized) {
          AppLogger.error('❌ فشل في تهيئة خدمة الإشعارات المحلية');
          return;
        }
      }

      // استخدام hash من notification.id كـ id للإشعار
      final notificationId =
          notification.id.hashCode.abs() % 2147483647;

      AppLogger.info('📱 إرسال إشعار محلي - ID: $notificationId, العنوان: ${notification.title}');

      await _localNotificationService.showNotification(
        id: notificationId,
        title: notification.title,
        body: notification.body,
        payload: notification.data,
      );

      AppLogger.info(
          '✅ تم إرسال إشعار محلي بنجاح لطلب ملاحظة: ${notification.id}');
    } catch (e) {
      AppLogger.error('❌ خطأ في إرسال الإشعار المحلي: $e');
      AppLogger.error('Stack trace: ${StackTrace.current}');
    }
  }

  // Load notifications from service
  Future<void> loadNotifications({String? userId}) async {
    try {
      _setLoading(true);
      _clearError();

      if (userId != null) {
        _currentUserId = userId;
        // استخدام الـ stream بدلاً من التحميل مرة واحدة
        await initializeNotificationsListener(userId);
      } else {
        // Fallback: create sample notifications if no userId
        _notifications = _createSampleNotifications();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Dispose resources
  @override
  void dispose() {
    _notificationsSubscription?.cancel();
    super.dispose();
  }

  // Create a new notification
  Future<void> createNotification(NotificationModel notification) async {
    try {
      _setLoading(true);
      _clearError();

      // Add to local list
      _notifications.insert(0, notification);

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      _setLoading(true);
      _clearError();

      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Delete all notifications
  Future<void> deleteAllNotifications() async {
    try {
      _setLoading(true);
      _clearError();

      _notifications.clear();

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Filter notifications by type
  List<NotificationModel> getNotificationsByType(NotificationType type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  // Get unread notifications
  List<NotificationModel> getUnreadNotifications() {
    return _notifications.where((n) => !n.isRead).toList();
  }

  // Clear error
  void clearError() {
    _clearError();
  }

  // Create sample notifications for testing
  List<NotificationModel> _createSampleNotifications() {
    final now = DateTime.now();

    return [
      NotificationModel(
        id: '1',
        userId: 'user1',
        title: 'واجب جديد في الرياضيات',
        body: 'تم إضافة واجب جديد في مادة الرياضيات للصف الثالث الابتدائي',
        type: NotificationType.homework,
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
      NotificationModel(
        id: '2',
        userId: 'user1',
        title: 'خطة أسبوعية جديدة',
        body: 'تم إنشاء خطة أسبوعية جديدة للأسبوع الخامس',
        type: NotificationType.weeklyPlan,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: '3',
        userId: 'user1',
        title: 'تحديث النظام',
        body: 'تم تحديث النظام إلى الإصدار الجديد مع إضافة ميزات جديدة',
        type: NotificationType.system,
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      NotificationModel(
        id: '4',
        userId: 'user1',
        title: 'تذكير: موعد تسليم الواجبات',
        body: 'تذكير بأن موعد تسليم واجبات الأسبوع الحالي غداً',
        type: NotificationType.reminder,
        isRead: false,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: '5',
        userId: 'user1',
        title: 'واجب جديد في العلوم',
        body: 'تم إضافة واجب جديد في مادة العلوم للصف الرابع الابتدائي',
        type: NotificationType.homework,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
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
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        data: data,
      );

      await createNotification(notification);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Send notification to all users (admin only)
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
    required NotificationType type,
    Map<String, dynamic>? data,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      // This would send to all users in a real implementation
      // For now, just create a sample notification
      final notification = NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'broadcast',
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        data: data,
      );

      _notifications.insert(0, notification);

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }
}
