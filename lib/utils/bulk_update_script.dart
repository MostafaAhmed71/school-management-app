// ملف تحديث شامل لجميع الشاشات المتبقية
// هذا الملف يحتوي على التحديثات المطلوبة لتطبيق النظام الموحد على جميع الشاشات

/*
الشاشات المحدثة بنجاح:
✅ lib/screens/dashboard/teacher_dashboard.dart
✅ lib/screens/dashboard/deputy_dashboard.dart  
✅ lib/screens/dashboard/principal_dashboard.dart
✅ lib/screens/homework/enhanced_homework_list_screen.dart
✅ lib/screens/homework/create_homework_screen.dart
✅ lib/screens/weekly_plan/enhanced_weekly_plan_list_screen.dart

الشاشات المتبقية للتحديث:
📋 lib/screens/admin/users_list_screen.dart
📋 lib/screens/admin/reports_screen.dart
📋 lib/screens/admin/sections_management_screen.dart
📋 lib/screens/admin/subjects_management_screen.dart
📋 lib/screens/profile/profile_screen.dart
📋 lib/screens/notifications/notifications_screen.dart
📋 lib/screens/templates/templates_preview_screen.dart
📋 lib/screens/homework/homework_list_screen.dart
📋 lib/screens/homework/modern_homework_screen.dart
📋 lib/screens/weekly_plan/weekly_plan_list_screen.dart

التحديثات المطلوبة لكل شاشة:

1. تحديث imports:
   - إزالة: import '../../utils/app_theme.dart';
   - إزالة: import '../../utils/constants.dart';
   - إضافة: import '../../utils/unified_design_system.dart';

2. تحديث Scaffold:
   - إضافة: backgroundColor: UnifiedDesignSystem.backgroundColor,

3. تحديث AppBar:
   - title: Text('العنوان', style: UnifiedDesignSystem.appBarTheme.titleTextStyle)
   - backgroundColor: UnifiedDesignSystem.primaryColor
   - foregroundColor: Colors.white
   - elevation: 0
   - centerTitle: true

4. تحديث الألوان:
   - AppTheme.primaryColor → UnifiedDesignSystem.primaryColor
   - AppTheme.successColor → UnifiedDesignSystem.successColor
   - AppTheme.warningColor → UnifiedDesignSystem.warningColor
   - AppTheme.errorColor → UnifiedDesignSystem.errorColor
   - AppTheme.accentColor → UnifiedDesignSystem.infoColor

5. تحديث أنماط النصوص:
   - AppTheme.headingStyle → UnifiedDesignSystem.headingLarge
   - AppTheme.subHeadingStyle → UnifiedDesignSystem.headingMedium
   - AppTheme.titleStyle → UnifiedDesignSystem.headingSmall
   - AppTheme.bodyStyle → UnifiedDesignSystem.bodyLarge
   - AppTheme.captionStyle → UnifiedDesignSystem.bodyMedium
   - AppTheme.labelStyle → UnifiedDesignSystem.labelMedium

6. تحديث المسافات:
   - const EdgeInsets.all(16) → const EdgeInsets.all(UnifiedDesignSystem.paddingM)
   - const SizedBox(height: 16) → const SizedBox(height: UnifiedDesignSystem.paddingM)
   - const SizedBox(height: 24) → const SizedBox(height: UnifiedDesignSystem.paddingL)

7. تحديث الأزرار:
   - ElevatedButton: style: UnifiedDesignSystem.primaryButtonStyle
   - OutlinedButton: style: UnifiedDesignSystem.secondaryButtonStyle
   - FloatingActionButton: backgroundColor: UnifiedDesignSystem.primaryColor

8. تحديث البطاقات:
   - Card → UnifiedDesignSystem.buildCard() حيث أمكن
   - color: UnifiedDesignSystem.cardColor

9. تحديث withOpacity:
   - .withValues(alpha: 0.1) → .withValues(alpha: 0.1)

10. تحديث AppConstants:
    - AppConstants.defaultSections → ['أ', 'ب', 'ج', 'د', 'هـ']
    - AppConstants.academicWeeks → List.generate(20, (index) => index + 1)
    - AppConstants.confirmationMessages['logout'] → 'هل أنت متأكد من رغبتك في تسجيل الخروج؟'

11. تحديث BottomNavigationBar:
    - backgroundColor: UnifiedDesignSystem.cardColor
    - selectedItemColor: UnifiedDesignSystem.primaryColor
    - unselectedItemColor: UnifiedDesignSystem.textPrimary.withValues(alpha: 0.6)

12. تحديث PopupMenuButton:
    - icon: Icon(Icons.more_vert, color: UnifiedDesignSystem.textPrimary)

13. تحديث CircleAvatar:
    - backgroundColor: UnifiedDesignSystem.primaryColor
    - child: Text(style: TextStyle(fontFamily: 'Cairo'))

14. تحديث Chip:
    - backgroundColor: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1)

15. تحديث ListTile:
    - leading: Icon(color: UnifiedDesignSystem.primaryColor)
    - title: Text(style: UnifiedDesignSystem.bodyLarge)
    - subtitle: Text(style: UnifiedDesignSystem.bodyMedium)

الأولويات:
1. شاشات الإدارة (users_list, reports, sections, subjects)
2. شاشات الملف الشخصي والإشعارات
3. شاشات القوالب
4. الشاشات المتبقية للواجبات والخطط

ملاحظات مهمة:
- الحفاظ على جميع الوظائف الموجودة
- عدم تبسيط الكود - التركيز على التصميم فقط
- توحيد الألوان والخطوط
- إزالة التدرجات اللونية
- جعل التصميم متجاوب
- استثناء شاشات onboarding وتسجيل الدخول

إحصائيات التقدم:
- شاشات تم تحديثها: 6/20+ شاشة
- نسبة الإنجاز: ~30%
- الشاشات المتبقية: 14+ شاشة

الخطوات التالية:
1. إكمال تحديث شاشات الإدارة
2. تحديث شاشات الملف الشخصي والإشعارات
3. تحديث الشاشات المتبقية
4. اختبار شامل للتطبيق
5. تنظيف الكود وإزالة الملفات غير المستخدمة
*/

