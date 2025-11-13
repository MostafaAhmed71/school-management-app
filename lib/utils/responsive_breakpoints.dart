import 'package:flutter/material.dart';

/// نظام نقاط التوقف للتصميم المتجاوب
class ResponsiveBreakpoints {
  // نقاط التوقف الأساسية
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
  static const double largeDesktop = 1600;

  // نقاط توقف مخصصة للتطبيق
  static const double smallMobile = 360;
  static const double largeMobile = 480;
  static const double smallTablet = 768;
  static const double largeTablet = 1024;
  static const double smallDesktop = 1366;
  static const double mediumDesktop = 1440;

  /// تحديد نوع الجهاز بناءً على عرض الشاشة
  static DeviceType getDeviceType(double width) {
    if (width < mobile) {
      return DeviceType.mobile;
    } else if (width < tablet) {
      return DeviceType.tablet;
    } else if (width < desktop) {
      return DeviceType.desktop;
    } else {
      return DeviceType.largeDesktop;
    }
  }

  /// تحديد نوع الجهاز من BuildContext
  static DeviceType getDeviceTypeFromContext(BuildContext context) {
    return getDeviceType(MediaQuery.of(context).size.width);
  }

  /// التحقق من كون الجهاز موبايل
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobile;
  }

  /// التحقق من كون الجهاز تابلت
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobile && width < desktop;
  }

  /// التحقق من كون الجهاز ديسكتوب
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktop;
  }

  /// التحقق من كون الجهاز ديسكتوب كبير
  static bool isLargeDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= largeDesktop;
  }

  /// الحصول على عدد الأعمدة المناسب للشبكة
  static int getGridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobile) {
      return 1; // موبايل: عمود واحد
    } else if (width < tablet) {
      return 2; // تابلت صغير: عمودين
    } else if (width < desktop) {
      return 3; // تابلت كبير: ثلاثة أعمدة
    } else if (width < largeDesktop) {
      return 4; // ديسكتوب: أربعة أعمدة
    } else {
      return 5; // ديسكتوب كبير: خمسة أعمدة
    }
  }

  /// الحصول على عرض الشريط الجانبي
  static double getSidebarWidth(BuildContext context) {
    if (isMobile(context)) {
      return MediaQuery.of(context).size.width * 0.85; // 85% من عرض الشاشة
    } else if (isTablet(context)) {
      return 300; // عرض ثابت للتابلت
    } else {
      return 280; // عرض ثابت للديسكتوب
    }
  }

  /// الحصول على المسافات المناسبة
  static EdgeInsets getScreenPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(32);
    }
  }

  /// الحصول على المسافات بين العناصر
  static double getSpacing(BuildContext context) {
    if (isMobile(context)) {
      return 12;
    } else if (isTablet(context)) {
      return 16;
    } else {
      return 20;
    }
  }

  /// الحصول على حجم الخط المناسب
  static double getFontSize(BuildContext context, FontSizeType type) {
    final deviceType = getDeviceTypeFromContext(context);
    
    switch (type) {
      case FontSizeType.small:
        switch (deviceType) {
          case DeviceType.mobile:
            return 12;
          case DeviceType.tablet:
            return 13;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 14;
        }
      case FontSizeType.medium:
        switch (deviceType) {
          case DeviceType.mobile:
            return 14;
          case DeviceType.tablet:
            return 15;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 16;
        }
      case FontSizeType.large:
        switch (deviceType) {
          case DeviceType.mobile:
            return 16;
          case DeviceType.tablet:
            return 18;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 20;
        }
      case FontSizeType.title:
        switch (deviceType) {
          case DeviceType.mobile:
            return 20;
          case DeviceType.tablet:
            return 24;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 28;
        }
      case FontSizeType.headline:
        switch (deviceType) {
          case DeviceType.mobile:
            return 24;
          case DeviceType.tablet:
            return 28;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 32;
        }
    }
  }

  /// الحصول على ارتفاع العنصر المناسب
  static double getItemHeight(BuildContext context, ItemType type) {
    final deviceType = getDeviceTypeFromContext(context);
    
    switch (type) {
      case ItemType.listTile:
        switch (deviceType) {
          case DeviceType.mobile:
            return 72;
          case DeviceType.tablet:
            return 80;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 88;
        }
      case ItemType.card:
        switch (deviceType) {
          case DeviceType.mobile:
            return 120;
          case DeviceType.tablet:
            return 140;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 160;
        }
      case ItemType.button:
        switch (deviceType) {
          case DeviceType.mobile:
            return 48;
          case DeviceType.tablet:
            return 52;
          case DeviceType.desktop:
          case DeviceType.largeDesktop:
            return 56;
        }
    }
  }

  /// تحديد ما إذا كان يجب إظهار الشريط الجانبي دائماً
  static bool shouldShowPersistentSidebar(BuildContext context) {
    return isDesktop(context);
  }

  /// تحديد ما إذا كان يجب استخدام BottomNavigationBar
  static bool shouldUseBottomNavigation(BuildContext context) {
    return isMobile(context);
  }

  /// تحديد ما إذا كان يجب استخدام TabBar
  static bool shouldUseTabBar(BuildContext context) {
    return isTablet(context) || isDesktop(context);
  }
}

/// أنواع الأجهزة
enum DeviceType {
  mobile,
  tablet,
  desktop,
  largeDesktop,
}

/// أنواع أحجام الخط
enum FontSizeType {
  small,
  medium,
  large,
  title,
  headline,
}

/// أنواع العناصر
enum ItemType {
  listTile,
  card,
  button,
}

/// مساعد للحصول على معلومات الجهاز
class DeviceInfo {
  final DeviceType type;
  final double width;
  final double height;
  final bool isPortrait;
  final bool isLandscape;

  DeviceInfo({
    required this.type,
    required this.width,
    required this.height,
    required this.isPortrait,
    required this.isLandscape,
  });

  factory DeviceInfo.fromContext(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    
    return DeviceInfo(
      type: ResponsiveBreakpoints.getDeviceType(size.width),
      width: size.width,
      height: size.height,
      isPortrait: orientation == Orientation.portrait,
      isLandscape: orientation == Orientation.landscape,
    );
  }
}
