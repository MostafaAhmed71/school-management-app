import 'package:flutter/material.dart';
import 'unified_design_system.dart';

/// صفحات انتقالية محسنة مع رسوم متحركة سلسة
class PageTransitions {
  /// انتقال شريحة من اليمين (RTL)
  static PageRouteBuilder slideFromRight<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// انتقال شريحة من اليسار
  static PageRouteBuilder slideFromLeft<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// انتقال تلاشي (Fade)
  static PageRouteBuilder fadeTransition<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }

  /// انتقال تكبير (Scale)
  static PageRouteBuilder scaleTransition<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOut;
        final tween = Tween(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: curve),
        );

        return ScaleTransition(
          scale: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// انتقال مركب (Slide + Fade)
  static PageRouteBuilder slideAndFadeTransition<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final slideTween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(slideTween),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  /// انتقال دوران (Rotation)
  static PageRouteBuilder rotationTransition<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOut;
        final tween = Tween(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: curve),
        );

        return RotationTransition(
          turns: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// انتقال من الأسفل (Bottom Sheet Style)
  static PageRouteBuilder slideFromBottom<T>({
    required Widget page,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// انتقال محسن مع استخدام UnifiedDesignSystem
  static PageRouteBuilder enhancedTransition<T>({
    required Widget page,
    TransitionType type = TransitionType.slideAndFade,
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: UnifiedDesignSystem.durationNormal,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        switch (type) {
          case TransitionType.slide:
            return slideFromRight(
                    page: child, duration: UnifiedDesignSystem.durationNormal)
                .transitionsBuilder(
                    context, animation, secondaryAnimation, child);
          case TransitionType.fade:
            return FadeTransition(opacity: animation, child: child);
          case TransitionType.scale:
            return ScaleTransition(scale: animation, child: child);
          case TransitionType.slideAndFade:
            return SlideTransition(
              position: animation.drive(
                Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                    .chain(CurveTween(curve: Curves.easeInOut)),
              ),
              child: FadeTransition(opacity: animation, child: child),
            );
          case TransitionType.rotation:
            return RotationTransition(turns: animation, child: child);
          case TransitionType.slideFromBottom:
            return SlideTransition(
              position: animation.drive(
                Tween(begin: const Offset(0.0, 1.0), end: Offset.zero)
                    .chain(CurveTween(curve: Curves.easeInOut)),
              ),
              child: child,
            );
        }
      },
    );
  }
}

/// أنواع الانتقالات المتاحة
enum TransitionType {
  slide,
  fade,
  scale,
  slideAndFade,
  rotation,
  slideFromBottom,
}

/// Extension لتسهيل استخدام الانتقالات
extension PageTransitionExtension on BuildContext {
  /// الانتقال مع رسم متحرك محسن
  Future<T?> pushWithTransition<T>(
    Widget page, {
    TransitionType type = TransitionType.slideAndFade,
  }) {
    return Navigator.of(this).push<T>(
      PageTransitions.enhancedTransition<dynamic>(
        page: page,
        type: type,
      ) as Route<T>,
    );
  }

  /// استبدال الصفحة مع رسم متحرك محسن
  Future<T?> pushReplacementWithTransition<T>(
    Widget page, {
    TransitionType type = TransitionType.slideAndFade,
  }) {
    return Navigator.of(this).pushReplacement<T, void>(
      PageTransitions.enhancedTransition<dynamic>(
        page: page,
        type: type,
      ) as Route<T>,
    );
  }
}
