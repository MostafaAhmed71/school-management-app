import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management/screens/weekly_plan/enhanced_create_weekly_plan_screen.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive_breakpoints.dart';
import '../../utils/helpers.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/responsive/responsive_builder.dart';
import '../../widgets/responsive/responsive_navigation.dart';
import '../../widgets/recent_activities.dart';
import '../homework/homework_list_screen.dart';
import '../homework/create_homework_screen.dart';
import '../weekly_plan/weekly_plan_list_screen.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';
import '../search/advanced_search_screen.dart';
import '../auth/responsive_login_screen.dart';

class ResponsiveTeacherDashboard extends StatefulWidget {
  const ResponsiveTeacherDashboard({super.key});

  @override
  State<ResponsiveTeacherDashboard> createState() =>
      _ResponsiveTeacherDashboardState();
}

class _ResponsiveTeacherDashboardState
    extends State<ResponsiveTeacherDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _DashboardHomeScreen(),
    const HomeworkListScreen(),
    const WeeklyPlanListScreen(),
    const ProfileScreen(),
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

      homeworkProvider.loadTeacherHomeworks(user.id);
      weeklyPlanProvider.loadTeacherWeeklyPlans(user.id);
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
      title: 'لوحة تحكم المعلم',
      items: ResponsiveNavigationHelper.createTeacherNavigation(
        currentIndex: _selectedIndex,
        onTap: _onNavigationTap,
      ),
      body: _screens[_selectedIndex],
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            context.pushWithTransition(
              const AdvancedSearchScreen(),
              type: TransitionType.slideAndFade,
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () {
            context.pushWithTransition(
              const NotificationsScreen(),
              type: TransitionType.slideAndFade,
            );
          },
        ),
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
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
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                context.pushWithTransition(
                  const CreateHomeworkScreen(),
                  type: TransitionType.slideFromBottom,
                );
              },
              child: const Icon(Icons.add),
            )
          : _selectedIndex == 2
              ? FloatingActionButton(
                  onPressed: () {
                    context.pushWithTransition(
                      const EnhancedCreateWeeklyPlanScreen(),
                      type: TransitionType.slideFromBottom,
                    );
                  },
                  child: const Icon(Icons.add),
                )
              : null,
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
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

/// الشاشة الرئيسية للوحة التحكم
class _DashboardHomeScreen extends StatelessWidget {
  const _DashboardHomeScreen();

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
                _buildStatsCards(context, deviceInfo),
                SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
                _buildQuickActions(context, deviceInfo),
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
                    Icons.person,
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
                      'مرحباً، ${user?.name ?? 'المعلم'}',
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(
                        height:
                            ResponsiveBreakpoints.getSpacing(context) * 0.5),
                    ResponsiveText.small(
                      'نتمنى لك يوماً دراسياً مثمراً',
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

  Widget _buildStatsCards(BuildContext context, DeviceInfo deviceInfo) {
    return ResponsiveGrid(
      mobileColumns: 2,
      tabletColumns: 2,
      desktopColumns: 4,
      children: [
        _buildStatCard(
          context,
          deviceInfo,
          'الواجبات',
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
        _buildStatCard(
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
        _buildStatCard(
          context,
          deviceInfo,
          'الواجبات المكتملة',
          Icons.check_circle,
          Colors.green,
          Selector<HomeworkProvider, int>(
            selector: (context, provider) => provider.homeworks.length ~/ 2,
            builder: (context, completed, child) {
              return ResponsiveText.title(
                '$completed',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              );
            },
          ),
        ),
        _buildStatCard(
          context,
          deviceInfo,
          'الواجبات المعلقة',
          Icons.pending,
          Colors.orange,
          Selector<HomeworkProvider, int>(
            selector: (context, provider) =>
                provider.homeworks.length - (provider.homeworks.length ~/ 2),
            builder: (context, pending, child) {
              return ResponsiveText.title(
                '$pending',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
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

  Widget _buildQuickActions(BuildContext context, DeviceInfo deviceInfo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ResponsiveText.title(
          'الإجراءات السريعة',
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
        ResponsiveGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 3,
          childAspectRatio: deviceInfo.type == DeviceType.mobile ? 3 : 2.5,
          children: [
            _buildActionCard(
              context,
              deviceInfo,
              'إنشاء واجب جديد',
              Icons.add_task,
              AppTheme.primaryColor,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CreateHomeworkScreen()),
                );
              },
            ),
            _buildActionCard(
              context,
              deviceInfo,
              'إنشاء خطة أسبوعية',
              Icons.calendar_month,
              AppTheme.accentColor,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const EnhancedCreateWeeklyPlanScreen()),
                );
              },
            ),
            _buildActionCard(
              context,
              deviceInfo,
              'عرض الواجبات',
              Icons.list_alt,
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const HomeworkListScreen()),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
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
