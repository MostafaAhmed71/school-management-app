// ملف مساعد للتحديث السريع لجميع لوحات التحكم
// هذا الملف يحتوي على التحديثات المطلوبة لتطبيق النظام الموحد

/*
التحديثات المطلوبة:

1. استبدال جميع مراجع AppTheme بـ UnifiedDesignSystem:
   - AppTheme.primaryColor → UnifiedDesignSystem.primaryColor
   - AppTheme.successColor → UnifiedDesignSystem.successColor
   - AppTheme.warningColor → UnifiedDesignSystem.warningColor
   - AppTheme.errorColor → UnifiedDesignSystem.errorColor
   - AppTheme.accentColor → UnifiedDesignSystem.infoColor
   - AppTheme.subHeadingStyle → UnifiedDesignSystem.headingMedium
   - AppTheme.captionStyle → UnifiedDesignSystem.bodyMedium
   - AppTheme.headingStyle → UnifiedDesignSystem.headingLarge

2. استبدال جميع مراجع AppConstants:
   - AppConstants.confirmationMessages['logout'] → 'هل أنت متأكد من رغبتك في تسجيل الخروج؟'

3. تحديث Scaffold:
   - إضافة backgroundColor: UnifiedDesignSystem.backgroundColor

4. تحديث AppBar:
   - backgroundColor: UnifiedDesignSystem.primaryColor
   - foregroundColor: Colors.white
   - elevation: 0
   - centerTitle: true
   - تحديث titleTextStyle

5. تحديث المسافات:
   - const EdgeInsets.all(16) → const EdgeInsets.all(UnifiedDesignSystem.paddingM)
   - const SizedBox(height: 16) → const SizedBox(height: UnifiedDesignSystem.paddingM)
   - const SizedBox(height: 24) → const SizedBox(height: UnifiedDesignSystem.paddingL)

6. تحديث الألوان الخاصة:
   - AppTheme.getEducationLevelColor('ابتدائي') → UnifiedDesignSystem.primaryColor
   - AppTheme.getEducationLevelColor('متوسط') → UnifiedDesignSystem.successColor
   - AppTheme.getEducationLevelColor('ثانوي') → UnifiedDesignSystem.warningColor
   - AppTheme.getUserRoleColor('مدير') → UnifiedDesignSystem.primaryColor

7. تحديث Card إلى UnifiedDesignSystem.buildCard حيث أمكن

8. تحديث الأزرار:
   - ElevatedButton.icon → style: UnifiedDesignSystem.primaryButtonStyle
   - OutlinedButton.icon → style: UnifiedDesignSystem.secondaryButtonStyle

9. تحديث النصوص:
   - جميع النصوص يجب أن تستخدم color: UnifiedDesignSystem.textPrimary (أسود)
   - fontFamily: 'Cairo'

10. تحديث BottomNavigationBar:
    - backgroundColor: UnifiedDesignSystem.cardColor
    - selectedItemColor: UnifiedDesignSystem.primaryColor
    - unselectedItemColor: UnifiedDesignSystem.textPrimary.withValues(alpha: 0.6)

الملفات المطلوب تحديثها:
- lib/screens/dashboard/teacher_dashboard.dart ✅ (تم)
- lib/screens/dashboard/deputy_dashboard.dart ✅ (تم جزئياً)
- lib/screens/dashboard/principal_dashboard.dart ⏳ (قيد التحديث)
- جميع شاشات الواجبات
- جميع شاشات الخطط الأسبوعية
- جميع شاشات إدارة المستخدمين
- جميع شاشات التقارير
- جميع شاشات الملف الشخصي
- جميع شاشات الإشعارات
- جميع شاشات الإعدادات

ملاحظات مهمة:
- لا تشمل التعديلات شاشات onboarding أو تسجيل الدخول أو إنشاء حساب أو نسيان كلمة المرور
- الحفاظ على جميع الوظائف الموجودة
- التركيز على التصميم فقط وليس التبسيط
- توحيد الألوان والخطوط عبر جميع الشاشات
- إزالة جميع التدرجات اللونية
- جعل التصميم متجاوب
*/

import 'package:flutter/material.dart';
import 'unified_design_system.dart';

class QuickMigrationScript {
  // خريطة استبدال الألوان
  static const Map<String, Color> colorMigration = {
    'AppTheme.primaryColor': UnifiedDesignSystem.primaryColor,
    'AppTheme.successColor': UnifiedDesignSystem.successColor,
    'AppTheme.warningColor': UnifiedDesignSystem.warningColor,
    'AppTheme.errorColor': UnifiedDesignSystem.errorColor,
    'AppTheme.accentColor': UnifiedDesignSystem.infoColor,
  };

  // خريطة استبدال أنماط النصوص
  static const Map<String, TextStyle> textStyleMigration = {
    'AppTheme.headingStyle': UnifiedDesignSystem.headingLarge,
    'AppTheme.subHeadingStyle': UnifiedDesignSystem.headingMedium,
    'AppTheme.titleStyle': UnifiedDesignSystem.headingSmall,
    'AppTheme.bodyStyle': UnifiedDesignSystem.bodyLarge,
    'AppTheme.captionStyle': UnifiedDesignSystem.bodyMedium,
    'AppTheme.labelStyle': UnifiedDesignSystem.labelMedium,
  };

