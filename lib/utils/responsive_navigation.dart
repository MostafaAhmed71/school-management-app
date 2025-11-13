import 'package:flutter/material.dart';
import 'responsive_helper.dart';

/// نظام التنقل المتجاوب
class ResponsiveNavigation {
  
  /// التنقل مع wrapper متجاوب تلقائي
  static Future<T?> push<T extends Object?>(
    BuildContext context,
    Widget page, {
    bool useResponsiveWrapper = true,
  }) {
    final wrappedPage = useResponsiveWrapper && ResponsiveHelper.isWeb
        ? ResponsiveWrapper(child: page)
        : page;
        
    return Navigator.of(context).push<T>(
      MaterialPageRoute(builder: (context) => wrappedPage),
    );
  }
  
  /// استبدال الصفحة الحالية مع wrapper متجاوب
  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    BuildContext context,
    Widget page, {
    bool useResponsiveWrapper = true,
    TO? result,
  }) {
    final wrappedPage = useResponsiveWrapper && ResponsiveHelper.isWeb
        ? ResponsiveWrapper(child: page)
        : page;
        
    return Navigator.of(context).pushReplacement<T, TO>(
      MaterialPageRoute(builder: (context) => wrappedPage),
      result: result,
    );
  }
  
  /// التنقل وإزالة جميع الصفحات السابقة
  static Future<T?> pushAndRemoveUntil<T extends Object?>(
    BuildContext context,
    Widget page,
    RoutePredicate predicate, {
    bool useResponsiveWrapper = true,
  }) {
    final wrappedPage = useResponsiveWrapper && ResponsiveHelper.isWeb
        ? ResponsiveWrapper(child: page)
        : page;
        
    return Navigator.of(context).pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (context) => wrappedPage),
      predicate,
    );
  }
  
  /// عرض dialog متجاوب
  static Future<T?> showResponsiveDialog<T>({
    required BuildContext context,
    required Widget dialog,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) {
        if (!ResponsiveHelper.isWeb) {
          return dialog;
        }
        
        // للويب، نضع Dialog في حاوية محدودة العرض
        return Dialog(
          child: Container(
            width: ResponsiveHelper.getMaxWidth(context) * 0.8,
            constraints: const BoxConstraints(maxHeight: 600),
            child: dialog,
          ),
        );
      },
    );
  }
  
  /// عرض bottom sheet متجاوب
  static Future<T?> showResponsiveBottomSheet<T>({
    required BuildContext context,
    required Widget content,
    bool isScrollControlled = true,
  }) {
    if (!ResponsiveHelper.isWeb) {
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: isScrollControlled,
        builder: (context) => content,
      );
    }
    
    // للويب، نعرض كـ dialog بدلاً من bottom sheet
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: ResponsiveHelper.getMaxWidth(context) * 0.9,
          constraints: const BoxConstraints(maxHeight: 500),
          child: content,
        ),
      ),
    );
  }
}

/// Widget للصفحات المتجاوبة
class ResponsivePage extends StatelessWidget {
  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final Widget? endDrawer;
  final Color? backgroundColor;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  
  const ResponsivePage({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.drawer,
    this.endDrawer,
    this.backgroundColor,
    this.automaticallyImplyLeading = true,
    this.bottom,
  });
  
  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      appBar: title != null ? AppBar(
        title: Text(title!),
        actions: actions,
        automaticallyImplyLeading: automaticallyImplyLeading,
        bottom: bottom,
      ) : null,
      body: ResponsiveContainer(child: child),
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      endDrawer: endDrawer,
      backgroundColor: backgroundColor,
    );
    
    if (!ResponsiveHelper.isWeb) {
      return scaffold;
    }
    
    return ResponsiveWrapper(child: scaffold);
  }
}

/// Mixin للصفحات المتجاوبة
mixin ResponsivePageMixin<T extends StatefulWidget> on State<T> {
  
  /// التنقل المتجاوب
  Future<R?> navigateTo<R>(Widget page) {
    return ResponsiveNavigation.push<R>(context, page);
  }
  
  /// استبدال الصفحة الحالية
  Future<R?> navigateAndReplace<R>(Widget page) {
    return ResponsiveNavigation.pushReplacement<R, void>(context, page);
  }
  
  /// عرض dialog متجاوب
  Future<R?> showResponsiveDialog<R>(Widget dialog) {
    return ResponsiveNavigation.showResponsiveDialog<R>(
      context: context,
      dialog: dialog,
    );
  }
  
  /// عرض bottom sheet متجاوب
  Future<R?> showResponsiveBottomSheet<R>(Widget content) {
    return ResponsiveNavigation.showResponsiveBottomSheet<R>(
      context: context,
      content: content,
    );
  }
  
  /// الحصول على حجم الشاشة
  Size get screenSize => MediaQuery.of(context).size;
  
  /// فحص ما إذا كانت الشاشة صغيرة
  bool get isSmallScreen => screenSize.width < 600;
  
  /// فحص ما إذا كانت الشاشة متوسطة
  bool get isMediumScreen => screenSize.width >= 600 && screenSize.width < 1200;
  
  /// فحص ما إذا كانت الشاشة كبيرة
  bool get isLargeScreen => screenSize.width >= 1200;
}

/// Extension لتسهيل استخدام التنقل المتجاوب
extension ResponsiveNavigationExtension on BuildContext {
  
  /// التنقل المتجاوب
  Future<T?> pushResponsive<T>(Widget page) {
    return ResponsiveNavigation.push<T>(this, page);
  }
  
  /// استبدال الصفحة الحالية
  Future<T?> pushReplacementResponsive<T>(Widget page) {
    return ResponsiveNavigation.pushReplacement<T, void>(this, page);
  }
  
  /// عرض dialog متجاوب
  Future<T?> showResponsiveDialog<T>(Widget dialog) {
    return ResponsiveNavigation.showResponsiveDialog<T>(
      context: this,
      dialog: dialog,
    );
  }
}
