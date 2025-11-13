import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_logger.dart';

/// خدمة التحقق من تحديثات التطبيق باستخدام Firebase Remote Config
class AppUpdateService {
  static AppUpdateService? _instance;
  static AppUpdateService get instance => _instance ??= AppUpdateService._();

  AppUpdateService._();

  FirebaseRemoteConfig? _remoteConfig;
  bool _isInitialized = false;

  /// تهيئة خدمة Remote Config
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      _remoteConfig = FirebaseRemoteConfig.instance;

      // إعدادات Remote Config
      await _remoteConfig!.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 1), // تحديث كل ساعة
        ),
      );

      // القيم الافتراضية
      await _remoteConfig!.setDefaults({
        'app_current_version': '1.0.0',
        'app_min_required_version': '1.0.0',
        'app_update_download_url': '',
        'app_update_is_mandatory': false,
        'app_update_message': 'يتوفر تحديث جديد للتطبيق',
        'app_update_enabled': true,
      });

      // جلب القيم من Firebase
      await _remoteConfig!.fetchAndActivate();

      _isInitialized = true;
      AppLogger.info('✅ تم تهيئة خدمة التحقق من التحديثات بنجاح');
    } catch (e) {
      AppLogger.error('❌ خطأ في تهيئة خدمة التحقق من التحديثات: $e');
      _isInitialized = false;
    }
  }

  /// التحقق من وجود تحديث متاح
  Future<UpdateCheckResult> checkForUpdate() async {
    if (!_isInitialized || _remoteConfig == null) {
      AppLogger.warning('⚠️ خدمة التحقق من التحديثات غير مهيأة');
      return UpdateCheckResult(
        hasUpdate: false,
        isMandatory: false,
        downloadUrl: '',
        message: '',
      );
    }

    try {
      // التحقق من تفعيل نظام التحديثات
      final updateEnabled = _remoteConfig!.getBool('app_update_enabled');
      if (!updateEnabled) {
        AppLogger.info('📋 نظام التحديثات معطل');
        return UpdateCheckResult(
          hasUpdate: false,
          isMandatory: false,
          downloadUrl: '',
          message: '',
        );
      }

      // الحصول على معلومات التطبيق الحالي
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version; // مثل: "1.0.0"
      final currentBuildNumber = int.tryParse(packageInfo.buildNumber) ?? 0;

      // الحصول على القيم من Remote Config
      final remoteCurrentVersion = _remoteConfig!.getString('app_current_version');
      final remoteMinVersion = _remoteConfig!.getString('app_min_required_version');
      final downloadUrl = _remoteConfig!.getString('app_update_download_url');
      final isMandatory = _remoteConfig!.getBool('app_update_is_mandatory');
      final message = _remoteConfig!.getString('app_update_message');

      AppLogger.info('📱 إصدار التطبيق الحالي: $currentVersion+$currentBuildNumber');
      AppLogger.info('📱 الإصدار الحالي على السيرفر: $remoteCurrentVersion');
      AppLogger.info('📱 الحد الأدنى المطلوب: $remoteMinVersion');

      // مقارنة الإصدارات
      final currentVersionInt = _parseVersion(currentVersion);
      final remoteCurrentVersionInt = _parseVersion(remoteCurrentVersion);
      final remoteMinVersionInt = _parseVersion(remoteMinVersion);

      // التحقق من وجود تحديث
      final hasUpdate = currentVersionInt < remoteCurrentVersionInt ||
          currentBuildNumber < remoteMinVersionInt;

      if (hasUpdate) {
        AppLogger.info('🔄 يوجد تحديث متاح');
        return UpdateCheckResult(
          hasUpdate: true,
          isMandatory: isMandatory || currentVersionInt < remoteMinVersionInt,
          downloadUrl: downloadUrl,
          message: message.isNotEmpty
              ? message
              : 'يتوفر تحديث جديد للتطبيق. يرجى التحديث للحصول على أفضل تجربة.',
          currentVersion: currentVersion,
          newVersion: remoteCurrentVersion,
        );
      } else {
        AppLogger.info('✅ التطبيق محدث');
        return UpdateCheckResult(
          hasUpdate: false,
          isMandatory: false,
          downloadUrl: '',
          message: '',
        );
      }
    } catch (e) {
      AppLogger.error('❌ خطأ في التحقق من التحديثات: $e');
      return UpdateCheckResult(
        hasUpdate: false,
        isMandatory: false,
        downloadUrl: '',
        message: '',
      );
    }
  }

  /// تحويل رقم الإصدار إلى رقم قابل للمقارنة
  /// مثال: "1.2.3" -> 1002003
  int _parseVersion(String version) {
    try {
      final parts = version.split('.');
      if (parts.isEmpty) return 0;

      int major = 0, minor = 0, patch = 0;

      if (parts.length > 0) major = int.tryParse(parts[0]) ?? 0;
      if (parts.length > 1) minor = int.tryParse(parts[1]) ?? 0;
      if (parts.length > 2) patch = int.tryParse(parts[2]) ?? 0;

      // كل جزء يأخذ 3 أرقام (مثل: 1.2.3 -> 001002003)
      return major * 1000000 + minor * 1000 + patch;
    } catch (e) {
      AppLogger.error('خطأ في تحليل رقم الإصدار: $e');
      return 0;
    }
  }

  /// فتح رابط التحميل
  Future<void> openDownloadUrl(String url) async {
    try {
      if (url.isEmpty) {
        AppLogger.warning('⚠️ رابط التحميل فارغ');
        return;
      }

      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        AppLogger.info('✅ تم فتح رابط التحميل: $url');
      } else {
        AppLogger.error('❌ لا يمكن فتح رابط التحميل: $url');
      }
    } catch (e) {
      AppLogger.error('❌ خطأ في فتح رابط التحميل: $e');
    }
  }

  /// إعادة جلب التحديثات من السيرفر (للاستخدام اليدوي)
  Future<void> forceFetch() async {
    if (!_isInitialized || _remoteConfig == null) {
      await initialize();
      return;
    }

    try {
      await _remoteConfig!.fetchAndActivate();
      AppLogger.info('✅ تم إعادة جلب التحديثات بنجاح');
    } catch (e) {
      AppLogger.error('❌ خطأ في إعادة جلب التحديثات: $e');
    }
  }
}

/// نتيجة التحقق من التحديثات
class UpdateCheckResult {
  final bool hasUpdate;
  final bool isMandatory;
  final String downloadUrl;
  final String message;
  final String? currentVersion;
  final String? newVersion;

  UpdateCheckResult({
    required this.hasUpdate,
    required this.isMandatory,
    required this.downloadUrl,
    required this.message,
    this.currentVersion,
    this.newVersion,
  });
}

