import 'package:flutter/foundation.dart';
import 'web_template_loader.dart';

class AppInitializationService {
  static bool _isInitialized = false;

  /// تهيئة التطبيق وتحميل القوالب مسبقاً
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // تحميل القوالب مسبقاً في الويب فقط
      if (kIsWeb) {
        await WebTemplateLoader.preloadTemplates();
      }

      _isInitialized = true;
    } catch (e) {
      // في حالة فشل التحميل المسبق، المتابعة بدون خطأ
      if (kDebugMode) {
        print('تحذير: فشل في التحميل المسبق للقوالب: $e');
      }
      _isInitialized = true;
    }
  }

  /// التحقق من حالة التهيئة
  static bool get isInitialized => _isInitialized;

  /// إعادة تعيين حالة التهيئة (للاختبار)
  static void reset() {
    _isInitialized = false;
    if (kIsWeb) {
      WebTemplateLoader.clearCache();
    }
  }
}
