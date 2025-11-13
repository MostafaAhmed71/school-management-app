import 'package:flutter/material.dart';
import 'unified_design_system.dart';

/// مساعد لتحديث لوحات التحكم إلى النظام الموحد
class DashboardMigrationHelper {
  /// تحديث AppBar إلى التصميم الموحد
  static AppBar buildUnifiedAppBar({
    required String title,
    List<Widget>? actions,
  }) {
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

  /// تحديث Scaffold إلى التصميم الموحد
  static Widget buildUnifiedScaffold({
    required String title,
    required Widget body,
    List<Widget>? actions,
    Widget? bottomNavigationBar,
    Widget? floatingActionButton,
  }) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: buildUnifiedAppBar(title: title, actions: actions),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }

  /// تحديث بطاقة الترحيب
  static Widget buildWelcomeCard({
    required String name,
    required String role,
    String? subtitle,
  }) {
    return UnifiedDesignSystem.buildCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: UnifiedDesignSystem.primaryColor,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          const SizedBox(width: UnifiedDesignSystem.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً، $name',
                  style: UnifiedDesignSystem.headingMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: UnifiedDesignSystem.bodyMedium.copyWith(
                    color: UnifiedDesignSystem.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: UnifiedDesignSystem.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// تحديث BottomNavigationBar
  static BottomNavigationBar buildUnifiedBottomNavigation({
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

  /// تحديث PopupMenuButton
  static PopupMenuButton<String> buildUnifiedPopupMenu({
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

  /// إنشاء PopupMenuItem موحد
  static PopupMenuItem<String> buildPopupMenuItem({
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

  /// تحديث الأزرار السريعة
  static Widget buildQuickActionsRow({
    required List<QuickAction> actions,
  }) {
    return Row(
      children: actions
          .asMap()
          .entries
          .map((entry) {
            final index = entry.key;
            final action = entry.value;

            return [
              if (index > 0)
                const SizedBox(width: UnifiedDesignSystem.paddingM),
              Expanded(
                child: action.isOutlined
                    ? OutlinedButton.icon(
                        onPressed: action.onPressed,
                        style: UnifiedDesignSystem.secondaryButtonStyle,
                        icon: Icon(action.icon),
                        label: Text(
                          action.label,
                          style: UnifiedDesignSystem.labelMedium,
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: action.onPressed,
                        style: UnifiedDesignSystem.primaryButtonStyle,
                        icon: Icon(action.icon),
                        label: Text(
                          action.label,
                          style: UnifiedDesignSystem.labelMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
              ),
            ];
          })
          .expand((widgets) => widgets)
          .toList(),
    );
  }

  /// تحديث العناوين
  static Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: UnifiedDesignSystem.headingSmall,
    );
  }

  /// تحديث المسافات
  static Widget get smallSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingS);
  static Widget get mediumSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingM);
  static Widget get largeSpacing =>
      const SizedBox(height: UnifiedDesignSystem.paddingL);

  /// تحديث الحشو
  static EdgeInsets get defaultPadding =>
      const EdgeInsets.all(UnifiedDesignSystem.paddingM);
  static EdgeInsets get largePadding =>
      const EdgeInsets.all(UnifiedDesignSystem.paddingL);
}

/// فئة للإجراءات السريعة
class QuickAction {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isOutlined;

  const QuickAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isOutlined = false,
  });
}

/// مساعد لتحديث الألوان القديمة
class ColorMigrationHelper {
  static Color get primaryColor => UnifiedDesignSystem.primaryColor;
  static Color get successColor => UnifiedDesignSystem.successColor;
  static Color get warningColor => UnifiedDesignSystem.warningColor;
  static Color get errorColor => UnifiedDesignSystem.errorColor;
  static Color get infoColor => UnifiedDesignSystem.infoColor;
  static Color get accentColor =>
      UnifiedDesignSystem.infoColor; // تحويل accent إلى info

  /// تحويل ألوان AppTheme القديمة
  static Color getAppThemeColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'primary':
      case 'primarycolor':
        return primaryColor;
      case 'success':
      case 'successcolor':
        return successColor;
      case 'warning':
      case 'warningcolor':
        return warningColor;
      case 'error':
      case 'errorcolor':
        return errorColor;
      case 'info':
      case 'infocolor':
        return infoColor;
      case 'accent':
      case 'accentcolor':
        return accentColor;
      default:
        return primaryColor;
    }
  }
}

/// مساعد لتحديث أنماط النصوص
class TextStyleMigrationHelper {
  static TextStyle get headingLarge => UnifiedDesignSystem.headingLarge;
  static TextStyle get headingMedium => UnifiedDesignSystem.headingMedium;
  static TextStyle get headingSmall => UnifiedDesignSystem.headingSmall;
  static TextStyle get bodyLarge => UnifiedDesignSystem.bodyLarge;
  static TextStyle get bodyMedium => UnifiedDesignSystem.bodyMedium;
  static TextStyle get bodySmall => UnifiedDesignSystem.bodySmall;
  static TextStyle get labelLarge => UnifiedDesignSystem.labelLarge;
  static TextStyle get labelMedium => UnifiedDesignSystem.labelMedium;

  /// تحويل أنماط AppTheme القديمة
  static TextStyle getAppThemeStyle(String styleName) {
    switch (styleName.toLowerCase()) {
      case 'heading':
      case 'headingstyle':
        return headingLarge;
      case 'subheading':
      case 'subheadingstyle':
        return headingMedium;
      case 'title':
      case 'titlestyle':
        return headingSmall;
      case 'body':
      case 'bodystyle':
        return bodyLarge;
      case 'caption':
      case 'captionstyle':
        return bodyMedium;
      case 'label':
      case 'labelstyle':
        return labelMedium;
      default:
        return bodyLarge;
    }
  }
}
