import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// مساعد للتصميم المتجاوب
class ResponsiveHelper {
  /// فحص ما إذا كان التطبيق يعمل على الويب
  static bool get isWeb => kIsWeb;

  /// فحص ما إذا كان التطبيق يعمل على الهاتف
  static bool get isMobile => !kIsWeb;

  /// الحصول على نوع الجهاز بناءً على عرض الشاشة
  static DeviceType getDeviceType(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 600) {
      return DeviceType.mobile;
    } else if (screenWidth < 1200) {
      return DeviceType.tablet;
    } else {
      return DeviceType.desktop;
    }
  }

  /// الحصول على العرض الأقصى للحاوية على الويب
  static double getMaxWidth(BuildContext context) {
    if (!isWeb) return double.infinity;

    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth > 1600) {
      return 1400; // حد أقصى للشاشات الكبيرة جداً
    } else if (screenWidth > 1200) {
      return 1100; // شاشات سطح المكتب
    } else if (screenWidth > 800) {
      return screenWidth * 0.90; // 90% من عرض الشاشة للتابلت
    } else {
      return screenWidth * 0.95; // 95% من عرض الشاشة للهاتف
    }
  }

  /// الحصول على padding مناسب للجهاز
  static EdgeInsets getScreenPadding(BuildContext context) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return const EdgeInsets.all(16);
      case DeviceType.tablet:
        return const EdgeInsets.all(24);
      case DeviceType.desktop:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
    }
  }

  /// الحصول على حجم الخط المناسب
  static double getFontSize(BuildContext context, FontSizeType type) {
    final deviceType = getDeviceType(context);

    switch (type) {
      case FontSizeType.small:
        return deviceType == DeviceType.mobile ? 12 : 14;
      case FontSizeType.medium:
        return deviceType == DeviceType.mobile ? 14 : 16;
      case FontSizeType.large:
        return deviceType == DeviceType.mobile ? 16 : 18;
      case FontSizeType.title:
        return deviceType == DeviceType.mobile ? 20 : 24;
      case FontSizeType.heading:
        return deviceType == DeviceType.mobile ? 24 : 28;
    }
  }

  /// الحصول على عدد الأعمدة في Grid
  static int getGridColumns(BuildContext context) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return 1;
      case DeviceType.tablet:
        return 2;
      case DeviceType.desktop:
        return 3;
    }
  }

  /// widget محسن للويب
  static Widget buildWebOptimized({
    required BuildContext context,
    required Widget child,
    bool centerContent = true,
  }) {
    if (!isWeb) return child;

    return Center(
      child: Container(
        width: getMaxWidth(context),
        padding: getScreenPadding(context),
        child: centerContent ? Center(child: child) : child,
      ),
    );
  }

  /// بناء layout متجاوب
  static Widget buildResponsiveLayout({
    required BuildContext context,
    Widget? mobile,
    Widget? tablet,
    Widget? desktop,
    required Widget fallback,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobile ?? fallback;
      case DeviceType.tablet:
        return tablet ?? mobile ?? fallback;
      case DeviceType.desktop:
        return desktop ?? tablet ?? mobile ?? fallback;
    }
  }
}

/// أنواع الأجهزة
enum DeviceType {
  mobile,
  tablet,
  desktop,
}

/// أحجام الخطوط
enum FontSizeType {
  small,
  medium,
  large,
  title,
  heading,
}

/// Widget للحاوية المتجاوبة
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final bool centerContent;
  final EdgeInsets? padding;
  final double? maxWidth;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.centerContent = true,
    this.padding,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveMaxWidth = maxWidth ?? ResponsiveHelper.getMaxWidth(context);
    final effectivePadding =
        padding ?? ResponsiveHelper.getScreenPadding(context);

    if (!ResponsiveHelper.isWeb) {
      return Padding(
        padding: effectivePadding,
        child: child,
      );
    }

    return Center(
      child: Container(
        width: effectiveMaxWidth,
        padding: effectivePadding,
        child: centerContent ? child : child,
      ),
    );
  }
}

/// Widget للنص المتجاوب
class ResponsiveText extends StatelessWidget {
  final String text;
  final FontSizeType sizeType;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ResponsiveText(
    this.text, {
    super.key,
    this.sizeType = FontSizeType.medium,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = ResponsiveHelper.getFontSize(context, sizeType);

    return Text(
      text,
      style: (style ?? const TextStyle()).copyWith(fontSize: fontSize),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textDirection: TextDirection.rtl,
    );
  }
}

/// Wrapper شامل لجعل جميع الشاشات متجاوبة
class ResponsiveWrapper extends StatelessWidget {
  final Widget child;

