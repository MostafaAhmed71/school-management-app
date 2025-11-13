import 'package:flutter/foundation.dart';
import 'app_logger.dart';

/// أداة تنظيف الأداء - إزالة رسائل التصحيح في الإنتاج
class PerformanceCleaner {
  
  /// طباعة رسالة تصحيح فقط في وضع التطوير
  static void debugPrint(String message) {
    if (kDebugMode) {
      AppLogger.debug(message);
    }
  }

  /// طباعة رسالة خطأ (تظهر دائماً)
  static void errorPrint(String message) {
    AppLogger.error('ERROR: $message');
  }

  /// طباعة رسالة تحذير (تظهر دائماً)
  static void warningPrint(String message) {
    AppLogger.warning('WARNING: $message');
  }

  /// طباعة رسالة معلومات فقط في وضع التطوير
  static void infoPrint(String message) {
    if (kDebugMode) {
      AppLogger.debug('ℹ️ INFO: $message');
    }
  }

  /// طباعة رسالة نجاح فقط في وضع التطوير
  static void successPrint(String message) {
    if (kDebugMode) {
      AppLogger.success('SUCCESS: $message');
    }
  }

  /// تسجيل أداء العملية
  static void logPerformance(String operation, Duration duration) {
    if (kDebugMode) {
      AppLogger.debug('⏱️ PERFORMANCE: $operation took ${duration.inMilliseconds}ms');
    }
  }

  /// تسجيل إحصائيات
  static void logStats(String title, Map<String, dynamic> stats) {
    if (kDebugMode) {
      AppLogger.debug('📊 STATS: $title');
      stats.forEach((key, value) {
        AppLogger.debug('   $key: $value');
      });
    }
  }
}

/// مساعد قياس الأداء
class PerformanceTimer {
  final String _operation;
  final DateTime _startTime;

  PerformanceTimer(this._operation) : _startTime = DateTime.now();

  /// إنهاء القياس وطباعة النتيجة
  void stop() {
    final duration = DateTime.now().difference(_startTime);
    PerformanceCleaner.logPerformance(_operation, duration);
  }
}

/// مساعد تتبع الذاكرة
class MemoryTracker {
  static void logMemoryUsage(String context) {
    if (kDebugMode) {
      // في Flutter Web، معلومات الذاكرة محدودة
      AppLogger.debug('🧠 MEMORY: $context - Memory tracking available in debug mode only');
    }
  }
}

/// مساعد تحسين الاستعلامات
class QueryOptimizer {
  /// تسجيل إحصائيات الاستعلام
  static void logQueryStats({
    required String queryType,
    required int documentsReturned,
    required Duration executionTime,
    Map<String, dynamic>? filters,
  }) {
    if (kDebugMode) {
      AppLogger.debug('🔍 QUERY: $queryType');
      AppLogger.debug('   Documents: $documentsReturned');
      AppLogger.debug('   Time: ${executionTime.inMilliseconds}ms');
      if (filters != null) {
        AppLogger.debug('   Filters: $filters');
      }
    }
  }

  /// تحذير من الاستعلامات البطيئة
  static void warnSlowQuery({
    required String queryType,
    required Duration executionTime,
    int threshold = 1000, // milliseconds
  }) {
    if (executionTime.inMilliseconds > threshold) {
      PerformanceCleaner.warningPrint(
        'Slow query detected: $queryType took ${executionTime.inMilliseconds}ms'
      );
    }
  }
}

/// مساعد تحسين التخزين المؤقت
class CacheOptimizer {
  /// تسجيل إحصائيات التخزين المؤقت
  static void logCacheStats({
    required String cacheType,
    required int hits,
    required int misses,
    required int totalSize,
  }) {
    if (kDebugMode) {
      final hitRate = hits / (hits + misses) * 100;
      AppLogger.debug('💾 CACHE: $cacheType');
      AppLogger.debug('   Hit rate: ${hitRate.toStringAsFixed(1)}%');
      AppLogger.debug('   Total size: $totalSize items');
    }
  }

