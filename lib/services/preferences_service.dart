import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// خدمة إدارة التفضيلات المحلية
class PreferencesService {
  static PreferencesService? _instance;
  static PreferencesService get instance => _instance ??= PreferencesService._();
  
  PreferencesService._();
  
  SharedPreferences? _prefs;
  
  /// تهيئة الخدمة
  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  
  /// التأكد من تهيئة الخدمة
  Future<SharedPreferences> get _preferences async {
    if (_prefs == null) {
      await initialize();
    }
    return _prefs!;
  }
  
  // ===== إعدادات تسجيل الدخول =====
  
  /// حفظ حالة "تذكرني"
  Future<void> setRememberMe(bool remember) async {
    final prefs = await _preferences;
    await prefs.setBool(AppConstants.storageKeys['remember_me']!, remember);
  }
  
  /// الحصول على حالة "تذكرني"
  Future<bool> getRememberMe() async {
    final prefs = await _preferences;
    return prefs.getBool(AppConstants.storageKeys['remember_me']!) ?? false;
  }
  
  /// حفظ تاريخ آخر تسجيل دخول
  Future<void> setLastLogin(DateTime dateTime) async {
    final prefs = await _preferences;
    await prefs.setString(
      AppConstants.storageKeys['last_login']!,
      dateTime.toIso8601String(),
    );
  }
  
  /// الحصول على تاريخ آخر تسجيل دخول
  Future<DateTime?> getLastLogin() async {
    final prefs = await _preferences;
    final dateString = prefs.getString(AppConstants.storageKeys['last_login']!);
    if (dateString != null) {
      return DateTime.tryParse(dateString);
    }
    return null;
  }
  
  /// حفظ بيانات المستخدم المحفوظة
  Future<void> setSavedUserEmail(String email) async {
    final prefs = await _preferences;
    await prefs.setString('saved_user_email', email);
  }
  
  /// الحصول على بيانات المستخدم المحفوظة
  Future<String?> getSavedUserEmail() async {
    final prefs = await _preferences;
    return prefs.getString('saved_user_email');
  }
  
  /// مسح بيانات المستخدم المحفوظة
  Future<void> clearSavedUserData() async {
    final prefs = await _preferences;
    await prefs.remove('saved_user_email');
    await prefs.setBool(AppConstants.storageKeys['remember_me']!, false);
  }
  
  // ===== إعدادات المظهر =====
  
  /// حفظ وضع المظهر
  Future<void> setThemeMode(String themeMode) async {
    final prefs = await _preferences;
    await prefs.setString(AppConstants.storageKeys['theme_mode']!, themeMode);
  }
  
  /// الحصول على وضع المظهر
  Future<String> getThemeMode() async {
    final prefs = await _preferences;
    return prefs.getString(AppConstants.storageKeys['theme_mode']!) ?? 'system';
  }
  
  // ===== إعدادات الإشعارات =====
  
  /// حفظ إعدادات الإشعارات
  Future<void> setNotificationSettings(Map<String, bool> settings) async {
    final prefs = await _preferences;
    for (final entry in settings.entries) {
      await prefs.setBool('notification_${entry.key}', entry.value);
    }
  }
  
  /// الحصول على إعدادات الإشعارات
  Future<Map<String, bool>> getNotificationSettings() async {
    final prefs = await _preferences;
    return {
      'enabled': prefs.getBool('notification_enabled') ?? true,
      'sound': prefs.getBool('notification_sound') ?? true,
      'vibration': prefs.getBool('notification_vibration') ?? true,
      'homework_reminders': prefs.getBool('notification_homework_reminders') ?? true,
      'weekly_plan_updates': prefs.getBool('notification_weekly_plan_updates') ?? true,
      'system_notifications': prefs.getBool('notification_system_notifications') ?? true,
    };
  }
  
  // ===== إعدادات التصدير =====
  
