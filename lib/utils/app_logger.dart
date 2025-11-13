import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// نظام تسجيل الأحداث للتطبيق
/// يستخدم developer.log في وضع التطوير ولا يطبع شيئاً في الإنتاج
class AppLogger {
  static const String _appName = 'SchoolManagement';
  
  /// تسجيل معلومات عامة
  static void info(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        message,
        name: _appName,
        level: 800, // INFO level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل تحذيرات
  static void warning(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        message,
        name: _appName,
        level: 900, // WARNING level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل أخطاء
  static void error(String message, {Object? error, StackTrace? stackTrace, String? tag}) {
    if (kDebugMode) {
      developer.log(
        message,
        name: _appName,
        level: 1000, // ERROR level
        error: error,
        stackTrace: stackTrace,
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل أحداث التطوير فقط
  static void debug(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        message,
        name: _appName,
        level: 700, // DEBUG level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل نجاح العمليات
  static void success(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        '✅ $message',
        name: _appName,
        level: 800, // INFO level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل بداية العمليات
  static void start(String operation, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        '🔄 بدء: $operation',
        name: _appName,
        level: 700, // DEBUG level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل انتهاء العمليات
  static void end(String operation, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        '✅ انتهاء: $operation',
        name: _appName,
        level: 700, // DEBUG level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل بيانات المستخدم (مع حماية الخصوصية)
  static void user(String message, {String? userId, String? tag}) {
    if (kDebugMode) {
      final safeUserId = userId?.substring(0, 8) ?? 'unknown';
      developer.log(
        '👤 [$safeUserId] $message',
        name: _appName,
        level: 800, // INFO level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل عمليات Firebase
  static void firebase(String message, {String? collection, String? tag}) {
    if (kDebugMode) {
      final prefix = collection != null ? '🔥 [$collection]' : '🔥';
      developer.log(
        '$prefix $message',
        name: _appName,
        level: 800, // INFO level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل عمليات المصادقة
  static void auth(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        '🔐 $message',
        name: _appName,
        level: 800, // INFO level
        time: DateTime.now(),
      );
    }
  }
  
  /// تسجيل عمليات التصدير
  static void export(String message, {String? tag}) {
    if (kDebugMode) {
      developer.log(
        '📤 $message',
        name: _appName,
        level: 800, // INFO level
        time: DateTime.now(),
      );
    }
  }
}
