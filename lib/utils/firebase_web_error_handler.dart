import 'package:flutter/foundation.dart';
import 'app_logger.dart';

/// Utility class to handle Firebase web-specific errors
class FirebaseWebErrorHandler {
  /// Check if the current platform is web
  static bool get isWeb => kIsWeb;

  /// Handle Firestore document access errors specifically for web
  static T? handleDocumentAccess<T>(
    String operation,
    T Function() accessor, {
    T? fallback,
  }) {
    try {
      return accessor();
    } catch (e) {
      AppLogger.error('FirebaseWebErrorHandler: خطأ في $operation: $e');

      // Check for specific web-related errors
      if (isWeb && _isWebFirestoreError(e)) {
        AppLogger.debug('🌐 FirebaseWebErrorHandler: خطأ خاص بالويب في Firestore');
        return fallback;
      }

      // For non-web or non-Firestore errors, rethrow
      if (fallback != null) {
        AppLogger.debug('FirebaseWebErrorHandler: استخدام القيمة الاحتياطية');
        return fallback;
      }

      rethrow;
    }
  }

  /// Handle async Firestore operations with web-specific error handling
  static Future<T?> handleAsyncDocumentAccess<T>(
    String operation,
    Future<T?> Function() accessor, {
    T? fallback,
  }) async {
    try {
      return await accessor();
    } catch (e) {
      AppLogger.error('FirebaseWebErrorHandler: خطأ async في $operation: $e');

      // Check for specific web-related errors
      if (isWeb && _isWebFirestoreError(e)) {
        AppLogger.debug('🌐 FirebaseWebErrorHandler: خطأ async خاص بالويب في Firestore');
        return fallback;
      }

      // For non-web or non-Firestore errors, return fallback or rethrow
      if (fallback != null) {
        AppLogger.debug('FirebaseWebErrorHandler: استخدام القيمة الاحتياطية async');
        return fallback;
      }

      rethrow;
    }
  }

  /// Check if an error is related to web Firestore issues
  static bool _isWebFirestoreError(dynamic error) {
    if (!isWeb) return false;

    final errorString = error.toString().toLowerCase();

    // Common web Firestore error patterns
    return errorString.contains('firestore') ||
        errorString.contains('document') ||
        errorString.contains('collection') ||
        errorString.contains('permission') ||
        errorString.contains('network') ||
        errorString.contains('offline') ||
        errorString.contains('quota') ||
        errorString.contains('cors');
  }

  /// Log web-specific Firebase information
  static void logWebFirebaseInfo() {
    if (isWeb) {
      AppLogger.debug('🌐 Firebase: تشغيل في بيئة الويب');
      AppLogger.debug('🌐 Firebase: قد تحتاج إلى إعدادات خاصة للويب');
    } else {
      AppLogger.debug('📱 Firebase: تشغيل في بيئة الهاتف المحمول');
    }
  }

  /// Handle user authentication state changes with web considerations
  static void handleAuthStateError(dynamic error, String context) {
    AppLogger.error('FirebaseWebErrorHandler: خطأ في حالة المصادقة ($context): $error');

    if (isWeb && _isWebFirestoreError(error)) {
      AppLogger.debug('🌐 FirebaseWebErrorHandler: خطأ مصادقة خاص بالويب');
      AppLogger.debug(
          '💡 FirebaseWebErrorHandler: تحقق من إعدادات CORS وقواعد Firestore');
    }
  }

  /// Safe document existence check for web
  static Future<bool> safeDocumentExists(
    Future<bool> Function() checker,
    String documentPath,
  ) async {
    try {
      return await checker();
    } catch (e) {
      AppLogger.debug(
          '❌ FirebaseWebErrorHandler: خطأ في فحص وجود المستند $documentPath: $e');

      if (isWeb && _isWebFirestoreError(e)) {
        AppLogger.debug(
            '🌐 FirebaseWebErrorHandler: افتراض عدم وجود المستند بسبب خطأ الويب');
        return false;
      }

      // For non-web errors, assume document doesn't exist to be safe
      return false;
    }
  }

  /// Safe document data retrieval for web
  static Future<Map<String, dynamic>?> safeGetDocumentData(
    Future<Map<String, dynamic>?> Function() getter,
    String documentPath,
  ) async {
    try {
      return await getter();
    } catch (e) {
      AppLogger.debug(
          '❌ FirebaseWebErrorHandler: خطأ في جلب بيانات المستند $documentPath: $e');

      if (isWeb && _isWebFirestoreError(e)) {
        AppLogger.debug('🌐 FirebaseWebErrorHandler: إرجاع null بسبب خطأ الويب');
        return null;
      }

      // For non-web errors, return null to be safe
      return null;
    }
  }
}
