import 'package:flutter/material.dart';

/// نظام التصميم الموحد لجميع شاشات المستخدمين الداخلية
class UnifiedDesignSystem {
  // الألوان الأساسية
  static const Color primaryColor = Color(0xFF124586);
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color borderColor = Color(0xFFE0E0E0);
  static const Color dividerColor = Color(0xFFEEEEEE);

  // ألوان النصوص - درجات مختلفة للتمييز البصري
  static const Color textPrimary = Color(0xFF000000); // أسود
  static const Color textSecondary = Color(0xFF666666); // رمادي داكن
  static const Color textHint = Color(0xFF999999); // رمادي فاتح
  static const Color textDisabled = Color(0xFFCCCCCC); // رمادي فاتح جداً

  // ألوان خاصة للنصوص
  static const Color textSuccess = Color(0xFF388E3C); // أخضر
  static const Color textWarning = Color(0xFFF57C00); // برتقالي
  static const Color textError = Color(0xFFD32F2F); // أحمر
  static const Color textInfo = Color(0xFF1976D2); // أزرق

  // ألوان الحالة
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFF44336);
  static const Color infoColor = Color(0xFF2196F3);

  // ألوان ثانوية
  static const Color secondaryColor = Color(0xFF6C63FF);
  static const Color tertiaryColor = Color(0xFFFF6B6B);
  static const Color accentColor = Color(0xFF00D4FF);

  // ألوان فاتحة (Light)
  static const Color primaryLight = Color(0xFFE3F2FD);
  static const Color secondaryLight = Color(0xFFF3E5F5);
  static const Color tertiaryLight = Color(0xFFFFEBEE);
  static const Color successLight = Color(0xFFC8E6C9);
  static const Color warningLight = Color(0xFFFFE0B2);
  static const Color errorLight = Color(0xFFFFCDD2);
  static const Color infoLight = Color(0xFFBBDEFB);

  // المسافات الثابتة - قاعدة 8px
  static const double paddingXXS = 2.0;
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 40.0;
  static const double paddingXXXL = 48.0;

  // أحجام الخطوط - تسلسل محسن
  static const double fontSizeXXS = 10.0;
  static const double fontSizeXS = 12.0;
  static const double fontSizeS = 13.0;
  static const double fontSizeM = 14.0;
  static const double fontSizeL = 16.0;
  static const double fontSizeXL = 18.0;
  static const double fontSizeXXL = 20.0;
  static const double fontSizeXXXL = 24.0;

  // أحجام الأيقونات
  static const double iconSizeXS = 16.0;
  static const double iconSizeS = 20.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  static const double iconSizeXXL = 64.0;

  // أنصاف الأقطار - موحدة
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // الظلال - متعددة المستويات
  static List<BoxShadow> get shadowSmall => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get shadowMedium => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get shadowLarge => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.16),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  // ظلال مرتفعة (Elevated)
  static List<BoxShadow> get shadowElevated => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  // ظلال ناعمة (Soft)
  static List<BoxShadow> get shadowSoft => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  // للتوافقية مع الكود القديم
  static List<BoxShadow> get cardShadow => shadowMedium;

  // التدرجات اللونية (Gradients)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF124586),
      Color(0xFF0D2E5F),
    ],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4CAF50),
      Color(0xFF388E3C),
    ],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF9800),
      Color(0xFFF57C00),
    ],
  );

  static const LinearGradient errorGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF44336),
      Color(0xFFD32F2F),
    ],
  );

  // مدد زمنية للرسوم المتحركة
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);

  // منحنيات الرسوم المتحركة
  static const Curve curveSmooth = Curves.easeInOut;
  static const Curve curveBouncy = Curves.elasticOut;
  static const Curve curveSnappy = Curves.easeOutCubic;
  static const Curve curveGentle = Curves.easeInCubic;

  // أنماط النصوص الموحدة - محسنة
  static const TextStyle headingLarge = TextStyle(
    fontSize: fontSizeXXXL,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    fontFamily: 'Cairo',
    height: 1.2,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: fontSizeXXL,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'Cairo',
    height: 1.2,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: fontSizeXL,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'Cairo',
    height: 1.2,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: fontSizeL,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    fontFamily: 'Cairo',
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: fontSizeM,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    fontFamily: 'Cairo',
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: fontSizeS,
    fontWeight: FontWeight.w400,
    color: textHint,
    fontFamily: 'Cairo',
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: fontSizeL,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'Cairo',
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: fontSizeM,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    fontFamily: 'Cairo',
  );

  // تصميم البطاقات الموحد - محسن
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(radiusM),
        boxShadow: shadowMedium,
        border: Border.all(color: borderColor, width: 0.5),
      );

  // تصميم الحاويات الموحد - محسن
  static BoxDecoration get containerDecoration => BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radiusS),
        border: Border.all(color: borderColor, width: 0.5),
      );

  // تصميم الأزرار الموحد - محسن
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
            horizontal: paddingL, vertical: paddingM),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusS),
        ),
        textStyle: const TextStyle(
          fontSize: fontSizeL,
          fontWeight: FontWeight.w600,
          fontFamily: 'Cairo',
        ),
      );

  static ButtonStyle get secondaryButtonStyle => OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: const BorderSide(color: primaryColor, width: 1.5),
        padding: const EdgeInsets.symmetric(
            horizontal: paddingL, vertical: paddingM),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusS),
        ),
        textStyle: const TextStyle(
          fontSize: fontSizeL,
          fontWeight: FontWeight.w600,
          fontFamily: 'Cairo',
        ),
      );

  // تصميم حقول الإدخال الموحد
  static InputDecoration getInputDecoration({
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) =>
      InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon:
            prefixIcon != null ? Icon(prefixIcon, color: textPrimary) : null,
        suffixIcon: suffixIcon,
        labelStyle: labelMedium,
        hintStyle: bodyMedium.copyWith(color: textHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: errorColor),
        ),
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: paddingM, vertical: paddingM),
      );

  // تصميم AppBar الموحد
  static AppBarTheme get appBarTheme => const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: fontSizeL,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          fontFamily: 'Cairo',
        ),
      );

  // تصميم الـ Scaffold الموحد
  static Widget buildScaffold({
    required String title,
    required Widget body,
    List<Widget>? actions,
    Widget? floatingActionButton,
    Widget? drawer,
    bool showBackButton = true,
  }) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: actions,
        automaticallyImplyLeading: showBackButton,
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      drawer: drawer,
    );
  }

  // بطاقة موحدة
  static Widget buildCard({
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      margin: margin ?? const EdgeInsets.all(paddingS),
      padding: padding ?? const EdgeInsets.all(paddingM),
      decoration: cardDecoration,
      child: child,
    );
  }

  // قائمة فارغة موحدة
  static Widget buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: textPrimary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: paddingL),
            Text(
              title,
              style: headingMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: paddingS),
            Text(
              message,
              style: bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: paddingL),
              action,
            ],
          ],
        ),
      ),
    );
  }

  // مؤشر التحميل الموحد - محسن
  static Widget buildLoadingIndicator({String? message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
          if (message != null) ...[
            const SizedBox(height: paddingM),
            Text(
              message,
              style: bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  // حالة فارغة محسنة
  static Widget buildEmptyStateEnhanced({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
    Color? iconColor,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSizeXXL,
              color: iconColor ?? textPrimary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: paddingL),
            Text(
              title,
              style: headingMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: paddingS),
            Text(
              message,
              style: bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: paddingL),
              action,
            ],
          ],
        ),
      ),
    );
  }

  // حالة خطأ محسنة
  static Widget buildErrorState({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: iconSizeXXL,
              color: errorColor,
            ),
            const SizedBox(height: paddingL),
            Text(
              'حدث خطأ',
              style: headingMedium.copyWith(color: errorColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: paddingM),
            Text(
              message,
              style: bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: paddingL),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: primaryButtonStyle,
            ),
          ],
        ),
      ),
    );
  }

  // دوال مساعدة للحالات المختلفة
  static Color getHoverColor(Color baseColor) {
    return baseColor.withValues(alpha: 0.8);
  }

  static Color getPressedColor(Color baseColor) {
    return baseColor.withValues(alpha: 0.6);
  }

  static Color getDisabledColor(Color baseColor) {
    return baseColor.withValues(alpha: 0.4);
  }

  // أيقونات ملونة
  static Widget buildColoredIcon(
    IconData icon, {
    required Color color,
    double size = iconSizeM,
    bool withBackground = false,
  }) {
    final iconWidget = Icon(
      icon,
      color: color,
      size: size,
    );

    if (!withBackground) return iconWidget;

    return Container(
      padding: const EdgeInsets.all(paddingS),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(radiusS),
      ),
      child: iconWidget,
    );
  }

  // بطاقة مرتفعة (Elevated Card)
  static Widget buildElevatedCard({
    required Widget child,
    Color backgroundColor = cardColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radiusM),
        boxShadow: shadowElevated,
      ),
      child: child,
    );
  }

  // بطاقة مسطحة (Flat Card)
  static Widget buildFlatCard({
    required Widget child,
    Color backgroundColor = cardColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radiusM),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  // حدود موحدة
  static const double borderWidth = 1.0;
  static const double borderWidthMedium = 1.5;
  static const double borderWidthThick = 2.0;

  // أنماط حدود مختلفة
  static BoxDecoration get borderDecoration => BoxDecoration(
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
        borderRadius: BorderRadius.circular(radiusM),
      );

  static BoxDecoration get borderDecorationPrimary => BoxDecoration(
        border: Border.all(
          color: primaryColor,
          width: borderWidthMedium,
        ),
        borderRadius: BorderRadius.circular(radiusM),
      );

  // أحجام الشاشات
  static const double mobileMaxWidth = 480;
  static const double tabletMinWidth = 600;
  static const double tabletMaxWidth = 1024;
  static const double desktopMinWidth = 1025;

  // مسافات استجابة
  static double getResponsivePadding(double screenWidth) {
    if (screenWidth < mobileMaxWidth) return paddingM;
    if (screenWidth < tabletMaxWidth) return paddingL;
    return paddingXL;
  }
}
