import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../providers/subject_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/dashboard_migration_helper.dart';
import '../../utils/helpers.dart';
import '../../utils/page_transitions.dart';

import '../../widgets/dashboard_card.dart';
import '../../widgets/custom_app_bar.dart';
import '../auth/modern_login_screen.dart';
import '../admin/users_list_screen.dart';
import '../homework/modern_homework_screen.dart';
import '../weekly_plan/enhanced_weekly_plan_list_screen.dart';
import '../profile/profile_screen.dart';
import '../templates/templates_preview_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';
import '../admin/subjects_management_screen.dart';
import '../admin/parent_subjects_management_screen.dart';
import '../admin/simple_monitoring_screen.dart';
import '../communication/communication_reports_screen.dart';
import '../reports/student_observation_reports_list_screen.dart';
import '../admin/update_old_reports_screen.dart';
import '../admin/teacher_subject_assignment_screen.dart';

class PrincipalDashboard extends StatefulWidget {
  const PrincipalDashboard({super.key});

  @override
  State<PrincipalDashboard> createState() => _PrincipalDashboardState();
}

class _PrincipalDashboardState extends State<PrincipalDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // تأجيل تحميل البيانات لتجنب استدعاء notifyListeners أثناء البناء
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);

    homeworkProvider.loadAllHomeworks();
    weeklyPlanProvider.loadAllWeeklyPlans();
    subjectProvider.loadAllSubjects();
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
    return PopScope(
      canPop: false, // منع الرجوع إلى شاشة تسجيل الدخول
      child: Scaffold(
        backgroundColor: UnifiedDesignSystem.backgroundColor,
        appBar: CustomAppBar(
          title: 'لوحة تحكم المدير',
          backgroundColor: UnifiedDesignSystem.primaryColor,
          foregroundColor: Colors.white,
          centerTitle: true,
          actions: [
            AppBarIconButton(
              icon: Icons.notifications_outlined,
              onPressed: () {
                context.pushWithTransition(
                  const NotificationsScreen(),
                  type: TransitionType.slideAndFade,
                );
              },
              tooltip: 'الإشعارات',
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'profile':
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                    break;
                  case 'settings':
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                    break;
                  case 'logout':
                    _handleLogout();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: ListTile(
                    leading: Icon(Icons.person_outlined),
                    title: Text('الملف الشخصي'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'settings',
                  child: ListTile(
                    leading: Icon(Icons.settings_outlined),
                    title: Text('الإعدادات'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'logout',
                  child: ListTile(
                    leading: Icon(Icons.logout, color: Colors.red),
                    title: Text('تسجيل الخروج',
                        style: TextStyle(color: Colors.red)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            const _DashboardHome(),
            const _HomeworksTab(),
            const _WeeklyPlansTab(),
            _ReportsTab(),
            const _TemplatesTab(),
            const _ManagementTab(),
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
              label: 'الخطط',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assessment_outlined),
              activeIcon: Icon(Icons.assessment),
              label: 'التقارير',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.description_outlined),
              activeIcon: Icon(Icons.description),
              label: 'القوالب',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'الإدارة',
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

              return DashboardMigrationHelper.buildWelcomeCard(
                name: user?.name ?? 'المدير',
                role: 'مدير المدرسة',
                subtitle: 'اليوم: ${Helpers.formatArabicDate(DateTime.now())}',
              );
            },
          ),
          const SizedBox(height: 16),

          // Statistics Cards - محسن باستخدام Selector
          Selector3<HomeworkProvider, WeeklyPlanProvider, SubjectProvider,
              Map<String, dynamic>>(
            selector: (context, homeworkProvider, weeklyPlanProvider,
                subjectProvider) {
              return {
                'homeworkStats': homeworkProvider.getHomeworkStatistics(),
                'planStats': weeklyPlanProvider.getWeeklyPlanStatistics(),
                'subjectsCount': subjectProvider.subjects.length,
              };
            },
            builder: (context, stats, child) {
              final homeworkStats =
                  stats['homeworkStats'] as Map<String, dynamic>;
              final planStats = stats['planStats'] as Map<String, dynamic>;
              final subjectsCount = stats['subjectsCount'] as int;

              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: UnifiedDesignSystem.paddingM,
                mainAxisSpacing: UnifiedDesignSystem.paddingM,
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
                          builder: (context) => const ModernHomeworkScreen(),
                        ),
                      );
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
                    title: 'المواد الدراسية',
                    value: '$subjectsCount',
                    icon: Icons.book,
                    color: UnifiedDesignSystem.successColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const SubjectsManagementScreen(),
                        ),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'المستخدمين',
                    value: '0', // TODO: Get users count
                    icon: Icons.people,
                    color: UnifiedDesignSystem.infoColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const UsersListScreen(),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Education Level Statistics
          const Text(
            'إحصائيات المراحل التعليمية',
            style: UnifiedDesignSystem.headingSmall,
          ),
          const SizedBox(height: 16),
          Consumer2<HomeworkProvider, WeeklyPlanProvider>(
            builder: (context, homeworkProvider, weeklyPlanProvider, child) {
              final homeworkStats = homeworkProvider.getHomeworkStatistics();
              final planStats = weeklyPlanProvider.getWeeklyPlanStatistics();

              return Row(
                children: [
                  Expanded(
                    child: Card(
                      color: UnifiedDesignSystem.successColor
                          .withValues(alpha: 0.1),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(UnifiedDesignSystem.paddingM),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.school,
                              color: UnifiedDesignSystem.successColor,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'متوسط',
                              style: UnifiedDesignSystem.headingSmall
                                  .copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'خطط: ${planStats['middle'] ?? 0}',
                              style: UnifiedDesignSystem.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Card(
                      color: UnifiedDesignSystem.warningColor
                          .withValues(alpha: 0.1),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(UnifiedDesignSystem.paddingM),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.account_balance,
                              color: UnifiedDesignSystem.warningColor,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ثانوي',
                              style: UnifiedDesignSystem.headingSmall
                                  .copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'خطط: ${planStats['high'] ?? 0}',
                              style: UnifiedDesignSystem.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Quick Actions
          const Text(
            'الإجراءات السريعة',
            style: UnifiedDesignSystem.headingSmall,
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.5,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const UsersListScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add),
                label: const Text('إدارة المستخدمين'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CommunicationReportsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('مراجعة التقارير'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeworksTab extends StatelessWidget {
  const _HomeworksTab();

  @override
  Widget build(BuildContext context) {
    return const ModernHomeworkScreen();
  }
}

class _WeeklyPlansTab extends StatelessWidget {
  const _WeeklyPlansTab();

  @override
  Widget build(BuildContext context) {
    return const EnhancedWeeklyPlanListScreen();
  }
}

class _ManagementTab extends StatelessWidget {
  const _ManagementTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.people,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('إدارة المستخدمين'),
              subtitle: const Text('إضافة وتعديل وحذف المستخدمين'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const UsersListScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.monitor_heart,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('مراقبة المعلمين'),
              subtitle: const Text('مراقبة نشاط المعلمين والواجبات والخطط'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const SimpleMonitoringScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_ind,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('إسناد المواد للمعلمين'),
              subtitle: const Text('إدارة المواد المسندة لكل معلم'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const TeacherSubjectAssignmentScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.family_restroom,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('إدارة المواد المتاحة لولي الأمر'),
              subtitle: const Text('تحديد المواد التي تظهر لولي الأمر في طلب الملاحظة'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ParentSubjectsManagementScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.update, color: Colors.orange),
              title: const Text('تحديث التقارير القديمة'),
              subtitle: const Text(
                  'إضافة أرقام الجوالات ومعلومات الصفوف للتقارير القديمة'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const UpdateOldReportsScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const StudentObservationReportsListScreen();
  }
}

class _TemplatesTab extends StatelessWidget {
  const _TemplatesTab();

  @override
  Widget build(BuildContext context) {
    return const TemplatesPreviewScreen();
  }
}
