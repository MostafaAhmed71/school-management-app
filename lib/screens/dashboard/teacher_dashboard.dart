import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/responsive_helper.dart';
import '../../utils/helpers.dart';
import '../../utils/page_transitions.dart';
// تم إزالة mobile_optimizations.dart لأنه لم يعد مستخدماً
import '../../widgets/responsive/mobile_responsive_layout.dart';
import '../../widgets/custom_app_bar.dart';
import '../homework/homework_list_screen.dart';
import '../homework/create_homework_screen.dart';
import '../weekly_plan/weekly_plan_list_screen.dart';
import '../weekly_plan/enhanced_create_weekly_plan_screen.dart';
import '../teacher/my_schedule_screen.dart';
import '../teacher/my_subjects_screen.dart';
import '../teacher_setup/teacher_basic_setup_screen.dart';
import '../profile/profile_screen.dart';
import '../communication/communication_reports_screen.dart';
import '../communication/teacher_reports_view_screen.dart';
import '../../providers/teacher_setup_provider.dart';
import '../profile/teacher_profile_update_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';
import '../search/advanced_search_screen.dart';
import '../auth/modern_login_screen.dart';
import '../reports/teacher_observation_reports_screen.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
    _checkSetupCompletion();
  }

  void _checkSetupCompletion() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final setupProvider =
          Provider.of<TeacherSetupProvider>(context, listen: false);
      final user = authProvider.currentUser;

      if (user == null) return;

      // أولاً: التحقق من رقم الهاتف
      if (user.phoneNumber == null || user.phoneNumber!.isEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const TeacherProfileUpdateScreen(),
          ),
        );
        return;
      }

      // ثانياً: التحقق من إكمال الإعداد
      try {
        await setupProvider.loadTeacherSetup(user.id);

        if (!setupProvider.hasSetup || !setupProvider.isSetupComplete) {
          // المعلم لم يكمل الإعداد، توجيه لشاشة الإعداد
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const TeacherBasicSetupScreen(),
              ),
            );
          }
        }
      } catch (e) {
        // في حالة الخطأ، افترض أن المعلم يحتاج للإعداد
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const TeacherBasicSetupScreen(),
            ),
          );
        }
      }
    });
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
          title: 'لوحة تحكم المعلم',
          backgroundColor: UnifiedDesignSystem.primaryColor,
          foregroundColor: Colors.white,
          centerTitle: true,
          actions: [
            AppBarIconButton(
              icon: Icons.search,
              onPressed: () {
                context.pushWithTransition(
                  const AdvancedSearchScreen(),
                  type: TransitionType.slideAndFade,
                );
              },
              tooltip: 'البحث المتقدم',
            ),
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
                    leading: Icon(Icons.person_outlined,
                        color: UnifiedDesignSystem.textPrimary),
                    title: Text('الملف الشخصي',
                        style: UnifiedDesignSystem.bodyLarge),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'settings',
                  child: ListTile(
                    leading: Icon(Icons.settings_outlined,
                        color: UnifiedDesignSystem.textPrimary),
                    title:
                        Text('الإعدادات', style: UnifiedDesignSystem.bodyLarge),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: ListTile(
                    leading: const Icon(Icons.logout,
                        color: UnifiedDesignSystem.errorColor),
                    title: Text('تسجيل الخروج',
                        style: UnifiedDesignSystem.bodyLarge
                            .copyWith(color: UnifiedDesignSystem.errorColor)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
        body: ResponsiveContainer(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              const _DashboardHome(),
              const _HomeworksTab(),
              const _WeeklyPlansTab(),
              _ReportsTab(),
              const MyScheduleScreen(),
              const MySubjectsScreen(),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: UnifiedDesignSystem.cardColor,
          selectedItemColor: UnifiedDesignSystem.primaryColor,
          unselectedItemColor:
              UnifiedDesignSystem.textPrimary.withValues(alpha: 0.6),
          selectedLabelStyle: UnifiedDesignSystem.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: UnifiedDesignSystem.bodySmall,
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
              label: 'الخطة الأسبوعية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assessment_outlined),
              activeIcon: Icon(Icons.assessment),
              label: 'التقارير',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.schedule_outlined),
              activeIcon: Icon(Icons.schedule),
              label: 'جدولي',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.book_outlined),
              activeIcon: Icon(Icons.book),
              label: 'موادي',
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
    return MobileResponsiveLayout(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section - Modern Design
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                final user = authProvider.currentUser;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        UnifiedDesignSystem.primaryColor,
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            user?.name.substring(0, 1) ?? 'م',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مرحباً، ${user?.name ?? 'المعلم'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'اليوم: ${Helpers.formatArabicDate(DateTime.now())}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 14,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Statistics - Modern Grid without Cards
            Selector2<HomeworkProvider, WeeklyPlanProvider,
                Map<String, dynamic>>(
              selector: (context, homeworkProvider, weeklyPlanProvider) {
                return {
                  'homeworkStats': homeworkProvider.getHomeworkStatistics(),
                  'planStats': weeklyPlanProvider.getWeeklyPlanStatistics(),
                };
              },
              builder: (context, stats, child) {
                final homeworkStats =
                    stats['homeworkStats'] as Map<String, dynamic>;
                final planStats = stats['planStats'] as Map<String, dynamic>;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final int crossAxisCount =
                        constraints.maxWidth > 600 ? 4 : 2;
                    const double spacing = 16;

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: spacing,
                      crossAxisSpacing: spacing,
                      childAspectRatio: constraints.maxWidth > 600 ? 1.1 : 0.85,
                      children: [
                        _ModernStatItem(
                          title: 'إجمالي الواجبات',
                          value: '${homeworkStats['total'] ?? 0}',
                          icon: Icons.assignment_outlined,
                          color: UnifiedDesignSystem.primaryColor,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    const HomeworkListScreen(),
                              ),
                            );
                          },
                        ),
                        _ModernStatItem(
                          title: 'واجبات اليوم',
                          value: '${homeworkStats['today'] ?? 0}',
                          icon: Icons.today_outlined,
                          color: UnifiedDesignSystem.successColor,
                          onTap: () {},
                        ),
                        _ModernStatItem(
                          title: 'الخطط الأسبوعية',
                          value: '${planStats['total'] ?? 0}',
                          icon: Icons.calendar_view_week_outlined,
                          color: UnifiedDesignSystem.warningColor,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    const WeeklyPlanListScreen(),
                              ),
                            );
                          },
                        ),
                        _ModernStatItem(
                          title: 'هذا الأسبوع',
                          value: '${homeworkStats['thisWeek'] ?? 0}',
                          icon: Icons.date_range_outlined,
                          color: UnifiedDesignSystem.infoColor,
                          onTap: () {},
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 40),

            // Quick Actions - Modern List Style
            const Text(
              'الإجراءات السريعة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                color: UnifiedDesignSystem.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const _ModernQuickActions(),
            const SizedBox(height: 40),

            // Recent Activities - Modern Design
            const Text(
              'الأنشطة الحديثة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                color: UnifiedDesignSystem.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const _ModernRecentActivities(),
          ],
        ),
      ),
    );
  }
}