  /// حفظ إعدادات التصدير
  Future<void> setExportSettings(Map<String, dynamic> settings) async {
    final prefs = await _preferences;
    for (final entry in settings.entries) {
      if (entry.value is bool) {
        await prefs.setBool('export_${entry.key}', entry.value);
      } else if (entry.value is int) {
        await prefs.setInt('export_${entry.key}', entry.value);
      } else if (entry.value is double) {
        await prefs.setDouble('export_${entry.key}', entry.value);
      } else if (entry.value is String) {
        await prefs.setString('export_${entry.key}', entry.value);
      }
    }
  }
  
  /// الحصول على إعدادات التصدير
  Future<Map<String, dynamic>> getExportSettings() async {
    final prefs = await _preferences;
    return {
      'include_teacher_info': prefs.getBool('export_include_teacher_info') ?? true,
      'include_date': prefs.getBool('export_include_date') ?? true,
      'include_class_info': prefs.getBool('export_include_class_info') ?? true,
      'image_quality': prefs.getInt('export_image_quality') ?? 90,
      'font_size': prefs.getDouble('export_font_size') ?? 14.0,
    };
  }
  
  // ===== إعدادات عامة =====
  
  /// حفظ تفضيلات المستخدم
  Future<void> setUserPreferences(Map<String, dynamic> preferences) async {
    final prefs = await _preferences;
    final prefsString = preferences.toString();
    await prefs.setString(AppConstants.storageKeys['user_preferences']!, prefsString);
  }
  
  /// الحصول على تفضيلات المستخدم
  Future<Map<String, dynamic>?> getUserPreferences() async {
    final prefs = await _preferences;
    final prefsString = prefs.getString(AppConstants.storageKeys['user_preferences']!);
    if (prefsString != null) {
      // يمكن تحسين هذا لاحقاً باستخدام JSON
      return {};
    }
    return null;
  }
  
  /// مسح جميع التفضيلات
  Future<void> clearAllPreferences() async {
    final prefs = await _preferences;
    await prefs.clear();
  }
  
  /// مسح تفضيلات محددة
  Future<void> clearPreference(String key) async {
    final prefs = await _preferences;
    await prefs.remove(key);
  }
  
  // ===== إعدادات اللغة =====
  
  /// حفظ اللغة المختارة
  Future<void> setLanguage(String languageCode) async {
    final prefs = await _preferences;
    await prefs.setString(AppConstants.storageKeys['language']!, languageCode);
  }
  
  /// الحصول على اللغة المختارة
  Future<String> getLanguage() async {
    final prefs = await _preferences;
    return prefs.getString(AppConstants.storageKeys['language']!) ?? 'ar';
  }
  
  // ===== إعدادات التطبيق الأولى =====
  
  /// التحقق من أول تشغيل للتطبيق
  Future<bool> isFirstLaunch() async {
    final prefs = await _preferences;
    return prefs.getBool('first_launch') ?? true;
  }
  
  /// تعيين أن التطبيق تم تشغيله من قبل
  Future<void> setFirstLaunchCompleted() async {
    final prefs = await _preferences;
    await prefs.setBool('first_launch', false);
  }
  
  /// حفظ إصدار التطبيق
  Future<void> setAppVersion(String version) async {
    final prefs = await _preferences;
    await prefs.setString('app_version', version);
  }
  
  /// الحصول على إصدار التطبيق المحفوظ
  Future<String?> getAppVersion() async {
    final prefs = await _preferences;
    return prefs.getString('app_version');
  }

  // ===== إعدادات Hostinger =====

  /// حفظ رابط رفع Hostinger
  Future<void> setHostingerUploadUrl(String url) async {
    final prefs = await _preferences;
    await prefs.setString('hostinger_upload_url', url);
  }

  /// الحصول على رابط رفع Hostinger
  Future<String?> getHostingerUploadUrl() async {
    final prefs = await _preferences;
    return prefs.getString('hostinger_upload_url');
  }

  /// حفظ الرابط الأساسي لـ Hostinger
  Future<void> setHostingerBaseUrl(String url) async {
    final prefs = await _preferences;
    await prefs.setString('hostinger_base_url', url);
  }

  /// الحصول على الرابط الأساسي لـ Hostinger
  Future<String?> getHostingerBaseUrl() async {
    final prefs = await _preferences;
    return prefs.getString('hostinger_base_url');
  }
}
