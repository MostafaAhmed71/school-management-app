import 'package:school_management/services/html_stub.dart' as html
    if (dart.library.html) 'dart:html';
import 'dart:async';
import '../utils/app_logger.dart';
import 'preferences_service.dart';

/// خدمة رفع الملفات إلى Hostinger
class HostingerUploadService {
  static HostingerUploadService? _instance;
  static HostingerUploadService get instance =>
      _instance ??= HostingerUploadService._();

  HostingerUploadService._();

  /// الحصول على رابط الرفع من التخزين المحلي
  Future<String?> getUploadUrl() async {
    try {
      final prefs = PreferencesService.instance;
      return await prefs.getHostingerUploadUrl();
    } catch (e) {
      AppLogger.error('خطأ في الحصول على رابط الرفع: $e');
      return null;
    }
  }

  /// حفظ رابط الرفع
  Future<void> setUploadUrl(String url) async {
    try {
      final prefs = PreferencesService.instance;
      await prefs.setHostingerUploadUrl(url);
      AppLogger.info('تم حفظ رابط الرفع: $url');
    } catch (e) {
      AppLogger.error('خطأ في حفظ رابط الرفع: $e');
    }
  }

  /// الحصول على الرابط الأساسي للموقع
  Future<String?> getBaseUrl() async {
    try {
      final prefs = PreferencesService.instance;
      return await prefs.getHostingerBaseUrl();
    } catch (e) {
      AppLogger.error('خطأ في الحصول على الرابط الأساسي: $e');
      return null;
    }
  }

  /// حفظ الرابط الأساسي للموقع
  Future<void> setBaseUrl(String url) async {
    try {
      final prefs = PreferencesService.instance;
      await prefs.setHostingerBaseUrl(url);
      AppLogger.info('تم حفظ الرابط الأساسي: $url');
    } catch (e) {
      AppLogger.error('خطأ في حفظ الرابط الأساسي: $e');
    }
  }

  /// رفع ملف Blob مباشرة (للويب)
  ///
  /// هذه الدالة تستخدم XMLHttpRequest للرفع المباشر
  Future<String> uploadFileDirect(html.Blob blob, String filename) async {
    try {
      final uploadUrl = await getUploadUrl();
      if (uploadUrl == null || uploadUrl.isEmpty) {
        throw Exception(
            'لم يتم تحديد رابط الرفع. يرجى إعداد رابط الرفع في الإعدادات.');
      }

      AppLogger.info('بدء رفع الملف مباشرة: $filename');

      // استخدام XMLHttpRequest للرفع
      final completer = Completer<String>();
      final xhr = html.HttpRequest();

      xhr.open('POST', uploadUrl, async: true);

      xhr.onLoad.listen((event) async {
        if (xhr.status == 200 || xhr.status == 201) {
          try {
            String? downloadUrl;
            final response = xhr.responseText ?? '';
            AppLogger.debug('استجابة الخادم: $response');

            // محاولة استخراج رابط من JSON response
            try {
              // البحث عن JSON في الاستجابة
              final jsonMatch = RegExp(r'\{[^}]+\}').firstMatch(response);
              if (jsonMatch != null) {
                final jsonStr = jsonMatch.group(0)!;
                // استخراج رابط من JSON
                final urlMatch =
                    RegExp(r'"url"\s*:\s*"([^"]+)"').firstMatch(jsonStr);
                if (urlMatch != null) {
                  downloadUrl = urlMatch.group(1);
                  AppLogger.debug('تم استخراج الرابط من JSON: $downloadUrl');
                }
              }
            } catch (e) {
              AppLogger.warning('خطأ في تحليل JSON: $e');
            }

            // إذا لم يتم العثور على رابط من JSON، استخدم الرابط الأساسي
            if (downloadUrl == null || downloadUrl.isEmpty) {
              final baseUrl = await getBaseUrl();
              if (baseUrl != null && baseUrl.isNotEmpty) {
                downloadUrl = '$baseUrl/uploads/$filename';
                AppLogger.debug('استخدام الرابط الأساسي: $downloadUrl');
              } else {
                final trimmedResponse = response.trim();
                downloadUrl =
                    trimmedResponse.isNotEmpty ? trimmedResponse : filename;
              }
            }

            AppLogger.success('تم رفع الملف بنجاح: $downloadUrl');
            completer.complete(downloadUrl);
          } catch (e) {
            completer.completeError('خطأ في معالجة الاستجابة: $e');
          }
        } else {
          completer.completeError(
              'فشل رفع الملف. رمز الحالة: ${xhr.status} - ${xhr.responseText ?? "غير معروف"}');
        }
      });

      xhr.onError.listen((event) {
        completer.completeError('خطأ في الاتصال: ${xhr.statusText}');
      });

      // إنشاء FormData وإرسال الملف
      final formData = html.FormData();
      formData.appendBlob('file', blob, filename);
      xhr.send(formData);

      return completer.future;
    } catch (e) {
      AppLogger.error('خطأ في رفع الملف مباشرة: $e');
      rethrow;
    }
  }
}
