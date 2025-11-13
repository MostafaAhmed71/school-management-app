import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/homework_provider.dart';
import '../providers/weekly_plan_provider.dart';
import '../providers/user_management_provider.dart';
import '../utils/unified_design_system.dart';
import '../utils/helpers.dart';
import '../widgets/enhanced_dashboard_cards.dart';
import '../models/user_model.dart';

/// Enhanced Dashboard Home with modern analytics and charts
class EnhancedDashboardHome extends StatefulWidget {
  const EnhancedDashboardHome({super.key});

  @override
  State<EnhancedDashboardHome> createState() => _EnhancedDashboardHomeState();
}

class _EnhancedDashboardHomeState extends State<EnhancedDashboardHome>
    with TickerProviderStateMixin {
  late AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, UserModel?>(
      selector: (context, provider) => provider.currentUser,
      builder: (context, user, child) {
        if (user == null) {
          return UnifiedDesignSystem.buildEmptyStateEnhanced(
            icon: Icons.person_outline,
            title: 'لم يتم العثور على بيانات',
            message: 'لا يمكن تحميل بيانات المستخدم',
          );
        }

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                UnifiedDesignSystem.backgroundColor,
                UnifiedDesignSystem.backgroundColor.withValues(alpha: 0.8),
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Header
                _buildWelcomeHeader(user),

                const SizedBox(height: UnifiedDesignSystem.paddingXL),

                // Quick Stats
                _buildQuickStats(user),

                const SizedBox(height: UnifiedDesignSystem.paddingXL),

                // Analytics Section
                if (user.role == UserRole.principal) ...[
                  _buildSchoolAnalytics(),
                  const SizedBox(height: UnifiedDesignSystem.paddingXL),
                ],

                // Performance Overview
                _buildPerformanceOverview(user),

                const SizedBox(height: UnifiedDesignSystem.paddingXL),

                // Recent Activity
                _buildRecentActivity(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeHeader(UserModel user) {
    return Container(
      padding: const EdgeInsets.all(UnifiedDesignSystem.paddingXL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            UnifiedDesignSystem.primaryColor,
            UnifiedDesignSystem.primaryColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusXL),
        boxShadow: [
          BoxShadow(
            color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusL),
            ),
            child: Icon(
              _getRoleIcon(user.role),
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getWelcomeMessage(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.name,
                  style: UnifiedDesignSystem.headingLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  Helpers.getUserRoleArabic(user.role),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                if (user.educationLevel != null)
                  Text(
                    Helpers.getEducationLevelArabic(user.educationLevel!),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(UserModel user) {
    return Consumer3<HomeworkProvider, WeeklyPlanProvider,
        UserManagementProvider>(
      builder:
          (context, homeworkProvider, weeklyPlanProvider, userProvider, child) {
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            EnhancedDashboardCard(
              title: 'إجمالي الواجبات',
              value: '${_getTotalHomeworks(homeworkProvider, user)}',
              icon: Icons.assignment,
              color: Colors.blue,
              trend: '+12%',
              isPositiveTrend: true,
              chartData: const [5, 8, 12, 15, 18, 22, 25],
              showChart: true,
              onTap: () => _navigateToHomeworks(context),
            ),
            EnhancedDashboardCard(
              title: 'الخطط الأسبوعية',
              value: '${_getTotalWeeklyPlans(weeklyPlanProvider, user)}',
              icon: Icons.calendar_view_week,
              color: Colors.green,
              trend: '+8%',
              isPositiveTrend: true,
              chartData: const [3, 5, 7, 9, 11, 14, 16],
              showChart: true,
              onTap: () => _navigateToWeeklyPlans(context),
            ),
            if (user.role == UserRole.principal) ...[
              EnhancedDashboardCard(
                title: 'المعلمين النشطين',
                value: '${_getActiveTeachers(userProvider)}',
                icon: Icons.people,
                color: Colors.orange,
                trend: '+5%',
                isPositiveTrend: true,
                onTap: () => _navigateToUsers(context),
              ),
              EnhancedDashboardCard(
                title: 'إجمالي الفصول',
                value: '${_getTotalClasses()}',
                icon: Icons.class_,
                color: Colors.purple,
                customContent: _buildClassesBreakdown(),
              ),
            ] else ...[
              EnhancedDashboardCard(
                title: 'الواجبات المعلقة',
                value: '${_getPendingHomeworks(homeworkProvider, user)}',
                icon: Icons.pending_actions,
                color: Colors.orange,
                trend: '-3%',
                isPositiveTrend: false,
              ),
              EnhancedDashboardCard(
                title: 'معدل الإنجاز',
                value: '${_getCompletionRate()}%',
                icon: Icons.check_circle,
                color: Colors.green,
                trend: '+15%',
                isPositiveTrend: true,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSchoolAnalytics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تحليلات المدرسة',
          style: UnifiedDesignSystem.headingMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: AnalyticsCard(
                title: 'توزيع الواجبات حسب المرحلة',
                primaryColor: UnifiedDesignSystem.primaryColor,
                items: [
                  AnalyticsItem(
                    label: 'المرحلة الابتدائية',
                    value: '45',
                    color: Colors.blue,
                    percentage: 45.0,
                    subtitle: 'واجب هذا الأسبوع',
                  ),
                  AnalyticsItem(
                    label: 'المرحلة المتوسطة',
                    value: '32',
                    color: Colors.green,
                    percentage: 32.0,
                    subtitle: 'واجب هذا الأسبوع',
                  ),
                  AnalyticsItem(
                    label: 'المرحلة الثانوية',
                    value: '23',
                    color: Colors.orange,
                    percentage: 23.0,
                    subtitle: 'واجب هذا الأسبوع',
                  ),
                ],
                headerAction: TextButton.icon(
                  onPressed: () => _showDetailedAnalytics(context),
                  icon: const Icon(Icons.analytics, size: 16),
                  label: const Text('التفاصيل'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ProgressRingCard(
                title: 'معدل إنجاز الخطط',
                centerValue: '87',
                centerLabel: 'خطة مكتملة',
                progress: 0.87,
                color: UnifiedDesignSystem.primaryColor,
                segments: [
                  ProgressSegment(
                    label: 'مكتملة',
                    value: '87',
                    percentage: 87,
                    color: UnifiedDesignSystem.successColor,
                  ),
                  ProgressSegment(
                    label: 'قيد التنفيذ',
                    value: '8',
                    percentage: 8,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                  ProgressSegment(
                    label: 'متأخرة',
                    value: '5',
                    percentage: 5,
                    color: UnifiedDesignSystem.errorColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPerformanceOverview(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'نظرة عامة على الأداء',
              style: UnifiedDesignSystem.headingMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showPerformanceDetails(context),
              icon: const Icon(Icons.trending_up, size: 16),
              label: const Text('عرض التفاصيل'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildPerformanceMetric(
                  'معدل إنشاء الواجبات',
                  '8.5',
                  'واجب/أسبوع',
                  0.85,
                  Colors.blue,
                ),
                const SizedBox(height: 16),
                _buildPerformanceMetric(
                  'التزام بالخطط الأسبوعية',
                  '92%',
                  'من الخطط محدثة',
                  0.92,
                  Colors.green,
                ),
                const SizedBox(height: 16),
                _buildPerformanceMetric(
                  'سرعة الاستجابة',
                  '1.2',
                  'ساعة متوسط',
                  0.75,
                  Colors.orange,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceMetric(
    String title,
    String value,
    String subtitle,
    double progress,
    Color color,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: UnifiedDesignSystem.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    value,
                    style: UnifiedDesignSystem.headingSmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    subtitle,
                    style: UnifiedDesignSystem.bodySmall.copyWith(
                      color: UnifiedDesignSystem.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 80,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(progress * 100).toInt()}%',
          style: UnifiedDesignSystem.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'النشاط الأخير',
              style: UnifiedDesignSystem.headingMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => _showAllActivity(context),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _getRecentActivities().length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final activity = _getRecentActivities()[index];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activity['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    activity['icon'],
                    color: activity['color'],
                    size: 20,
                  ),
                ),
                title: Text(activity['title']),
                subtitle: Text(activity['subtitle']),
                trailing: Text(
                  activity['time'],
                  style: UnifiedDesignSystem.bodySmall.copyWith(
                    color: UnifiedDesignSystem.textSecondary,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildClassesBreakdown() {
    return Column(
      children: [
        _buildClassRow('الصف الأول', 3, Colors.blue),
        _buildClassRow('الصف الثاني', 4, Colors.green),
        _buildClassRow('الصف الثالث', 3, Colors.orange),
      ],
    );
  }

  Widget _buildClassRow(String grade, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              grade,
              style: UnifiedDesignSystem.bodySmall,
            ),
          ),
          Text(
            '$count',
            style: UnifiedDesignSystem.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  String _getWelcomeMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 18) return 'مساء الخير';
    return 'مساء الخير';
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.principal:
        return Icons.school;
      case UserRole.deputy:
        return Icons.supervisor_account;
      case UserRole.teacher:
        return Icons.person;
    }
  }

  int _getTotalHomeworks(HomeworkProvider provider, UserModel user) {
    return provider.homeworks.length;
  }

  int _getTotalWeeklyPlans(WeeklyPlanProvider provider, UserModel user) {
    return provider.weeklyPlans.length;
  }

  int _getActiveTeachers(UserManagementProvider provider) {
    return provider.users
        .where((u) => u.role == UserRole.teacher && u.isActive)
        .length;
  }

  int _getTotalClasses() {
    return 10; // Mock data
  }

  int _getPendingHomeworks(HomeworkProvider provider, UserModel user) {
    return 3; // Mock data
  }

  int _getCompletionRate() {
    return 87; // Mock data
  }

  List<Map<String, dynamic>> _getRecentActivities() {
    return [
      {
        'icon': Icons.add,
        'color': Colors.green,
        'title': 'تم إنشاء واجب جديد',
        'subtitle': 'واجب الرياضيات - الصف الثالث',
        'time': 'منذ 10 دقائق',
      },
      {
        'icon': Icons.edit,
        'color': Colors.blue,
        'title': 'تم تحديث خطة أسبوعية',
        'subtitle': 'خطة الأسبوع الثالث - الصف الثاني',
        'time': 'منذ 30 دقيقة',
      },
      {
        'icon': Icons.person_add,
        'color': Colors.orange,
        'title': 'تم إضافة معلم جديد',
        'subtitle': 'أحمد محمد - معلم الفيزياء',
        'time': 'منذ ساعة',
      },
    ];
  }

  // Navigation methods
  void _navigateToHomeworks(BuildContext context) {
    // Navigate to homework list
  }

  void _navigateToWeeklyPlans(BuildContext context) {
    // Navigate to weekly plans list
  }

  void _navigateToUsers(BuildContext context) {
    // Navigate to users management
  }

  void _showDetailedAnalytics(BuildContext context) {
    // Show detailed analytics
  }

  void _showPerformanceDetails(BuildContext context) {
    // Show performance details
  }

  void _showAllActivity(BuildContext context) {
    // Show all activity
  }
}
