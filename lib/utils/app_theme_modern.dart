import 'package:flutter/material.dart';
import 'design_system.dart';

/// ثيم التطبيق الحديث المحسن
class ModernAppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // نظام الألوان
      colorScheme: const ColorScheme.light(
        primary: DesignSystem.primary,
        onPrimary: DesignSystem.onPrimary,
        primaryContainer: DesignSystem.primaryContainer,
        onPrimaryContainer: DesignSystem.onPrimaryContainer,
        secondary: DesignSystem.secondary,
        onSecondary: DesignSystem.onSecondary,
        secondaryContainer: DesignSystem.secondaryContainer,
        onSecondaryContainer: DesignSystem.onSecondaryContainer,
        tertiary: DesignSystem.tertiary,
        onTertiary: DesignSystem.onTertiary,
        tertiaryContainer: DesignSystem.tertiaryContainer,
        onTertiaryContainer: DesignSystem.onTertiaryContainer,
        error: DesignSystem.error,
        onError: DesignSystem.onError,
        errorContainer: DesignSystem.errorContainer,
        onErrorContainer: DesignSystem.onErrorContainer,
        surface: DesignSystem.surface,
        onSurface: DesignSystem.onSurface,
        surfaceContainerHighest: DesignSystem.surfaceVariant,
        onSurfaceVariant: DesignSystem.onSurfaceVariant,
        outline: DesignSystem.outline,
        outlineVariant: DesignSystem.outlineVariant,
      ),

      // أنماط النصوص
      textTheme: const TextTheme(
        displayLarge: DesignSystem.displayLarge,
        displayMedium: DesignSystem.displayMedium,
        displaySmall: DesignSystem.displaySmall,
        headlineLarge: DesignSystem.headlineLarge,
        headlineMedium: DesignSystem.headlineMedium,
        headlineSmall: DesignSystem.headlineSmall,
        titleLarge: DesignSystem.titleLarge,
        titleMedium: DesignSystem.titleMedium,
        titleSmall: DesignSystem.titleSmall,
        labelLarge: DesignSystem.labelLarge,
        labelMedium: DesignSystem.labelMedium,
        labelSmall: DesignSystem.labelSmall,
        bodyLarge: DesignSystem.bodyLarge,
        bodyMedium: DesignSystem.bodyMedium,
        bodySmall: DesignSystem.bodySmall,
      ),

      // شريط التطبيق
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: DesignSystem.primary,
        foregroundColor: DesignSystem.onPrimary,
        titleTextStyle: DesignSystem.headlineLarge.copyWith(
          color: DesignSystem.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(
          color: DesignSystem.onPrimary,
          size: DesignSystem.iconMedium,
        ),
      ),

      // البطاقات
      cardTheme: CardThemeData(
        elevation: 2,
        color: DesignSystem.surface,
        shadowColor: DesignSystem.shadow.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius16),
        ),
        margin: const EdgeInsets.all(DesignSystem.space8),
      ),

      // الأزرار المرفوعة
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DesignSystem.primary,
          foregroundColor: DesignSystem.onPrimary,
          elevation: 2,
          shadowColor: DesignSystem.primary.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radius12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.space24,
            vertical: DesignSystem.space16,
          ),
          textStyle: DesignSystem.labelLarge.copyWith(
            color: DesignSystem.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // الأزرار المحددة
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DesignSystem.primary,
          side: const BorderSide(
            color: DesignSystem.primary,
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radius12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.space24,
            vertical: DesignSystem.space16,
          ),
          textStyle: DesignSystem.labelLarge.copyWith(
            color: DesignSystem.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // الأزرار النصية
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DesignSystem.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radius8),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.space16,
            vertical: DesignSystem.space12,
          ),
          textStyle: DesignSystem.labelLarge.copyWith(
            color: DesignSystem.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // حقول الإدخال
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DesignSystem.surfaceVariant.withValues(alpha: 0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
          borderSide: const BorderSide(
            color: DesignSystem.outline,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
          borderSide: const BorderSide(
            color: DesignSystem.outline,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
          borderSide: const BorderSide(
            color: DesignSystem.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
          borderSide: const BorderSide(
            color: DesignSystem.error,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.space16,
          vertical: DesignSystem.space16,
        ),
        labelStyle: DesignSystem.bodyMedium.copyWith(
          color: DesignSystem.onSurfaceVariant,
        ),
        hintStyle: DesignSystem.bodyMedium.copyWith(
          color: DesignSystem.onSurfaceVariant,
        ),
      ),

      // الرقائق
      chipTheme: ChipThemeData(
        backgroundColor: DesignSystem.surfaceVariant,
        selectedColor: DesignSystem.primaryContainer,
        disabledColor: DesignSystem.surfaceVariant.withValues(alpha: 0.5),
        labelStyle: DesignSystem.labelMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius8),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.space12,
          vertical: DesignSystem.space8,
        ),
      ),

      // شريط التقدم
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DesignSystem.primary,
        linearTrackColor: DesignSystem.surfaceVariant,
        circularTrackColor: DesignSystem.surfaceVariant,
      ),

      // الأيقونات
      iconTheme: const IconThemeData(
        color: DesignSystem.onSurface,
        size: DesignSystem.iconMedium,
      ),

      // الفواصل
      dividerTheme: const DividerThemeData(
        color: DesignSystem.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      // الحوارات
      dialogTheme: DialogThemeData(
        backgroundColor: DesignSystem.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius24),
        ),
        titleTextStyle: DesignSystem.headlineSmall,
        contentTextStyle: DesignSystem.bodyMedium,
      ),

      // القوائم المنسدلة
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: DesignSystem.bodyMedium,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: DesignSystem.surfaceVariant.withValues(alpha: 0.3),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radius12),
          ),
        ),
      ),

      // التبويبات
      tabBarTheme: TabBarThemeData(
        labelColor: DesignSystem.primary,
        unselectedLabelColor: DesignSystem.onSurfaceVariant,
        labelStyle: DesignSystem.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: DesignSystem.labelLarge,
        indicator: BoxDecoration(
          color: DesignSystem.primary,
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),

      // الزر العائم
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: DesignSystem.tertiary,
        foregroundColor: DesignSystem.onTertiary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius16),
        ),
      ),

      // شريط التنقل السفلي
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: DesignSystem.surface,
        selectedItemColor: DesignSystem.primary,
        unselectedItemColor: DesignSystem.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // الخط الافتراضي
      // fontFamily: 'Cairo', // تم تعطيل خط Cairo مؤقتاً
    );
  }

  // ثيم داكن (يمكن إضافته لاحقاً)
  static ThemeData get darkTheme {
    // TODO: إضافة الثيم الداكن
    return lightTheme;
  }
}