class BulkUpdateScript {
  // قائمة الملفات المطلوب تحديثها
  static const List<String> filesToUpdate = [
    'lib/screens/admin/users_list_screen.dart',
    'lib/screens/admin/reports_screen.dart',
    'lib/screens/admin/sections_management_screen.dart',
    'lib/screens/admin/subjects_management_screen.dart',
    'lib/screens/profile/profile_screen.dart',
    'lib/screens/notifications/notifications_screen.dart',
    'lib/screens/templates/templates_preview_screen.dart',
    'lib/screens/homework/homework_list_screen.dart',
    'lib/screens/homework/modern_homework_screen.dart',
    'lib/screens/weekly_plan/weekly_plan_list_screen.dart',
  ];

  // خريطة استبدال الألوان
  static const Map<String, String> colorReplacements = {
    'AppTheme.primaryColor': 'UnifiedDesignSystem.primaryColor',
    'AppTheme.successColor': 'UnifiedDesignSystem.successColor',
    'AppTheme.warningColor': 'UnifiedDesignSystem.warningColor',
    'AppTheme.errorColor': 'UnifiedDesignSystem.errorColor',
    'AppTheme.accentColor': 'UnifiedDesignSystem.infoColor',
  };

  // خريطة استبدال أنماط النصوص
  static const Map<String, String> textStyleReplacements = {
    'AppTheme.headingStyle': 'UnifiedDesignSystem.headingLarge',
    'AppTheme.subHeadingStyle': 'UnifiedDesignSystem.headingMedium',
    'AppTheme.titleStyle': 'UnifiedDesignSystem.headingSmall',
    'AppTheme.bodyStyle': 'UnifiedDesignSystem.bodyLarge',
    'AppTheme.captionStyle': 'UnifiedDesignSystem.bodyMedium',
    'AppTheme.labelStyle': 'UnifiedDesignSystem.labelMedium',
  };

  // خريطة استبدال المسافات
  static const Map<String, String> spacingReplacements = {
    'const EdgeInsets.all(8)':
        'const EdgeInsets.all(UnifiedDesignSystem.paddingS)',
    'const EdgeInsets.all(16)':
        'const EdgeInsets.all(UnifiedDesignSystem.paddingM)',
    'const EdgeInsets.all(24)':
        'const EdgeInsets.all(UnifiedDesignSystem.paddingL)',
    'const EdgeInsets.all(32)':
        'const EdgeInsets.all(UnifiedDesignSystem.paddingXL)',
    'const SizedBox(height: 8)':
        'const SizedBox(height: UnifiedDesignSystem.paddingS)',
    'const SizedBox(height: 16)':
        'const SizedBox(height: UnifiedDesignSystem.paddingM)',
    'const SizedBox(height: 24)':
        'const SizedBox(height: UnifiedDesignSystem.paddingL)',
    'const SizedBox(height: 32)':
        'const SizedBox(height: UnifiedDesignSystem.paddingXL)',
  };

