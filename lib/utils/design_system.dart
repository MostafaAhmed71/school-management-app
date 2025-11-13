import 'package:flutter/material.dart';

/// نظام التصميم المتقدم للتطبيق
class DesignSystem {
  // الألوان الأساسية - مستوحاة من Material Design 3
  static const Color primarySeed = Color(0xFF2E7D32);

  // مجموعة الألوان الأساسية - أزرق وأبيض بسيط وأنيق
  static const Color primary = Color(0xFF1976D2); // أزرق كلاسيكي
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE3F2FD);
  static const Color onPrimaryContainer = Color(0xFF0D47A1);

  // مجموعة الألوان الثانوية
  static const Color secondary = Color(0xFF42A5F5); // أزرق فاتح
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE1F5FE);
  static const Color onSecondaryContainer = Color(0xFF01579B);

  // مجموعة الألوان الثالثية
  static const Color tertiary = Color(0xFF90CAF9); // أزرق أفتح
  static const Color onTertiary = Color(0xFF0D47A1);
  static const Color tertiaryContainer = Color(0xFFE3F2FD);
  static const Color onTertiaryContainer = Color(0xFF0D47A1);

  // ألوان الخطأ
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);

  // ألوان السطح - أبيض نظيف وبسيط
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF000000);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color onSurfaceVariant = Color(0xFF000000);
  static const Color inverseSurface = Color(0xFF212121);
  static const Color onInverseSurface = Color(0xFFFFFFFF);

  // ألوان الخلفية
  static const Color background = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF212121);

  // ألوان الحدود والخطوط
  static const Color outline = Color(0xFFE0E0E0);
  static const Color outlineVariant = Color(0xFFF5F5F5);

  // ألوان الظل والتراكب
  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);

  // ألوان مخصصة للتطبيق التعليمي
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // ألوان مسطحة بدلاً من التدرجات - تصميم بسيط وأنيق
  static const Color primaryFlat = primary;
  static const Color secondaryFlat = secondary;
  static const Color accentFlat = tertiary;

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8F9FA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // الظلال المتقدمة
  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0x14000000),
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elevation3 = [
    BoxShadow(
      color: Color(0x1F000000),
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elevation4 = [
    BoxShadow(
      color: Color(0x29000000),
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elevation5 = [
    BoxShadow(
      color: Color(0x33000000),
      offset: Offset(0, 12),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  // أنصاف الأقطار
  static const double radius4 = 4.0;
  static const double radius8 = 8.0;
  static const double radius12 = 12.0;
  static const double radius16 = 16.0;
  static const double radius20 = 20.0;
  static const double radius24 = 24.0;
  static const double radius28 = 28.0;
  static const double radius32 = 32.0;

  // المسافات - نظام 8pt grid
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;
  static const double space40 = 40.0;
  static const double space48 = 48.0;
  static const double space56 = 56.0;
  static const double space64 = 64.0;

  // أحجام الأيقونات
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXLarge = 48.0;

  // أحجام الصور الرمزية
  static const double avatarSmall = 32.0;
  static const double avatarMedium = 48.0;
  static const double avatarLarge = 64.0;
  static const double avatarXLarge = 96.0;

  // أحجام الأزرار
  static const double buttonHeightSmall = 32.0;
  static const double buttonHeightMedium = 40.0;
  static const double buttonHeightLarge = 48.0;
  static const double buttonHeightXLarge = 56.0;

  // أنماط النصوص المتقدمة
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 48,
    fontWeight: FontWeight.w700, // أكثر جرأة
    height: 1.1,
    letterSpacing: -0.5,
    color: onSurface,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 36,
    fontWeight: FontWeight.w600,
    height: 1.15,
    letterSpacing: -0.25,
    color: onSurface,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: onSurface,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 24,
    fontWeight: FontWeight.w600, // أكثر وضوحاً
    height: 1.3,
    letterSpacing: 0,
    color: onSurface,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
    color: onSurface,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
    color: onSurface,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 18,
    fontWeight: FontWeight.w600, // أكثر بروزاً
    height: 1.4,
    letterSpacing: 0,
    color: onSurface,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 16,
    fontWeight: FontWeight.w600, // أكثر وضوحاً
    height: 1.45,
    letterSpacing: 0.1,
    color: onSurface,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
    color: onSurface,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 14,
    fontWeight: FontWeight.w600, // أكثر وضوحاً للتسميات
    height: 1.4,
    letterSpacing: 0.1,
    color: onSurface,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0.3,
    color: onSurfaceVariant,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.3,
    color: onSurfaceVariant,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6, // ارتفاع أفضل للقراءة
    letterSpacing: 0.1,
    color: onSurface,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    letterSpacing: 0.1,
    color: onSurface,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.2,
    color: onSurfaceVariant,
  );
}
