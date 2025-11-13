import 'package:flutter/material.dart';
import '../../utils/responsive_breakpoints.dart';

/// بناء واجهات متجاوبة بناءً على حجم الشاشة
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DeviceInfo deviceInfo)? mobile;
  final Widget Function(BuildContext context, DeviceInfo deviceInfo)? tablet;
  final Widget Function(BuildContext context, DeviceInfo deviceInfo)? desktop;
  final Widget Function(BuildContext context, DeviceInfo deviceInfo)?
      largeDesktop;
  final Widget Function(BuildContext context, DeviceInfo deviceInfo) builder;

  const ResponsiveBuilder({
    super.key,
    this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
    required this.builder,
  });

  /// إنشاء ResponsiveBuilder مع builders منفصلة لكل نوع جهاز
  const ResponsiveBuilder.all({
    super.key,
    required Widget Function(BuildContext context, DeviceInfo deviceInfo)
        mobile,
    required Widget Function(BuildContext context, DeviceInfo deviceInfo)
        tablet,
    required Widget Function(BuildContext context, DeviceInfo deviceInfo)
        desktop,
    Widget Function(BuildContext context, DeviceInfo deviceInfo)? largeDesktop,
  })  : mobile = mobile,
        tablet = tablet,
        desktop = desktop,
        largeDesktop = largeDesktop,
        builder = mobile; // fallback

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    switch (deviceInfo.type) {
      case DeviceType.mobile:
        return mobile?.call(context, deviceInfo) ??
            builder(context, deviceInfo);
      case DeviceType.tablet:
        return tablet?.call(context, deviceInfo) ??
            mobile?.call(context, deviceInfo) ??
            builder(context, deviceInfo);
      case DeviceType.desktop:
        return desktop?.call(context, deviceInfo) ??
            tablet?.call(context, deviceInfo) ??
            mobile?.call(context, deviceInfo) ??
            builder(context, deviceInfo);
      case DeviceType.largeDesktop:
        return largeDesktop?.call(context, deviceInfo) ??
            desktop?.call(context, deviceInfo) ??
            tablet?.call(context, deviceInfo) ??
            mobile?.call(context, deviceInfo) ??
            builder(context, deviceInfo);
    }
  }
}

/// مكون للتخطيط المتجاوب
class ResponsiveLayout extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? maxWidth;
  final bool centerContent;

  const ResponsiveLayout({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth,
    this.centerContent = false,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);
    final screenPadding =
        padding ?? ResponsiveBreakpoints.getScreenPadding(context);

    Widget content = Padding(
      padding: screenPadding,
      child: child,
    );

    // تحديد العرض الأقصى بناءً على نوع الجهاز
    double? constraintWidth = maxWidth;
    if (constraintWidth == null) {
      switch (deviceInfo.type) {
        case DeviceType.mobile:
          constraintWidth = null; // بدون قيود
          break;
        case DeviceType.tablet:
          constraintWidth = 800;
          break;
        case DeviceType.desktop:
          constraintWidth = 1200;
          break;
        case DeviceType.largeDesktop:
          constraintWidth = 1400;
          break;
      }
    }

    if (constraintWidth != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraintWidth),
        child: content,
      );
    }

    if (centerContent && !ResponsiveBreakpoints.isMobile(context)) {
      content = Center(child: content);
    }

    return content;
  }
}

/// شبكة متجاوبة
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final double? childAspectRatio;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.runSpacing = 16,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
    this.childAspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    int columns;
    switch (deviceInfo.type) {
      case DeviceType.mobile:
        columns = mobileColumns ?? 1;
        break;
      case DeviceType.tablet:
        columns = tabletColumns ?? 2;
        break;
      case DeviceType.desktop:
      case DeviceType.largeDesktop:
        columns =
            desktopColumns ?? ResponsiveBreakpoints.getGridColumns(context);
        break;
    }

    return GridView.count(
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: runSpacing,
      childAspectRatio: childAspectRatio ?? 1.0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );
  }
}

/// صف متجاوب يتحول إلى عمود في الشاشات الصغيرة
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;
  final bool forceColumn;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing = 16,
    this.forceColumn = false,
  });

  @override
  Widget build(BuildContext context) {
    final shouldUseColumn =
        forceColumn || ResponsiveBreakpoints.isMobile(context);

    if (shouldUseColumn) {
      return Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: _addSpacing(children, isColumn: true),
      );
    } else {
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: _addSpacing(children, isColumn: false),
      );
    }
  }

  List<Widget> _addSpacing(List<Widget> widgets, {required bool isColumn}) {
    if (widgets.isEmpty) return widgets;

    final List<Widget> spacedWidgets = [];
    for (int i = 0; i < widgets.length; i++) {
      spacedWidgets.add(widgets[i]);
      if (i < widgets.length - 1) {
        spacedWidgets.add(
            isColumn ? SizedBox(height: spacing) : SizedBox(width: spacing));
      }
    }
    return spacedWidgets;
  }
}

/// بطاقة متجاوبة
class ResponsiveCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? elevation;
  final Color? color;
  final BorderRadius? borderRadius;

  const ResponsiveCard({
    super.key,
    required this.child,
    this.padding,
    this.elevation,
    this.color,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final deviceInfo = DeviceInfo.fromContext(context);

    // تحديد المسافات الداخلية بناءً على نوع الجهاز
    final EdgeInsets cardPadding =
        padding ?? EdgeInsets.all(ResponsiveBreakpoints.getSpacing(context));

    // تحديد الارتفاع بناءً على نوع الجهاز
    final double cardElevation =
        elevation ?? (deviceInfo.type == DeviceType.mobile ? 2 : 4);

    return Card(
      elevation: cardElevation,
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ??
            BorderRadius.circular(
                deviceInfo.type == DeviceType.mobile ? 8 : 12),
      ),
      child: Padding(
        padding: cardPadding,
        child: child,
      ),
    );
  }
}

/// نص متجاوب
class ResponsiveText extends StatelessWidget {
  final String text;
  final FontSizeType sizeType;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ResponsiveText(
    this.text, {
    super.key,
    this.sizeType = FontSizeType.medium,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  const ResponsiveText.small(
    this.text, {
    super.key,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : sizeType = FontSizeType.small;

  const ResponsiveText.large(
    this.text, {
    super.key,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : sizeType = FontSizeType.large;

  const ResponsiveText.title(
    this.text, {
    super.key,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : sizeType = FontSizeType.title;

  const ResponsiveText.headline(
    this.text, {
    super.key,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : sizeType = FontSizeType.headline;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: ResponsiveBreakpoints.getFontSize(context, sizeType),
        fontWeight: fontWeight,
        color: color,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// زر متجاوب
class ResponsiveButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isExpanded;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const ResponsiveButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isExpanded = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final buttonHeight =
        ResponsiveBreakpoints.getItemHeight(context, ItemType.button);

    Widget button = icon != null
        ? ElevatedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(text),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(0, buttonHeight),
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            ),
          )
        : ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(0, buttonHeight),
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            ),
            child: Text(text),
          );

    if (isExpanded) {
      button = SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }
}