  // خريطة استبدال المسافات
  static const Map<String, double> spacingMigration = {
    '8': UnifiedDesignSystem.paddingS,
    '16': UnifiedDesignSystem.paddingM,
    '24': UnifiedDesignSystem.paddingL,
    '32': UnifiedDesignSystem.paddingXL,
  };

  // دالة للحصول على لون المرحلة التعليمية
  static Color getEducationLevelColor(String level) {
    switch (level) {
      case 'ابتدائي':
        return UnifiedDesignSystem.primaryColor;
      case 'متوسط':
        return UnifiedDesignSystem.successColor;
      case 'ثانوي':
        return UnifiedDesignSystem.warningColor;
      default:
        return UnifiedDesignSystem.primaryColor;
    }
  }

  // دالة للحصول على لون دور المستخدم
  static Color getUserRoleColor(String role) {
    switch (role) {
      case 'مدير':
        return UnifiedDesignSystem.primaryColor;
      case 'وكيل':
        return UnifiedDesignSystem.successColor;
      case 'معلم':
        return UnifiedDesignSystem.infoColor;
      default:
        return UnifiedDesignSystem.primaryColor;
    }
  }

  // دالة لإنشاء AppBar موحد
  static AppBar createUnifiedAppBar(String title, {List<Widget>? actions}) {
    return AppBar(
      title: Text(
        title,
        style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
      ),
      backgroundColor: UnifiedDesignSystem.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      actions: actions,
    );
  }

  // دالة لإنشاء Scaffold موحد
  static Widget createUnifiedScaffold({
    required String title,
    required Widget body,
    List<Widget>? actions,
    Widget? bottomNavigationBar,
    Widget? floatingActionButton,
  }) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: createUnifiedAppBar(title, actions: actions),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }

  // دالة لإنشاء BottomNavigationBar موحد
  static BottomNavigationBar createUnifiedBottomNavigation({
    required int currentIndex,
    required ValueChanged<int> onTap,
    required List<BottomNavigationBarItem> items,
  }) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: UnifiedDesignSystem.cardColor,
      selectedItemColor: UnifiedDesignSystem.primaryColor,
      unselectedItemColor: UnifiedDesignSystem.textPrimary.withValues(alpha: 0.6),
      selectedLabelStyle: UnifiedDesignSystem.bodySmall.copyWith(
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: UnifiedDesignSystem.bodySmall,
      items: items,
    );
  }

  // دالة لإنشاء PopupMenuButton موحد
  static PopupMenuButton<String> createUnifiedPopupMenu({
    required void Function(String) onSelected,
    required List<PopupMenuEntry<String>> items,
  }) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (context) => items,
      icon: const Icon(
        Icons.more_vert,
        color: UnifiedDesignSystem.textPrimary,
      ),
    );
  }

  // دالة لإنشاء PopupMenuItem موحد
  static PopupMenuItem<String> createPopupMenuItem({
    required String value,
    required String title,
    required IconData icon,
    Color? iconColor,
    Color? textColor,
  }) {
    return PopupMenuItem(
      value: value,
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? UnifiedDesignSystem.textPrimary,
        ),
        title: Text(
          title,
          style: UnifiedDesignSystem.bodyLarge.copyWith(
            color: textColor ?? UnifiedDesignSystem.textPrimary,
          ),
        ),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  // دالة لإنشاء أزرار موحدة
  static Widget createUnifiedButton({
    required String label,
    required VoidCallback onPressed,
    required IconData icon,
    bool isOutlined = false,
  }) {
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        style: UnifiedDesignSystem.secondaryButtonStyle,
        icon: Icon(icon),
        label: Text(
          label,
          style: UnifiedDesignSystem.labelMedium,
        ),
      );
    } else {
      return ElevatedButton.icon(
        onPressed: onPressed,
        style: UnifiedDesignSystem.primaryButtonStyle,
        icon: Icon(icon),
        label: Text(
          label,
          style: UnifiedDesignSystem.labelMedium.copyWith(
            color: Colors.white,
          ),
        ),
      );
    }
  }

  // دالة لإنشاء عنوان قسم موحد
  static Widget createSectionTitle(String title) {
    return Text(
      title,
      style: UnifiedDesignSystem.headingSmall,
    );
  }

  // دالة لإنشاء مسافات موحدة
  static Widget get smallSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingS);
  static Widget get mediumSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingM);
  static Widget get largeSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingL);
  static Widget get extraLargeSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingXL);

  // دالة لإنشاء حشو موحد
  static EdgeInsets get defaultPadding =>
      const EdgeInsets.all(UnifiedDesignSystem.paddingM);
  static EdgeInsets get largePadding =>
      const EdgeInsets.all(UnifiedDesignSystem.paddingL);
  static EdgeInsets get smallPadding =>
      const EdgeInsets.all(UnifiedDesignSystem.paddingS);
}
