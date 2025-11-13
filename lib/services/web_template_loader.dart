import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import 'package:flutter/services.dart';

class WebTemplateLoader {
  static final Map<String, Uint8List> _templateCache = {};
  static final Map<String, html.ImageElement> _imageCache = {};

  /// تحميل القالب كـ Uint8List مع التخزين المؤقت
  static Future<Uint8List> loadTemplateBytes(String assetPath) async {
    // التحقق من التخزين المؤقت أولاً
    if (_templateCache.containsKey(assetPath)) {
      return _templateCache[assetPath]!;
    }

    // محاولة تحميل من assets
    final byteData = await rootBundle.load(assetPath);
    final bytes = byteData.buffer.asUint8List();

    // حفظ في التخزين المؤقت
    _templateCache[assetPath] = bytes;
    return bytes;
  }

  /// تحميل القالب كـ ImageElement للويب
  static Future<html.ImageElement> loadTemplateImage(String assetPath) async {
    // التحقق من التخزين المؤقت أولاً
    if (_imageCache.containsKey(assetPath)) {
      return _imageCache[assetPath]!;
    }

    // تحميل البيانات
    final bytes = await loadTemplateBytes(assetPath);

    // إنشاء blob وURL
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);

    // إنشاء عنصر الصورة
    final img = html.ImageElement();
    final completer = Completer<html.ImageElement>();

    img.onLoad.listen((_) {
      html.Url.revokeObjectUrl(url);
      _imageCache[assetPath] = img;
      completer.complete(img);
    });

    img.onError.listen((error) {
      html.Url.revokeObjectUrl(url);
      completer.completeError('فشل في تحميل القالب: $assetPath');
    });

    img.src = url;
    return await completer.future;
  }

  /// تحميل القالب مع إعادة المحاولة
  static Future<html.ImageElement> loadTemplateImageWithRetry(
    String assetPath, {
    int maxRetries = 3,
  }) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        return await loadTemplateImage(assetPath);
      } catch (e) {
        if (attempt == maxRetries - 1) {
          // آخر محاولة، رمي الخطأ
          rethrow;
        }
        // انتظار قبل إعادة المحاولة
        await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
      }
    }

    // هذا السطر لن يتم الوصول إليه، لكنه مطلوب للـ compiler
    throw Exception('فشل في تحميل القالب بعد $maxRetries محاولات');
  }

  /// مسح التخزين المؤقت
  static void clearCache() {
    _templateCache.clear();
    _imageCache.clear();
  }

  /// التحقق من توفر القالب
  static Future<bool> isTemplateAvailable(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// الحصول على قائمة القوالب المتوفرة
  static Future<List<String>> getAvailableTemplates() async {
    final templates = [
      'assets/templates/homework temp.jpeg',
      'assets/templates/plane temp.jpeg',
    ];

    final availableTemplates = <String>[];
    for (final template in templates) {
      if (await isTemplateAvailable(template)) {
        availableTemplates.add(template);
      }
    }

    return availableTemplates;
  }

  /// تحميل مسبق للقوالب
  static Future<void> preloadTemplates() async {
    final templates = await getAvailableTemplates();

    for (final template in templates) {
      try {
        await loadTemplateBytes(template);
        await loadTemplateImage(template);
      } catch (e) {
        // تجاهل الأخطاء في التحميل المسبق
      }
    }
  }
}
