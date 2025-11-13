import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';

import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/custom_app_bar.dart';
import '../auth/modern_login_screen.dart';
import '../homework/enhanced_homework_list_screen.dart';
import '../weekly_plan/enhanced_weekly_plan_list_screen.dart';
import '../profile/profile_screen.dart';
import '../templates/templates_preview_screen.dart';

class DeputyDashboard extends StatefulWidget {
  const DeputyDashboard({super.key});

  @override
  State<DeputyDashboard> createState() => _DeputyDashboardState();
}

class _DeputyDashboardState extends State<DeputyDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user?.educationLevel != null) {
      final homeworkProvider =
          Provider.of<HomeworkProvider>(context, listen: false);
      final weeklyPlanProvider =
          Provider.of<WeeklyPlanProvider>(context, listen: false);

      homeworkProvider.loadHomeworksByEducationLevel(user!.educationLevel!,
          currentUser: user);
      weeklyPlanProvider.loadWeeklyPlansByEducationLevel(user.educationLevel!,
          currentUser: user);
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await Helpers.showConfirmDialog(
      context,
      'تسجيل الخروج',
      'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
    );

    if (confirmed == true && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.signOut();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const ModernLoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final level = authProvider.currentUser?.educationLevel;
    final levelText =
        level != null ? Helpers.getEducationLevelArabic(level) : '';

    return PopScope(
      canPop: false, // منع الرجوع إلى شاشة تسجيل الدخول
      child: Scaffold(
        backgroundColor: UnifiedDesignSystem.backgroundColor,
        appBar: CustomAppBar(
          title: 'وكيل المرحلة $levelText',
          backgroundColor: UnifiedDesignSystem.primaryColor,
          foregroundColor: Colors.white,
          centerTitle: true,
          showLeading: false,
          actions: [
            AppBarIconButton(
              icon: Icons.notifications_outlined,
              onPressed: () {
                // TODO: Navigate to notifications
              },
              tooltip: 'الإشعارات',
            ),
            AppBarPopupMenu(
              items: const [
                PopupMenuItem(
                  value: 'profile',
                  child: ListTile(
                    leading: Icon(Icons.person_outlined),
                    title: Text('الملف الشخصي'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'settings',
                  child: ListTile(
                    leading: Icon(Icons.settings_outlined),
                    title: Text('الإعدادات'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: ListTile(
                    leading: Icon(Icons.logout, color: Colors.red),
                    title: Text('تسجيل الخروج',
                        style: TextStyle(color: Colors.red)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'profile':
                    context.pushWithTransition(
                      const ProfileScreen(),
                      type: TransitionType.slideAndFade,
                    );
                    break;
                  case 'settings':
                    // TODO: Navigate to settings
                    break;
                  case 'logout':
                    _handleLogout();
                    break;
                }
              },
            ),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: const [
            _DashboardHome(),
            _HomeworksTab(),
            _WeeklyPlansTab(),
            _TemplatesTab(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment),
              label: 'الواجبات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'الخطط الأسبوعية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.description_outlined),
              activeIcon: Icon(Icons.description),
              label: 'القوالب',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHome extends StatelessWidget {
  const _DashboardHome();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              final user = authProvider.currentUser;
              final level = user?.educationLevel;
              final levelText =
                  level != null ? Helpers.getEducationLevelArabic(level) : '';

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: UnifiedDesignSystem.primaryColor,
                        child: Text(
                          user?.name.substring(0, 1) ?? 'و',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مرحباً، ${user?.name ?? 'الوكيل'}',
                              style: UnifiedDesignSystem.headingMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'وكيل المرحلة $levelText',
                              style: UnifiedDesignSystem.bodyMedium.copyWith(
                                color: UnifiedDesignSystem.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'اليوم: ${Helpers.formatArabicDate(DateTime.now())}',
                              style: UnifiedDesignSystem.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Statistics Cards
          Consumer2<HomeworkProvider, WeeklyPlanProvider>(
            builder: (context, homeworkProvider, weeklyPlanProvider, child) {
              final homeworkStats = homeworkProvider.getHomeworkStatistics();
              final planStats = weeklyPlanProvider.getWeeklyPlanStatistics();

              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  DashboardCard(
                    title: 'إجمالي الواجبات',
                    value: '${homeworkStats['total'] ?? 0}',
                    icon: Icons.assignment,
                    color: UnifiedDesignSystem.primaryColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const EnhancedHomeworkListScreen(),
                        ),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'واجبات اليوم',
                    value: '${homeworkStats['today'] ?? 0}',
                    icon: Icons.today,
                    color: UnifiedDesignSystem.successColor,
                    onTap: () {
                      // TODO: Navigate to today's homework
                    },
                  ),
                  DashboardCard(
                    title: 'الخطط الأسبوعية',
                    value: '${planStats['total'] ?? 0}',
                    icon: Icons.calendar_view_week,
                    color: UnifiedDesignSystem.warningColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const EnhancedWeeklyPlanListScreen(),
                        ),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'قوالب جاهزة',
                    value: '${(homeworkStats['total'] ?? 0) ~/ 6}',
                    icon: Icons.description_outlined,
                    color: UnifiedDesignSystem.infoColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const TemplatesPreviewScreen(),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _HomeworksTab extends StatelessWidget {
  const _HomeworksTab();

  @override
  Widget build(BuildContext context) {
    return const EnhancedHomeworkListScreen();
  }
}

class _WeeklyPlansTab extends StatelessWidget {
  const _WeeklyPlansTab();

  @override
  Widget build(BuildContext context) {
    return const EnhancedWeeklyPlanListScreen();
  }
}

class _TemplatesTab extends StatelessWidget {
  const _TemplatesTab();

  @override
  Widget build(BuildContext context) {
    return const TemplatesPreviewScreen();
  }
}
