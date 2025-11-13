import 'package:flutter/material.dart';
import 'responsive_helper.dart';

/// تحسينات واجهة المستخدم للهواتف المحمولة
class MobileUIImprovements {
  /// الحصول على حجم النص المناسب للجوال
  static double getTextSize(
    BuildContext context, {
    double mobileSize = 14,
    double tabletSize = 16,
    double desktopSize = 18,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return mobileSize;
      case DeviceType.tablet:
        return tabletSize;
      case DeviceType.desktop:
        return desktopSize;
    }
  }

  /// الحصول على حجم الأيقونة المناسب للجوال
  static double getIconSize(
    BuildContext context, {
    double mobileSize = 20,
    double tabletSize = 24,
    double desktopSize = 28,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return mobileSize;
      case DeviceType.tablet:
        return tabletSize;
      case DeviceType.desktop:
        return desktopSize;
    }
  }

  /// الحصول على padding مناسب للجوال
  static EdgeInsets getPadding(
    BuildContext context, {
    EdgeInsets? mobile,
    EdgeInsets? tablet,
    EdgeInsets? desktop,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return mobile ?? const EdgeInsets.all(12);
      case DeviceType.tablet:
        return tablet ?? const EdgeInsets.all(16);
      case DeviceType.desktop:
        return desktop ?? const EdgeInsets.all(20);
    }
  }

  /// الحصول على margin مناسب للجوال
  static EdgeInsets getMargin(
    BuildContext context, {
    EdgeInsets? mobile,
    EdgeInsets? tablet,
    EdgeInsets? desktop,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return mobile ?? const EdgeInsets.all(8);
      case DeviceType.tablet:
        return tablet ?? const EdgeInsets.all(12);
      case DeviceType.desktop:
        return desktop ?? const EdgeInsets.all(16);
    }
  }

  /// الحصول على ارتفاع الزر المناسب للجوال
  static double getButtonHeight(
    BuildContext context, {
    double mobileHeight = 44,
    double tabletHeight = 48,
    double desktopHeight = 52,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return mobileHeight;
      case DeviceType.tablet:
        return tabletHeight;
      case DeviceType.desktop:
        return desktopHeight;
    }
  }

  /// الحصول على عدد الأعمدة المناسب للشبكة
  static int getGridColumns(
    BuildContext context, {
    int mobileColumns = 1,
    int tabletColumns = 2,
    int desktopColumns = 3,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    switch (deviceType) {
      case DeviceType.mobile:
        return mobileColumns;
      case DeviceType.tablet:
        return tabletColumns;
      case DeviceType.desktop:
        return desktopColumns;
    }
  }

  /// بناء AppBar محسن للجوال
  static PreferredSizeWidget buildMobileAppBar(
    BuildContext context, {
    required String title,
    List<Widget>? actions,
    Widget? leading,
    Color? backgroundColor,
    Color? foregroundColor,
    bool centerTitle = true,
    double? elevation,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    final isMobile = deviceType == DeviceType.mobile;

    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          fontSize: isMobile ? 18 : 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      centerTitle: centerTitle,
      elevation: elevation ?? (isMobile ? 2 : 4),
      leading: leading,
      actions: actions?.map((action) {
        // تصغير الأزرار في الـ AppBar للجوال
        if (action is IconButton && isMobile) {
          return IconButton(
            onPressed: action.onPressed,
            icon: action.icon,
            iconSize: 20,
            padding: const EdgeInsets.all(8),
          );
        }
        return action;
      }).toList(),
    );
  }

  /// بناء بطاقة محسنة للجوال
  static Widget buildMobileCard(
    BuildContext context, {
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    double? elevation,
    Color? backgroundColor,
    BorderRadius? borderRadius,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    final isMobile = deviceType == DeviceType.mobile;

    return Card(
      margin: margin ??
          (isMobile
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
              : const EdgeInsets.all(8)),
      elevation: elevation ?? (isMobile ? 2 : 4),
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(isMobile ? 8 : 12),
      ),
      child: Padding(
        padding: padding ??
            (isMobile ? const EdgeInsets.all(12) : const EdgeInsets.all(16)),
        child: child,
      ),
    );
  }

  /// بناء زر محسن للجوال
  static Widget buildMobileButton(
    BuildContext context, {
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isFullWidth = false,
    bool isOutlined = false,
  }) {
    final deviceType = ResponsiveHelper.getDeviceType(context);
    final isMobile = deviceType == DeviceType.mobile;

    final buttonHeight = isMobile ? 44.0 : 48.0;
    final buttonPadding = isMobile
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 24, vertical: 12);

    Widget button;

    if (icon != null) {
      if (isOutlined) {
        button = OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: isMobile ? 18 : 20),
          label: Text(text),
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, buttonHeight),
            padding: buttonPadding,
            foregroundColor: foregroundColor,
          ),
        );
      } else {
        button = ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: isMobile ? 18 : 20),
          label: Text(text),
          style: ElevatedButton.styleFrom(
            minimumSize: Size(0, buttonHeight),
            padding: buttonPadding,
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
          ),
        );
      }
    } else {
      if (isOutlined) {
        button = OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, buttonHeight),
            padding: buttonPadding,
            foregroundColor: foregroundColor,
          ),
          child: Text(text),
        );
      } else {
        button = ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(0, buttonHeight),
            padding: buttonPadding,
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
          ),
          child: Text(text),
        );
      }
    }

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }

  /// بناء شبكة محسنة للجوال
  static Widget buildMobileGrid(
    BuildContext context, {
    required List<Widget> children,
    int? mobileColumns,
    int? tabletColumns,
    int? desktopColumns,
    double spacing = 12,
    double runSpacing = 12,
    double childAspectRatio = 1.0,
  }) {
    final columns = getGridColumns(
      context,
      mobileColumns: mobileColumns ?? 1,
      tabletColumns: tabletColumns ?? 2,
      desktopColumns: desktopColumns ?? 3,
    );

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: runSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
    );
  }

  /// فحص ما إذا كان الجهاز جوال
  static bool isMobile(BuildContext context) {
    return ResponsiveHelper.getDeviceType(context) == DeviceType.mobile;
  }

  /// فحص ما إذا كان الجهاز تابلت
  static bool isTablet(BuildContext context) {
    return ResponsiveHelper.getDeviceType(context) == DeviceType.tablet;
  }

  /// فحص ما إذا كان الجهاز سطح مكتب
  static bool isDesktop(BuildContext context) {
    return ResponsiveHelper.getDeviceType(context) == DeviceType.desktop;
  }
}
