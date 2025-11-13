import 'package:flutter/material.dart';
import '../../utils/responsive_breakpoints.dart';
import '../../utils/app_theme.dart';

/// عنصر التنقل
class NavigationItem {
  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final VoidCallback onTap;
  final bool isActive;

  NavigationItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.onTap,
    this.isActive = false,
  });
}

/// نظام التنقل المتجاوب
class ResponsiveNavigation extends StatelessWidget {
  final List<NavigationItem> items;
  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showAppBar;

  const ResponsiveNavigation({
    super.key,
    required this.items,
    required this.body,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveBreakpoints.shouldShowPersistentSidebar(context)) {
      return _buildDesktopLayout(context);
    } else if (ResponsiveBreakpoints.shouldUseTabBar(context)) {
      return _buildTabletLayout(context);
    } else {
      return _buildMobileLayout(context);
    }
  }

  /// تخطيط الديسكتوب مع الشريط الجانبي
  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                if (showAppBar) _buildDesktopAppBar(context),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }

  /// تخطيط التابلت مع التبويبات
  Widget _buildTabletLayout(BuildContext context) {
    return DefaultTabController(
      length: items.length,
      child: Scaffold(
        appBar: showAppBar ? _buildTabletAppBar(context) : null,
        body: body,
        floatingActionButton: floatingActionButton,
      ),
    );
  }

  /// تخطيط الموبايل مع شريط التنقل السفلي
  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? _buildMobileAppBar(context) : null,
      body: body,
      bottomNavigationBar: _buildBottomNavigationBar(context),
      floatingActionButton: floatingActionButton,
      drawer: _buildMobileDrawer(context),
    );
  }

  /// الشريط الجانبي للديسكتوب
  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: ResponsiveBreakpoints.getSidebarWidth(context),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.05),
        border: Border(
          right: BorderSide(
            color: Colors.grey.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // رأس الشريط الجانبي
          Container(
            height: 80,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'إدارة المدرسة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          
          // عناصر التنقل
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildSidebarItem(context, item);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// عنصر في الشريط الجانبي
  Widget _buildSidebarItem(BuildContext context, NavigationItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: ListTile(
        leading: Icon(
          item.isActive ? (item.activeIcon ?? item.icon) : item.icon,
          color: item.isActive ? AppTheme.primaryColor : Colors.grey[600],
        ),
        title: Text(
          item.label,
          style: TextStyle(
            color: item.isActive ? AppTheme.primaryColor : Colors.grey[800],
            fontWeight: item.isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        selected: item.isActive,
        selectedTileColor: AppTheme.primaryColor.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        onTap: item.onTap,
      ),
    );
  }

  /// شريط التطبيق للديسكتوب
  PreferredSizeWidget _buildDesktopAppBar(BuildContext context) {
    return AppBar(
      title: title != null ? Text(title!) : null,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 1,
      automaticallyImplyLeading: false,
      actions: actions,
    );
  }

  /// شريط التطبيق للتابلت مع التبويبات
  PreferredSizeWidget _buildTabletAppBar(BuildContext context) {
    return AppBar(
      title: title != null ? Text(title!) : null,
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      actions: actions,
      bottom: TabBar(
        tabs: items.map((item) => Tab(
          icon: Icon(item.icon),
          text: item.label,
        )).toList(),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
      ),
    );
  }

  /// شريط التطبيق للموبايل
  PreferredSizeWidget _buildMobileAppBar(BuildContext context) {
    return AppBar(
      title: title != null ? Text(title!) : null,
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      actions: actions,
    );
  }

  /// شريط التنقل السفلي للموبايل
  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: items.indexWhere((item) => item.isActive),
      onTap: (index) => items[index].onTap(),
      selectedItemColor: AppTheme.primaryColor,
      unselectedItemColor: Colors.grey,
      items: items.map((item) => BottomNavigationBarItem(
        icon: Icon(item.icon),
        activeIcon: Icon(item.activeIcon ?? item.icon),
        label: item.label,
      )).toList(),
    );
  }

  /// الدرج الجانبي للموبايل
  Widget _buildMobileDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // رأس الدرج
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: AppTheme.primaryColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'إدارة المدرسة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // عناصر التنقل
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  leading: Icon(
                    item.isActive ? (item.activeIcon ?? item.icon) : item.icon,
                    color: item.isActive ? AppTheme.primaryColor : null,
                  ),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      color: item.isActive ? AppTheme.primaryColor : null,
                      fontWeight: item.isActive ? FontWeight.w600 : null,
                    ),
                  ),
                  selected: item.isActive,
                  onTap: () {
                    Navigator.pop(context); // إغلاق الدرج
                    item.onTap();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// مساعد لإنشاء التنقل المتجاوب
class ResponsiveNavigationHelper {
  /// إنشاء عناصر التنقل للمعلم
  static List<NavigationItem> createTeacherNavigation({
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return [
      NavigationItem(
        label: 'الرئيسية',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
        onTap: () => onTap(0),
        isActive: currentIndex == 0,
      ),
      NavigationItem(
        label: 'الواجبات',
        icon: Icons.assignment_outlined,
        activeIcon: Icons.assignment,
        onTap: () => onTap(1),
        isActive: currentIndex == 1,
      ),
      NavigationItem(
        label: 'الخطط الأسبوعية',
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today,
        onTap: () => onTap(2),
        isActive: currentIndex == 2,
      ),
      NavigationItem(
        label: 'الملف الشخصي',
        icon: Icons.person_outlined,
        activeIcon: Icons.person,
        onTap: () => onTap(3),
        isActive: currentIndex == 3,
      ),
    ];
  }

  /// إنشاء عناصر التنقل للوكيل
  static List<NavigationItem> createDeputyNavigation({
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return [
      NavigationItem(
        label: 'الرئيسية',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
        onTap: () => onTap(0),
        isActive: currentIndex == 0,
      ),
      NavigationItem(
        label: 'الواجبات',
        icon: Icons.assignment_outlined,
        activeIcon: Icons.assignment,
        onTap: () => onTap(1),
        isActive: currentIndex == 1,
      ),
      NavigationItem(
        label: 'الخطط الأسبوعية',
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today,
        onTap: () => onTap(2),
        isActive: currentIndex == 2,
      ),
      NavigationItem(
        label: 'القوالب',
        icon: Icons.description_outlined,
        activeIcon: Icons.description,
        onTap: () => onTap(3),
        isActive: currentIndex == 3,
      ),
      NavigationItem(
        label: 'التصدير',
        icon: Icons.file_download_outlined,
        activeIcon: Icons.file_download,
        onTap: () => onTap(4),
        isActive: currentIndex == 4,
      ),
    ];
  }

  /// إنشاء عناصر التنقل للمدير
  static List<NavigationItem> createPrincipalNavigation({
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return [
      NavigationItem(
        label: 'الرئيسية',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
        onTap: () => onTap(0),
        isActive: currentIndex == 0,
      ),
      NavigationItem(
        label: 'الواجبات',
        icon: Icons.assignment_outlined,
        activeIcon: Icons.assignment,
        onTap: () => onTap(1),
        isActive: currentIndex == 1,
      ),
      NavigationItem(
        label: 'الخطط الأسبوعية',
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today,
        onTap: () => onTap(2),
        isActive: currentIndex == 2,
      ),
      NavigationItem(
        label: 'القوالب',
        icon: Icons.description_outlined,
        activeIcon: Icons.description,
        onTap: () => onTap(3),
        isActive: currentIndex == 3,
      ),
      NavigationItem(
        label: 'الإدارة',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        onTap: () => onTap(4),
        isActive: currentIndex == 4,
      ),
      NavigationItem(
        label: 'التصدير',
        icon: Icons.file_download_outlined,
        activeIcon: Icons.file_download,
        onTap: () => onTap(5),
        isActive: currentIndex == 5,
      ),
    ];
  }
}