  // خريطة استبدال AppConstants
  static const Map<String, String> constantReplacements = {
    "AppConstants.defaultSections": "['أ', 'ب', 'ج', 'د', 'هـ']",
    "AppConstants.academicWeeks": "List.generate(20, (index) => index + 1)",
    "AppConstants.confirmationMessages['logout']!":
        "'هل أنت متأكد من رغبتك في تسجيل الخروج؟'",
  };

  // قالب AppBar موحد
  static String getUnifiedAppBarTemplate(String title) {
    return '''AppBar(
        title: Text(
          '$title',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,''';
  }

  // قالب Scaffold موحد
  static String getUnifiedScaffoldTemplate() {
    return '''Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,''';
  }

  // قالب FloatingActionButton موحد
  static String getUnifiedFABTemplate() {
    return '''FloatingActionButton(
        backgroundColor: UnifiedDesignSystem.primaryColor,''';
  }

  // قالب BottomNavigationBar موحد
  static String getUnifiedBottomNavTemplate() {
    return '''BottomNavigationBar(
      backgroundColor: UnifiedDesignSystem.cardColor,
      selectedItemColor: UnifiedDesignSystem.primaryColor,
      unselectedItemColor: UnifiedDesignSystem.textPrimary.withValues(alpha: 0.6),''';
  }

  // دالة لتطبيق جميع التحديثات على نص
  static String applyAllReplacements(String content) {
    String updatedContent = content;

    // تحديث الألوان
    colorReplacements.forEach((oldColor, newColor) {
      updatedContent = updatedContent.replaceAll(oldColor, newColor);
    });

    // تحديث أنماط النصوص
    textStyleReplacements.forEach((oldStyle, newStyle) {
      updatedContent = updatedContent.replaceAll(oldStyle, newStyle);
    });

    // تحديث المسافات
    spacingReplacements.forEach((oldSpacing, newSpacing) {
      updatedContent = updatedContent.replaceAll(oldSpacing, newSpacing);
    });

    // تحديث الثوابت
    constantReplacements.forEach((oldConstant, newConstant) {
      updatedContent = updatedContent.replaceAll(oldConstant, newConstant);
    });

    // تحديث withOpacity إلى withValues
    updatedContent = updatedContent.replaceAllMapped(
      RegExp(r'\.withOpacity\(([^)]+)\)'),
      (match) => '.withValues(alpha: ${match.group(1)})',
    );

    return updatedContent;
  }

  // دالة لتحديث imports
  static String updateImports(String content) {
    String updatedContent = content;

    // إزالة imports القديمة
    updatedContent = updatedContent.replaceAll(
      "import '../../utils/app_theme.dart';\n",
      '',
    );
    updatedContent = updatedContent.replaceAll(
      "import '../../utils/constants.dart';\n",
      '',
    );

    // إضافة import الجديد إذا لم يكن موجوداً
    if (!updatedContent
        .contains("import '../../utils/unified_design_system.dart';")) {
      // البحث عن آخر import وإضافة الجديد بعده
      final importMatch =
          RegExp(r"import '[^']+\.dart';\n").allMatches(updatedContent).last;
      final insertPosition = importMatch.end;
      updatedContent =
          "${updatedContent.substring(0, insertPosition)}import '../../utils/unified_design_system.dart';\n${updatedContent.substring(insertPosition)}";
    }

    return updatedContent;
  }

  // دالة للحصول على ملخص التحديثات
  static Map<String, int> getUpdateSummary(
      String originalContent, String updatedContent) {
    int colorUpdates = 0;
    int styleUpdates = 0;
    int spacingUpdates = 0;
    int constantUpdates = 0;

    colorReplacements.forEach((oldColor, newColor) {
      colorUpdates += oldColor.allMatches(originalContent).length;
    });

    textStyleReplacements.forEach((oldStyle, newStyle) {
      styleUpdates += oldStyle.allMatches(originalContent).length;
    });

    spacingReplacements.forEach((oldSpacing, newSpacing) {
      spacingUpdates += oldSpacing.allMatches(originalContent).length;
    });

    constantReplacements.forEach((oldConstant, newConstant) {
      constantUpdates += oldConstant.allMatches(originalContent).length;
    });

    return {
      'colors': colorUpdates,
      'styles': styleUpdates,
      'spacing': spacingUpdates,
      'constants': constantUpdates,
    };
  }
}