// Modern Stat Item Widget
class _ModernStatItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ModernStatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontFamily: 'Cairo',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: UnifiedDesignSystem.textSecondary,
                    fontFamily: 'Cairo',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Modern Quick Actions
class _ModernQuickActions extends StatelessWidget {
  const _ModernQuickActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ModernActionItem(
          icon: Icons.add_circle_outline,
          title: 'إضافة واجب',
          color: UnifiedDesignSystem.primaryColor,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CreateHomeworkScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ModernActionItem(
          icon: Icons.calendar_today_outlined,
          title: 'خطة أسبوعية',
          color: UnifiedDesignSystem.warningColor,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const EnhancedCreateWeeklyPlanScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ModernActionItem(
          icon: Icons.chat_bubble_outline,
          title: 'تقرير تواصل',
          color: Colors.orange,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CommunicationReportsScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ModernActionItem(
          icon: Icons.assessment_outlined,
          title: 'تقاريري',
          color: UnifiedDesignSystem.successColor,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const TeacherReportsViewScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ModernActionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ModernActionItem({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: color, width: 4),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: UnifiedDesignSystem.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Modern Recent Activities
class _ModernRecentActivities extends StatelessWidget {
  const _ModernRecentActivities();

  @override
  Widget build(BuildContext context) {
    return Consumer2<HomeworkProvider, WeeklyPlanProvider>(
      builder: (context, homeworkProvider, weeklyPlanProvider, child) {
        final recentHomeworks = homeworkProvider.homeworks.take(3).toList();
        final recentPlans = weeklyPlanProvider.weeklyPlans.take(2).toList();

        if (recentHomeworks.isEmpty && recentPlans.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد أنشطة حديثة',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            ...recentHomeworks.map((homework) => _ModernActivityItem(
                  icon: Icons.assignment_outlined,
                  iconColor: UnifiedDesignSystem.primaryColor,
                  title: 'واجب ${homework.subject}',
                  subtitle:
                      '${homework.educationLevelArabic} ${homework.grade}${homework.sectionsText}',
                  time: Helpers.formatDateTime(homework.createdAt),
                )),
            ...recentPlans.map((plan) => _ModernActivityItem(
                  icon: Icons.calendar_today_outlined,
                  iconColor: UnifiedDesignSystem.warningColor,
                  title: 'خطة الأسبوع ${plan.weekNumber}',
                  subtitle:
                      '${plan.educationLevelArabic} ${plan.grade}${plan.section}',
                  time: Helpers.formatDateTime(plan.createdAt),
                )),
          ],
        );
      },
    );
  }
}

class _ModernActivityItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  const _ModernActivityItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: UnifiedDesignSystem.dividerColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: UnifiedDesignSystem.textSecondary,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              color: UnifiedDesignSystem.textHint,
              fontFamily: 'Cairo',
            ),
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
    return const HomeworkListScreen();
  }
}

class _WeeklyPlansTab extends StatelessWidget {
  const _WeeklyPlansTab();

  @override
  Widget build(BuildContext context) {
    return const WeeklyPlanListScreen();
  }
}

class _ReportsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const TeacherObservationReportsScreen();
  }
}
