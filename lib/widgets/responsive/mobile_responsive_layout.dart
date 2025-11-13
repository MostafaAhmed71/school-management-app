import 'package:flutter/material.dart';
import '../../utils/responsive_breakpoints.dart';

/// تخطيط متجاوب محسن للهواتف المحمولة
class MobileResponsiveLayout extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final bool enableSafeArea;
  final Color? backgroundColor;

  const MobileResponsiveLayout({
    super.key,
    required this.child,
    this.padding,
    this.enableSafeArea = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    Widget content = child;

    // إضافة padding مناسب للجوال
    if (deviceInfo.type == DeviceType.mobile) {
      content = Padding(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: content,
      );
    } else {
      content = Padding(
        padding: padding ?? ResponsiveBreakpoints.getScreenPadding(context),
        child: content,
      );
    }

    if (enableSafeArea) {
      content = SafeArea(child: content);
    }

    if (backgroundColor != null) {
      content = Container(
        color: backgroundColor,
        child: content,
      );
    }

    return content;
  }
}

/// شبكة متجاوبة محسنة للجوال
class MobileResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;
  final double childAspectRatio;

  const MobileResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.spacing = 12,
    this.runSpacing = 12,
    this.childAspectRatio = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    int columns;
    switch (deviceInfo.type) {
      case DeviceType.mobile:
        columns = mobileColumns;
        break;
      case DeviceType.tablet:
        columns = tabletColumns;
        break;
      case DeviceType.desktop:
      case DeviceType.largeDesktop:
        columns = desktopColumns;
        break;
    }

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
}

/// بطاقة متجاوبة للجوال
class MobileResponsiveCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? elevation;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;

  const MobileResponsiveCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.elevation,
    this.backgroundColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    EdgeInsets cardPadding;
    EdgeInsets cardMargin;
    double cardElevation;

    if (deviceInfo.type == DeviceType.mobile) {
      cardPadding = padding ?? const EdgeInsets.all(12);
      cardMargin =
          margin ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
      cardElevation = elevation ?? 2;
    } else {
      cardPadding = padding ?? const EdgeInsets.all(16);
      cardMargin = margin ?? const EdgeInsets.all(8);
      cardElevation = elevation ?? 4;
    }

    return Card(
      margin: cardMargin,
      elevation: cardElevation,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: Padding(
        padding: cardPadding,
        child: child,
      ),
    );
  }
}

/// نص متجاوب للجوال
class MobileResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool isTitle;
  final bool isSubtitle;
  final bool isBody;

  const MobileResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.isTitle = false,
    this.isSubtitle = false,
    this.isBody = false,
  });

  const MobileResponsiveText.title(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : isTitle = true,
        isSubtitle = false,
        isBody = false;

  const MobileResponsiveText.subtitle(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : isTitle = false,
        isSubtitle = true,
        isBody = false;

  const MobileResponsiveText.body(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : isTitle = false,
        isSubtitle = false,
        isBody = true;

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);
    final theme = Theme.of(context);

    TextStyle baseStyle;

    if (isTitle) {
      baseStyle = deviceInfo.type == DeviceType.mobile
          ? theme.textTheme.titleMedium ?? const TextStyle()
          : theme.textTheme.titleLarge ?? const TextStyle();
    } else if (isSubtitle) {
      baseStyle = deviceInfo.type == DeviceType.mobile
          ? theme.textTheme.bodyMedium ?? const TextStyle()
          : theme.textTheme.titleMedium ?? const TextStyle();
    } else if (isBody) {
      baseStyle = deviceInfo.type == DeviceType.mobile
          ? theme.textTheme.bodySmall ?? const TextStyle()
          : theme.textTheme.bodyMedium ?? const TextStyle();
    } else {
      baseStyle = theme.textTheme.bodyMedium ?? const TextStyle();
    }

    return Text(
      text,
      style: style != null ? baseStyle.merge(style) : baseStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// زر متجاوب للجوال
class MobileResponsiveButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isFullWidth;
  final bool isOutlined;

  const MobileResponsiveButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isFullWidth = false,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    final double buttonHeight = deviceInfo.type == DeviceType.mobile ? 44 : 48;
    final EdgeInsets buttonPadding = deviceInfo.type == DeviceType.mobile
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 24, vertical: 12);

    Widget button;

    if (icon != null) {
      if (isOutlined) {
        button = OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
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
          icon: Icon(icon),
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
}
