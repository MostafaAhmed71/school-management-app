import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive_breakpoints.dart';
import '../../utils/helpers.dart';
import '../../widgets/responsive/responsive_builder.dart';
import '../../widgets/responsive/responsive_navigation.dart';
import '../../widgets/recent_activities.dart';
import '../homework/aggregated_homework_list_screen.dart';
import '../weekly_plan/aggregated_weekly_plan_list_screen.dart';
import '../templates/templates_preview_screen.dart';
import '../export/export_screen.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';
import '../search/advanced_search_screen.dart';
import '../auth/responsive_login_screen.dart';

class ResponsiveDeputyDashboard extends StatefulWidget {
  const ResponsiveDeputyDashboard({super.key});

  @override
  State<ResponsiveDeputyDashboard> createState() =>
      _ResponsiveDeputyDashboardState();
}

class _ResponsiveDeputyDashboardState extends State<ResponsiveDeputyDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _DeputyDashboardHomeScreen(),
    const AggregatedHomeworkListScreen(),
    const AggregatedWeeklyPlanListScreen(),
    const TemplatesPreviewScreen(),
    const ExportScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null) {
      final homeworkProvider =
          Provider.of<HomeworkProvider>(context, listen: false);
      final weeklyPlanProvider =
          Provider.of<WeeklyPlanProvider>(context, listen: false);

      // تحميل البيانات حسب دور المستخدم
      switch (user.role) {
        case UserRole.teacher:
          homeworkProvider.loadTeacherHomeworks(user.id);
          weeklyPlanProvider.loadTeacherWeeklyPlans(user.id);
          break;
        case UserRole.deputy:
          // الوكيل يرى فقط بيانات مرحلته التعليمية
          if (user.educationLevel != null) {
            homeworkProvider.loadHomeworksByEducationLevel(
              user.educationLevel!,
              currentUser: user,
            );
            weeklyPlanProvider.loadWeeklyPlansByEducationLevel(
              user.educationLevel!,
              currentUser: user,
            );
          }
          break;
        case UserRole.principal:
          homeworkProvider.loadAllHomeworks(currentUser: user);
          weeklyPlanProvider.loadAllWeeklyPlans(currentUser: user);
          break;
      }
    }
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveNavigation(
      title: 'لوحة تحكم الوكيل',
      items: ResponsiveNavigationHelper.createDeputyNavigation(
        currentIndex: _selectedIndex,
        onTap: _onNavigationTap,
      ),
      body: _screens[_selectedIndex],
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AdvancedSearchScreen()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NotificationsScreen()),
            );
          },
        ),
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('الملف الشخصي'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'settings',
              child: ListTile(
                leading: Icon(Icons.settings),
                title: Text('الإعدادات'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout),
                title: Text('تسجيل الخروج'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'profile':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
      case 'logout':
        _handleLogout();
        break;
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await Helpers.showConfirmDialog(
      context,
      'تسجيل الخروج',
      'هل أنت متأكد من تسجيل الخروج؟',
    );

    if (confirmed == true && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.signOut();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
              builder: (context) => const ResponsiveLoginScreen()),
          (route) => false,
        );
      }
    }
  }
}