  const ResponsiveWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!ResponsiveHelper.isWeb) {
      return child;
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey[100], // خلفية للويب
      child: Center(
        child: Container(
          width: ResponsiveHelper.getMaxWidth(context),
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}

/// Mixin لإضافة الاستجابة للشاشات
mixin ResponsiveMixin<T extends StatefulWidget> on State<T> {
  /// الحصول على padding متجاوب
  EdgeInsets get responsivePadding =>
      ResponsiveHelper.getScreenPadding(context);

  /// الحصول على نوع الجهاز
  DeviceType get deviceType => ResponsiveHelper.getDeviceType(context);

  /// فحص ما إذا كان الجهاز هاتف
  bool get isMobile => deviceType == DeviceType.mobile;

  /// فحص ما إذا كان الجهاز تابلت
  bool get isTablet => deviceType == DeviceType.tablet;

  /// فحص ما إذا كان الجهاز سطح مكتب
  bool get isDesktop => deviceType == DeviceType.desktop;

  /// بناء widget متجاوب
  Widget buildResponsive({
    Widget? mobile,
    Widget? tablet,
    Widget? desktop,
    required Widget fallback,
  }) {
    return ResponsiveHelper.buildResponsiveLayout(
      context: context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      fallback: fallback,
    );
  }
}

/// نظام تصميم متجاوب للجداول
class ResponsiveTableDesign {
  /// الحصول على عرض الجدول المناسب للشاشة
  static double getTableWidth(BuildContext context) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    final screenWidth = MediaQuery.of(context).size.width;

    switch (deviceType) {
      case DeviceType.mobile:
        return screenWidth - 16; // مع هوامش صغيرة
      case DeviceType.tablet:
        return screenWidth - 32;
      case DeviceType.desktop:
        return screenWidth - 64;
    }
  }

  /// الحصول على ارتفاع خلية الجدول
  static double getCellHeight(BuildContext context) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return 50.0;
      case DeviceType.tablet:
        return 60.0;
      case DeviceType.desktop:
        return 70.0;
    }
  }

  /// الحصول على حجم الخط للجدول
  static double getTableFontSize(BuildContext context) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return 11.0;
      case DeviceType.tablet:
        return 13.0;
      case DeviceType.desktop:
        return 14.0;
    }
  }

  /// الحصول على padding للخلايا
  static EdgeInsets getCellPadding(BuildContext context) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return const EdgeInsets.symmetric(horizontal: 2, vertical: 6);
      case DeviceType.tablet:
        return const EdgeInsets.symmetric(horizontal: 6, vertical: 8);
      case DeviceType.desktop:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 10);
    }
  }

  /// الحصول على عرض الأعمدة للجدول الأسبوعي
  static Map<int, TableColumnWidth> getWeeklyTableColumnWidths(
      BuildContext context) {
    final deviceType = ResponsiveHelper.getDeviceType(context);

    if (deviceType == DeviceType.mobile) {
      return const {
        0: FixedColumnWidth(40), // عمود الحصة أصغر للهاتف
        1: FlexColumnWidth(1.0),
        2: FlexColumnWidth(1.0),
        3: FlexColumnWidth(1.0),
        4: FlexColumnWidth(1.0),
        5: FlexColumnWidth(1.0),
      };
    } else {
      return const {
        0: FixedColumnWidth(60),
        1: FlexColumnWidth(1.0),
        2: FlexColumnWidth(1.0),
        3: FlexColumnWidth(1.0),
        4: FlexColumnWidth(1.0),
        5: FlexColumnWidth(1.0),
      };
    }
  }

  /// تصميم حدود الجدول
  static TableBorder getTableBorder(BuildContext context) {
    return TableBorder.all(
      color: Colors.grey[300]!,
      width: 1,
    );
  }

  /// تصميم رأس الجدول
  static BoxDecoration getHeaderDecoration(BuildContext context) {
    return const BoxDecoration(
      color: Color(0xFF124586),
    );
  }

  /// تصميم صفوف الجدول
  static BoxDecoration getRowDecoration(BuildContext context, int index) {
    return BoxDecoration(
      color: index % 2 == 0 ? Colors.grey[50] : Colors.white,
    );
  }

  /// نمط النص للرأس
  static TextStyle getHeaderTextStyle(BuildContext context) {
    return TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: getTableFontSize(context),
      color: Colors.white,
    );
  }

  /// نمط النص للخلايا
  static TextStyle getCellTextStyle(BuildContext context) {
    return TextStyle(
      fontSize: getTableFontSize(context),
      color: Colors.black87,
    );
  }

  /// نمط النص لرقم الحصة
  static TextStyle getPeriodTextStyle(BuildContext context) {
    return TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: getTableFontSize(context),
      color: const Color(0xFF124586),
    );
  }
}