  /// تحذير من انخفاض كفاءة التخزين المؤقت
  static void warnLowCacheEfficiency({
    required String cacheType,
    required double hitRate,
    double threshold = 70.0,
  }) {
    if (hitRate < threshold) {
      PerformanceCleaner.warningPrint(
        'Low cache efficiency: $cacheType hit rate is ${hitRate.toStringAsFixed(1)}%'
      );
    }
  }
}

/// مساعد مراقبة الشبكة
class NetworkMonitor {
  /// تسجيل طلبات الشبكة
  static void logNetworkRequest({
    required String endpoint,
    required String method,
    required Duration responseTime,
    required int statusCode,
  }) {
    if (kDebugMode) {
      AppLogger.debug('🌐 NETWORK: $method $endpoint');
      AppLogger.debug('   Status: $statusCode');
      AppLogger.debug('   Time: ${responseTime.inMilliseconds}ms');
    }
  }

  /// تحذير من الطلبات البطيئة
  static void warnSlowNetwork({
    required String endpoint,
    required Duration responseTime,
    int threshold = 2000, // milliseconds
  }) {
    if (responseTime.inMilliseconds > threshold) {
      PerformanceCleaner.warningPrint(
        'Slow network request: $endpoint took ${responseTime.inMilliseconds}ms'
      );
    }
  }
}

/// مساعد تحسين واجهة المستخدم
class UIOptimizer {
  /// تسجيل أداء الرسم
  static void logRenderPerformance({
    required String widget,
    required Duration buildTime,
  }) {
    if (kDebugMode) {
      AppLogger.debug('🎨 UI: $widget build time: ${buildTime.inMilliseconds}ms');
    }
  }

  /// تحذير من الرسم البطيء
  static void warnSlowRender({
    required String widget,
    required Duration buildTime,
    int threshold = 16, // milliseconds (60fps)
  }) {
    if (buildTime.inMilliseconds > threshold) {
      PerformanceCleaner.warningPrint(
        'Slow render: $widget took ${buildTime.inMilliseconds}ms (target: ${threshold}ms)'
      );
    }
  }
}

/// مساعد تحليل الأداء الشامل
class PerformanceAnalyzer {
  static final Map<String, List<Duration>> _operationTimes = {};

  /// تسجيل وقت العملية
  static void recordOperation(String operation, Duration time) {
    _operationTimes.putIfAbsent(operation, () => []);
    _operationTimes[operation]!.add(time);
  }

  /// الحصول على إحصائيات الأداء
  static Map<String, Map<String, dynamic>> getPerformanceStats() {
    final stats = <String, Map<String, dynamic>>{};
    
    _operationTimes.forEach((operation, times) {
      if (times.isNotEmpty) {
        final totalMs = times.map((t) => t.inMilliseconds).reduce((a, b) => a + b);
        final avgMs = totalMs / times.length;
        final maxMs = times.map((t) => t.inMilliseconds).reduce((a, b) => a > b ? a : b);
        final minMs = times.map((t) => t.inMilliseconds).reduce((a, b) => a < b ? a : b);
        
        stats[operation] = {
          'count': times.length,
          'average_ms': avgMs.round(),
          'max_ms': maxMs,
          'min_ms': minMs,
          'total_ms': totalMs,
        };
      }
    });
    
    return stats;
  }

  /// طباعة تقرير الأداء
  static void printPerformanceReport() {
    if (kDebugMode) {
      final stats = getPerformanceStats();
      AppLogger.debug('📈 PERFORMANCE REPORT:');
      stats.forEach((operation, data) {
        AppLogger.debug('   $operation:');
        AppLogger.debug('     Count: ${data['count']}');
        AppLogger.debug('     Average: ${data['average_ms']}ms');
        AppLogger.debug('     Range: ${data['min_ms']}-${data['max_ms']}ms');
      });
    }
  }

  /// مسح الإحصائيات
  static void clearStats() {
    _operationTimes.clear();
  }
}