/// الشاشة الرئيسية للوحة تحكم الوكيل
class _DeputyDashboardHomeScreen extends StatelessWidget {
  const _DeputyDashboardHomeScreen();

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, deviceInfo) {
        return ResponsiveLayout(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(context, deviceInfo),
                SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
                _buildOverviewCards(context, deviceInfo),
                SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
                _buildManagementActions(context, deviceInfo),
                SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
                _buildRecentActivities(context, deviceInfo),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection(BuildContext context, DeviceInfo deviceInfo) {
    return Selector<AuthProvider, UserModel?>(
      selector: (context, provider) => provider.currentUser,
      builder: (context, user, child) {
        return ResponsiveCard(
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: deviceInfo.type == DeviceType.mobile ? 30 : 40,
                  backgroundColor: AppTheme.primaryColor,
                  child: Icon(
                    Icons.admin_panel_settings,
                    size: deviceInfo.type == DeviceType.mobile ? 30 : 40,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: ResponsiveBreakpoints.getSpacing(context)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResponsiveText.title(
                      'مرحباً، ${user?.name ?? 'الوكيل'}',
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(
                        height:
                            ResponsiveBreakpoints.getSpacing(context) * 0.5),
                    ResponsiveText.small(
                      'إدارة شاملة للواجبات والخطط الأسبوعية',
                      color: Colors.grey[600],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewCards(BuildContext context, DeviceInfo deviceInfo) {
    return ResponsiveGrid(
      mobileColumns: 2,
      tabletColumns: 3,
      desktopColumns: 5,
      children: [
        _buildOverviewCard(
          context,
          deviceInfo,
          'إجمالي الواجبات',
          Icons.assignment,
          AppTheme.primaryColor,
          Selector<HomeworkProvider, int>(
            selector: (context, provider) => provider.homeworks.length,
            builder: (context, count, child) {
              return ResponsiveText.title(
                '$count',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              );
            },
          ),
        ),
        _buildOverviewCard(
          context,
          deviceInfo,
          'الخطط الأسبوعية',
          Icons.calendar_today,
          AppTheme.accentColor,
          Selector<WeeklyPlanProvider, int>(
            selector: (context, provider) => provider.weeklyPlans.length,
            builder: (context, count, child) {
              return ResponsiveText.title(
                '$count',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              );
            },
          ),
        ),
        _buildOverviewCard(
          context,
          deviceInfo,
          'المعلمين النشطين',
          Icons.people,
          Colors.green,
          const ResponsiveText.title(
            '12', // قيمة وهمية
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        _buildOverviewCard(
          context,
          deviceInfo,
          'القوالب المتاحة',
          Icons.description,
          Colors.blue,
          const ResponsiveText.title(
            '8', // قيمة وهمية
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        _buildOverviewCard(
          context,
          deviceInfo,
          'التصديرات اليوم',
          Icons.file_download,
          Colors.orange,
          const ResponsiveText.title(
            '5', // قيمة وهمية
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard(
    BuildContext context,
    DeviceInfo deviceInfo,
    String title,
    IconData icon,
    Color color,
    Widget valueWidget,
  ) {
    return Container(
      padding: EdgeInsets.all(ResponsiveBreakpoints.getSpacing(context)),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
            deviceInfo.type == DeviceType.mobile ? 12 : 16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: deviceInfo.type == DeviceType.mobile ? 24 : 32,
              ),
              valueWidget,
            ],
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveText.small(
            title,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  Widget _buildManagementActions(BuildContext context, DeviceInfo deviceInfo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ResponsiveText.title(
          'إدارة النظام',
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
        ResponsiveGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 4,
          childAspectRatio: deviceInfo.type == DeviceType.mobile ? 3 : 2.5,
          children: [
            _buildManagementCard(
              context,
              deviceInfo,
              'عرض جميع الواجبات',
              Icons.list_alt,
              AppTheme.primaryColor,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const AggregatedHomeworkListScreen()),
                );
              },
            ),
            _buildManagementCard(
              context,
              deviceInfo,
              'إدارة الخطط الأسبوعية',
              Icons.calendar_month,
              AppTheme.accentColor,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const AggregatedWeeklyPlanListScreen()),
                );
              },
            ),
            _buildManagementCard(
              context,
              deviceInfo,
              'القوالب الجاهزة',
              Icons.description,
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const TemplatesPreviewScreen()),
                );
              },
            ),
            _buildManagementCard(
              context,
              deviceInfo,
              'تصدير البيانات',
              Icons.file_download,
              Colors.green,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ExportScreen()),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildManagementCard(
    BuildContext context,
    DeviceInfo deviceInfo,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ResponsiveCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
            deviceInfo.type == DeviceType.mobile ? 8 : 12),
        child: Padding(
          padding: EdgeInsets.all(ResponsiveBreakpoints.getSpacing(context)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: deviceInfo.type == DeviceType.mobile ? 32 : 40,
                color: color,
              ),
              SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
              ResponsiveText.small(
                title,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w500,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivities(BuildContext context, DeviceInfo deviceInfo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ResponsiveText.title(
          'الأنشطة الأخيرة',
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
        ResponsiveCard(
          child: SizedBox(
            height: deviceInfo.type == DeviceType.mobile ? 200 : 300,
            child: const RecentActivities(),
          ),
        ),
      ],
    );
  }
}
