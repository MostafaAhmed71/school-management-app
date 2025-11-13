import 'package:flutter/material.dart';

/// إعدادات خاصة للنص العربي لضمان العرض الصحيح
class ArabicTextConfig {
  
  /// الخط الافتراضي للنص العربي
  static const String defaultFontFamily = 'Cairo';
  
  /// خطوط احتياطية للنص العربي
  static const List<String> fallbackFonts = ['Arial', 'sans-serif'];
  
  /// إنشاء TextStyle محسن للنص العربي
  static TextStyle createArabicTextStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    String? fontFamily,
  }) {
    return TextStyle(
      fontSize: fontSize ?? 16,
      fontWeight: fontWeight ?? FontWeight.normal,
      color: color ?? Colors.black,
      fontFamily: fontFamily ?? defaultFontFamily,
      fontFamilyFallback: fallbackFonts,
      height: height ?? 1.4,
      textBaseline: TextBaseline.alphabetic,
    );
  }
  
  /// Widget محسن للنص العربي
  static Widget buildArabicText(
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return Text(
      text,
      style: style ?? createArabicTextStyle(),
      textAlign: textAlign ?? TextAlign.right,
      textDirection: TextDirection.rtl,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
  
  /// إعدادات خاصة للعناوين العربية
  static TextStyle get titleStyle => createArabicTextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    height: 1.3,
  );
  
  /// إعدادات خاصة للعناوين الفرعية العربية
  static TextStyle get subtitleStyle => createArabicTextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: Colors.white.withValues(alpha: 0.9),
    height: 1.4,
  );
  
  /// إعدادات خاصة للوصف العربي
  static TextStyle get descriptionStyle => createArabicTextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.white.withValues(alpha: 0.8),
    height: 1.5,
  );
  
  /// إعدادات خاصة للنص العادي العربي
  static TextStyle get bodyStyle => createArabicTextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.black87,
    height: 1.4,
  );
  
  /// إعدادات خاصة للنص الصغير العربي
  static TextStyle get captionStyle => createArabicTextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: Colors.grey[600],
    height: 1.3,
  );
  
  /// تحقق من صحة عرض النص العربي
  static bool isArabicTextDisplayedCorrectly(String text) {
    // فحص بسيط للتأكد من وجود أحرف عربية
    final arabicRegex = RegExp(r'[\u0600-\u06FF]');
    return arabicRegex.hasMatch(text);
  }
  
  /// إصلاح مشاكل عرض النص العربي
  static String fixArabicTextDisplay(String text) {
    // إزالة أي أحرف غير مرغوب فيها قد تؤثر على العرض
    return text
        .replaceAll('\u200E', '') // Left-to-Right Mark
        .replaceAll('\u200F', '') // Right-to-Left Mark
        .replaceAll('\u202A', '') // Left-to-Right Embedding
        .replaceAll('\u202B', '') // Right-to-Left Embedding
        .replaceAll('\u202C', '') // Pop Directional Formatting
        .replaceAll('\u202D', '') // Left-to-Right Override
        .replaceAll('\u202E', '') // Right-to-Left Override
        .trim();
  }
}
