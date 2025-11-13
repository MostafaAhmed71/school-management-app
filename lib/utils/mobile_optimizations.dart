import 'package:flutter/material.dart';

/// تحسينات خاصة بالجوال
class MobileOptimizations {
  
  /// الحصول على padding مناسب للشاشة
  static EdgeInsets getScreenPadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 400) {
      return const EdgeInsets.all(12);
    } else if (screenWidth < 600) {
      return const EdgeInsets.all(16);
    } else {
      return const EdgeInsets.all(20);
    }
  }
  
  /// الحصول على حجم النص المناسب للشاشة
  static double getTextSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 400) {
      return baseSize * 0.9;
    } else if (screenWidth < 600) {
      return baseSize;
    } else {
      return baseSize * 1.1;
    }
  }
  
  /// الحصول على ارتفاع الأزرار المناسب للشاشة
  static double getButtonHeight(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 400) {
      return 44;
    } else if (screenWidth < 600) {
      return 48;
    } else {
      return 52;
    }
  }
  
  /// الحصول على عدد الأعمدة المناسب للشاشة
  static int getGridColumns(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 400) {
      return 1;
    } else if (screenWidth < 600) {
      return 2;
    } else if (screenWidth < 900) {
      return 3;
    } else {
      return 4;
    }
  }
  
  /// الحصول على نسبة العرض إلى الارتفاع للكروت
  static double getCardAspectRatio(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 400) {
      return 2.5;
    } else if (screenWidth < 600) {
      return 1.8;
    } else {
      return 1.5;
    }
  }
  
  /// تحديد ما إذا كانت الشاشة صغيرة
  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < 400;
  }
  
  /// تحديد ما إذا كانت الشاشة متوسطة
  static bool isMediumScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 400 && width < 800;
  }
  
  /// تحديد ما إذا كانت الشاشة كبيرة
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= 800;
  }
  
  /// الحصول على المسافة بين العناصر
  static double getSpacing(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 400) {
      return 8;
    } else if (screenWidth < 600) {
      return 12;
    } else {
      return 16;
    }
  }
}
