import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/app_logger.dart';

/// خدمة الإشعارات المحلية - تعمل حتى عندما يكون التطبيق مغلقاً
class LocalNotificationService {
  static LocalNotificationService? _instance;
  static LocalNotificationService get instance =>
      _instance ??= LocalNotificationService._();

  LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// تهيئة خدمة الإشعارات المحلية
  Future<bool> initialize() async {
    if (_isInitialized) {
      return true;
    }

    try {
      // طلب الصلاحيات على Android
      if (!kIsWeb) {
        await _requestPermissions();
      }

      // إعدادات Android
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );

      // إعدادات iOS (للمستقبل)
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // إعدادات التهيئة
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // تهيئة الإشعارات
      final initializedResult = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse? response) {
          if (response != null) {
            _onNotificationTapped(response);
          }
        },
      );

      // التحقق من أن التهيئة نجحت
      final isSuccess = initializedResult ?? false;
      if (isSuccess) {
        _isInitialized = true;
        AppLogger.info('✅ تم تهيئة خدمة الإشعارات المحلية بنجاح');

        // إنشاء قناة إشعارات على Android
        await _createNotificationChannel();

        return true;
      } else {
        AppLogger.error('❌ فشل في تهيئة خدمة الإشعارات المحلية');
        return false;
      }
    } catch (e) {
      AppLogger.error('خطأ في تهيئة خدمة الإشعارات المحلية: $e');
      return false;
    }
  }

  /// طلب الصلاحيات المطلوبة
  Future<void> _requestPermissions() async {
    if (kIsWeb) return;

    try {
      // التحقق من حالة الصلاحية أولاً
      final currentStatus = await Permission.notification.status;
      AppLogger.info('📋 حالة صلاحية الإشعارات الحالية: $currentStatus');

      if (currentStatus.isGranted) {
        AppLogger.info('✅ صلاحية الإشعارات ممنوحة بالفعل');
        return;
      }

      // طلب صلاحية الإشعارات
      final notificationStatus = await Permission.notification.request();
      AppLogger.info('📋 نتيجة طلب صلاحية الإشعارات: $notificationStatus');

      if (notificationStatus.isGranted) {
        AppLogger.info('✅ تم منح صلاحية الإشعارات بنجاح');
      } else if (notificationStatus.isPermanentlyDenied) {
        AppLogger.warning('⚠️ تم رفض صلاحية الإشعارات بشكل دائم');
        AppLogger.warning('⚠️ يرجى تفعيل الصلاحية من إعدادات التطبيق');
      } else {
        AppLogger.warning(
            '⚠️ لم يتم منح صلاحية الإشعارات: $notificationStatus');
      }
    } catch (e) {
      AppLogger.error('❌ خطأ في طلب صلاحيات الإشعارات: $e');
      AppLogger.error('Stack trace: ${StackTrace.current}');
    }
  }

  /// إنشاء قناة إشعارات على Android
  Future<void> _createNotificationChannel() async {
    if (kIsWeb) return;

    try {
      final androidImplementation =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation == null) {
        AppLogger.warning('⚠️ Android implementation غير متاح');
        return;
      }

      const androidChannel = AndroidNotificationChannel(
        'student_observation_requests', // id
        'طلبات ملاحظات الطلاب', // name
        description: 'إشعارات عند وصول طلبات ملاحظات من المدير',
        importance: Importance.max, // تغيير من high إلى max
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );

      await androidImplementation.createNotificationChannel(androidChannel);

      AppLogger.info('✅ تم إنشاء قناة الإشعارات على Android بنجاح');

      // التحقق من أن القناة تم إنشاؤها بنجاح
      final channels = await androidImplementation.getNotificationChannels();
      final channelExists = channels?.any(
            (channel) => channel.id == 'student_observation_requests',
          ) ??
          false;

      if (channelExists) {
        AppLogger.info('✅ تم التحقق من وجود قناة الإشعارات');
      } else {
        AppLogger.warning('⚠️ لم يتم العثور على قناة الإشعارات بعد الإنشاء');
      }
    } catch (e, stackTrace) {
      AppLogger.error('❌ خطأ في إنشاء قناة الإشعارات: $e');
      AppLogger.error('❌ Stack trace: $stackTrace');
    }
  }

  /// إرسال إشعار محلي
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    if (kIsWeb) {
      AppLogger.warning('⚠️ الإشعارات المحلية غير مدعومة على الويب');
      return;
    }

    if (!_isInitialized) {
      AppLogger.warning(
          '⚠️ خدمة الإشعارات المحلية غير مهيأة، محاولة التهيئة...');
      final initialized = await initialize();
      if (!initialized) {
        AppLogger.error('❌ فشل في تهيئة خدمة الإشعارات المحلية');
        return;
      }
    }

    // التأكد من إنشاء قناة الإشعارات
    await _createNotificationChannel();

    // التحقق من الصلاحيات مرة أخرى قبل الإرسال
    final permissionStatus = await Permission.notification.status;
    AppLogger.info('📋 حالة صلاحية الإشعارات قبل الإرسال: $permissionStatus');

    if (!permissionStatus.isGranted) {
      AppLogger.warning('⚠️ صلاحية الإشعارات غير ممنوحة، محاولة طلبها...');
      await _requestPermissions();
      final newStatus = await Permission.notification.status;
      if (!newStatus.isGranted) {
        AppLogger.error(
            '❌ لا يمكن إرسال الإشعار - صلاحية الإشعارات غير ممنوحة');
        AppLogger.error('❌ حالة الصلاحية: $newStatus');
        return;
      }
    }

    try {
      AppLogger.info('📤 بدء إرسال الإشعار المحلي - ID: $id, العنوان: $title');

      final androidDetails = AndroidNotificationDetails(
        'student_observation_requests', // channelId
        'طلبات ملاحظات الطلاب', // channelName
        channelDescription: 'إشعارات عند وصول طلبات ملاحظات من المدير',
        importance: Importance.max, // تغيير من high إلى max لضمان ظهور الإشعار
        priority: Priority.max, // تغيير من high إلى max
        showWhen: true,
        enableVibration: true,
        playSound: true,
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: title,
          summaryText: 'طلب ملاحظات جديد',
        ),
        enableLights: true,
        ledColor: ui.Color(0xFF124586),
        channelShowBadge: true,
        autoCancel: true,
        fullScreenIntent: false, // لا نريد فتح التطبيق تلقائياً
        ongoing: false,
        visibility: NotificationVisibility.public,
        ticker: 'طلب ملاحظات جديد', // نص يظهر عند ظهور الإشعار
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // تحويل payload إلى JSON string إذا كان موجوداً
      String? payloadString;
      if (payload != null) {
        try {
          // تحويل Map إلى JSON string بشكل صحيح
          payloadString = jsonEncode(payload);
          AppLogger.info('📦 تم تحويل payload إلى JSON: $payloadString');
        } catch (e) {
          AppLogger.warning('⚠️ خطأ في تحويل payload إلى JSON: $e');
          // محاولة استخدام toString كبديل
          payloadString = payload.toString();
        }
      }

      await _notifications.show(
        id,
        title,
        body,
        notificationDetails,
        payload: payloadString,
      );

      AppLogger.info('✅ تم إرسال إشعار محلي بنجاح: $title');
    } catch (e, stackTrace) {
      AppLogger.error('❌ خطأ في إرسال الإشعار المحلي: $e');
      AppLogger.error('❌ Stack trace: $stackTrace');
    }
  }

  /// معالج النقر على الإشعار
  void _onNotificationTapped(NotificationResponse response) {
    AppLogger.info('تم النقر على إشعار: ${response.payload}');
    // يمكن إضافة معالجة إضافية هنا مثل فتح شاشة معينة
  }

  /// إلغاء إشعار محدد
  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
      AppLogger.info('تم إلغاء الإشعار: $id');
    } catch (e) {
      AppLogger.error('خطأ في إلغاء الإشعار: $e');
    }
  }

  /// إلغاء جميع الإشعارات
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      AppLogger.info('تم إلغاء جميع الإشعارات');
    } catch (e) {
      AppLogger.error('خطأ في إلغاء جميع الإشعارات: $e');
    }
  }

  /// التحقق من حالة التهيئة
  bool get isInitialized => _isInitialized;
}
