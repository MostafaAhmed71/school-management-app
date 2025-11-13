import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../providers/user_management_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_app_bar.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);
    final userProvider =
        Provider.of<UserManagementProvider>(context, listen: false);

    await Future.wait([
      homeworkProvider.loadHomeworks(),
      weeklyPlanProvider.loadWeeklyPlans(),
      userProvider.loadUsers(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser!;

    // Only principals can access this screen
    if (currentUser.role != UserRole.principal) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('غير مصرح'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('ليس لديك صلاحية للوصول لهذه الصفحة'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: CustomAppBar(
        title: 'التقارير والإحصائيات',
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          AppBarIconButton(
            icon: Icons.file_download,
            onPressed: _exportAllReports,
            tooltip: 'تصدير جميع التقارير',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overview Cards
              const Text(
                'نظرة عامة',
                style: UnifiedDesignSystem.headingLarge,
              ),
              const SizedBox(height: 16),
              _buildOverviewCards(),
              const SizedBox(height: 24),

              // Users Statistics
              const Text(
                'إحصائيات المستخدمين',
                style: UnifiedDesignSystem.headingLarge,
              ),
              const SizedBox(height: 16),
              _buildUsersStatistics(),
              const SizedBox(height: 24),

              // Homework Statistics
              const Text(
                'إحصائيات الواجبات',
                style: UnifiedDesignSystem.headingLarge,
              ),
              const SizedBox(height: 16),
              _buildHomeworkStatistics(),
              const SizedBox(height: 24),

              // Weekly Plans Statistics
              const Text(
                'إحصائيات الخطط الأسبوعية',
                style: UnifiedDesignSystem.headingLarge,
              ),
              const SizedBox(height: 16),
              _buildWeeklyPlansStatistics(),
              const SizedBox(height: 24),

              // Activity Timeline (placeholder)
              const Text(
                'النشاط الأخير',
                style: UnifiedDesignSystem.headingLarge,
              ),
              const SizedBox(height: 16),
              _buildActivityTimeline(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCards() {
    return Consumer3<HomeworkProvider, WeeklyPlanProvider,
        UserManagementProvider>(
      builder:
          (context, homeworkProvider, weeklyPlanProvider, userProvider, child) {
        final homeworkStats = homeworkProvider.getHomeworkStatistics();
        final planStats = weeklyPlanProvider.getWeeklyPlanStatistics();
        final userStats = userProvider.getUserStatistics();

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              title: 'إجمالي الواجبات',
              value: '${homeworkStats['total'] ?? 0}',
              icon: Icons.assignment,
              color: UnifiedDesignSystem.primaryColor,
            ),
            _buildStatCard(
              title: 'الخطط الأسبوعية',
              value: '${planStats['total'] ?? 0}',
              icon: Icons.calendar_view_week,
              color: UnifiedDesignSystem.warningColor,
            ),
            _buildStatCard(
              title: 'المستخدمين النشطين',
              value: '${userStats['active'] ?? 0}',
              icon: Icons.people,
              color: UnifiedDesignSystem.successColor,
            ),
            _buildStatCard(
              title: 'إجمالي المستخدمين',
              value: '${userStats['total'] ?? 0}',
              icon: Icons.group,
              color: UnifiedDesignSystem.infoColor,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: UnifiedDesignSystem.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersStatistics() {
    return Consumer<UserManagementProvider>(
      builder: (context, userProvider, child) {
        final stats = userProvider.getUserStatistics();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.people, color: UnifiedDesignSystem.primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'توزيع المستخدمين',
                      style: UnifiedDesignSystem.headingMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildStatRow('المعلمين', '${stats['teachers']}', Colors.blue),
                _buildStatRow(
                    'وكلاء المراحل', '${stats['deputies']}', Colors.orange),
                _buildStatRow('المديرين', '${stats['principals']}', Colors.red),
                const Divider(),
                _buildStatRow('النشطين', '${stats['active']}', Colors.green),
                _buildStatRow(
                    'غير النشطين', '${stats['inactive']}', Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeworkStatistics() {
    return Consumer<HomeworkProvider>(
      builder: (context, homeworkProvider, child) {
        final stats = homeworkProvider.getHomeworkStatistics();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.assignment,
                        color: UnifiedDesignSystem.primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'إحصائيات الواجبات',
                      style: UnifiedDesignSystem.headingMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildStatRow('إجمالي الواجبات', '${stats['total']}',
                    UnifiedDesignSystem.primaryColor),
                _buildStatRow(
                    'هذا الأسبوع', '${stats['thisWeek']}', Colors.blue),
                _buildStatRow(
                    'هذا الشهر', '${stats['thisMonth']}', Colors.green),
                _buildStatRow(
                    'المنتهية الصلاحية', '${stats['overdue']}', Colors.red),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeeklyPlansStatistics() {
    return Consumer<WeeklyPlanProvider>(
      builder: (context, weeklyPlanProvider, child) {
        final stats = weeklyPlanProvider.getWeeklyPlanStatistics();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.calendar_view_week,
                        color: UnifiedDesignSystem.primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'إحصائيات الخطط الأسبوعية',
                      style: UnifiedDesignSystem.headingMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildStatRow('إجمالي الخطط', '${stats['total']}',
                    UnifiedDesignSystem.primaryColor),
                _buildStatRow(
                    'هذا الأسبوع', '${stats['thisWeek']}', Colors.blue),
                _buildStatRow(
                    'هذا الشهر', '${stats['thisMonth']}', Colors.green),
                _buildStatRow(
                    'المكتملة', '${stats['completed']}', Colors.green),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityTimeline() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.timeline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'سجل النشاط قيد التطوير',
              style: UnifiedDesignSystem.headingMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'سيتم عرض آخر الأنشطة والتحديثات هنا',
              style: UnifiedDesignSystem.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: UnifiedDesignSystem.bodyLarge),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportAllReports() async {
    // TODO: Implement export functionality
    Helpers.showSnackBar(context, 'تصدير التقارير (قيد التطوير)');
  }
}
