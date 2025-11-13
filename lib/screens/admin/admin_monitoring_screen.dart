import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_monitoring_provider.dart';
import '../../models/admin_monitoring_model.dart';
import '../../models/user_model.dart';
import '../../widgets/mobile_optimized_scaffold.dart';
import '../../utils/mobile_ui_improvements.dart';

import '../../widgets/admin/monitoring_widgets.dart';

class AdminMonitoringScreen extends StatefulWidget {
  const AdminMonitoringScreen({super.key});

  @override
  State<AdminMonitoringScreen> createState() => _AdminMonitoringScreenState();
}

class _AdminMonitoringScreenState extends State<AdminMonitoringScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // تحميل البيانات عند بدء الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminMonitoringProvider>().loadMonitoringData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileOptimizedScaffold(
      title: 'مراقبة المدير',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            context.read<AdminMonitoringProvider>().refreshData();
          },
        ),
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: _showFilterDialog,
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'export':
                _exportReport(context);
                break;
              case 'send_reminders':
                _sendReminders(context);
                break;
              case 'settings':
                _showMonitoringSettings(context);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'export',
              child: ListTile(
                leading: Icon(Icons.file_download),
                title: Text('تصدير التقرير'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'send_reminders',
              child: ListTile(
                leading: Icon(Icons.notifications_active),
                title: Text('إرسال تذكيرات'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'settings',
              child: ListTile(
                leading: Icon(Icons.settings),
                title: Text('إعدادات المراقبة'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
      body: Consumer<AdminMonitoringProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && !provider.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'حدث خطأ في تحميل البيانات',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.refreshData(),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (!provider.hasData) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'لا توجد بيانات متاحة',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // شريط البحث والإحصائيات السريعة
              _buildSearchAndStats(context, provider),

              // فلاتر سريعة
              MonitoringWidgets.buildQuickFilters(
                context,
                currentFilter: provider.currentFilter,
                onFilterChanged: (filter) => provider.applyFilter(filter),
              ),

              // التبويبات
              _buildTabBar(context),

              // محتوى التبويبات
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(context, provider),
                    _buildHomeworksTab(context, provider),
                    _buildWeeklyPlansTab(context, provider),
                    _buildTeachersTab(context, provider),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// شريط البحث والإحصائيات السريعة
  Widget _buildSearchAndStats(
      BuildContext context, AdminMonitoringProvider provider) {
    return MobileUIImprovements.buildMobileCard(
      context,
      child: Column(
        children: [
          // شريط البحث
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'البحث عن معلم...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        provider.quickSearch('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (value) {
              provider.quickSearch(value);
            },
          ),

          const SizedBox(height: 16),

          // إحصائيات سريعة
          if (provider.statistics != null)
            _buildQuickStats(context, provider.statistics!),
        ],
      ),
    );
  }

  /// الإحصائيات السريعة
  Widget _buildQuickStats(BuildContext context, MonitoringStatistics stats) {
    return MobileOptimizedGrid(
      mobileColumns: 2,
      tabletColumns: 4,
      desktopColumns: 4,
      children: [
        _buildStatCard(
          context,
          'إجمالي المعلمين',
          stats.totalTeachers.toString(),
          Icons.people,
          Colors.blue,
        ),
        _buildStatCard(
          context,
          'المعلمون النشطون',
          stats.activeTeachers.toString(),
          Icons.check_circle,
          Colors.green,
        ),
        _buildStatCard(
          context,
          'إجمالي الواجبات',
          stats.totalHomeworks.toString(),
          Icons.assignment,
          Colors.orange,
        ),
        _buildStatCard(
          context,
          'الخطط الأسبوعية',
          stats.totalWeeklyPlans.toString(),
          Icons.calendar_today,
          Colors.purple,
        ),
      ],
    );
  }

  /// بطاقة إحصائية
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return MonitoringWidgets.buildStatCard(
      context,
      title: title,
      value: value,
      icon: icon,
      color: color,
    );
  }

  /// شريط التبويبات
  Widget _buildTabBar(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabs: const [
          Tab(text: 'نظرة عامة', icon: Icon(Icons.dashboard)),
          Tab(text: 'الواجبات', icon: Icon(Icons.assignment)),
          Tab(text: 'الخطط الأسبوعية', icon: Icon(Icons.calendar_today)),
          Tab(text: 'المعلمون', icon: Icon(Icons.people)),
        ],
      ),
    );
  }

  /// تبويب النظرة العامة
  Widget _buildOverviewTab(
      BuildContext context, AdminMonitoringProvider provider) {
    final stats = provider.statistics;
    if (stats == null) return const SizedBox();

    return SingleChildScrollView(
      padding: MobileUIImprovements.getPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // إحصائيات المعلمين
          _buildSectionTitle(context, 'إحصائيات المعلمين'),
          _buildTeachersOverview(context, stats),

          const SizedBox(height: 24),

          // إحصائيات مبسطة
          _buildSimpleStats(context, stats),

          const SizedBox(height: 24),

          // المعلمون الذين يحتاجون متابعة
          _buildSectionTitle(context, 'المعلمون الذين يحتاجون متابعة'),
          _buildTeachersList(
            context,
            provider.filteredTeachersData
                .where((t) => t.totalHomeworks == 0 || t.totalWeeklyPlans == 0)
                .toList(),
          ),
        ],
      ),
    );
  }

  /// عنوان القسم
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  /// نظرة عامة على المعلمين
  Widget _buildTeachersOverview(
      BuildContext context, MonitoringStatistics stats) {
    return MobileOptimizedGrid(
      mobileColumns: 1,
      tabletColumns: 2,
      desktopColumns: 3,
      children: [
        _buildProgressCard(
          context,
          'المعلمون النشطون',
          stats.activeTeachers,
          stats.totalTeachers,
          Colors.green,
        ),
        _buildProgressCard(
          context,
          'لديهم واجبات',
          stats.teachersWithHomeworks,
          stats.totalTeachers,
          Colors.blue,
        ),
        _buildProgressCard(
          context,
          'لديهم خطط أسبوعية',
          stats.teachersWithWeeklyPlans,
          stats.totalTeachers,
          Colors.purple,
        ),
      ],
    );
  }

  /// إحصائيات مبسطة
  Widget _buildSimpleStats(BuildContext context, MonitoringStatistics stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'إجمالي المعلمين',
            stats.totalTeachers.toString(),
            Icons.people,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'بدون واجبات',
            stats.teachersWithoutHomeworks.toString(),
            Icons.assignment_late,
            Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'بدون خطط',
            stats.teachersWithoutWeeklyPlans.toString(),
            Icons.warning,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  /// بطاقة التقدم
  Widget _buildProgressCard(
    BuildContext context,
    String title,
    int current,
    int total,
    Color color,
  ) {
    final percentage = total > 0 ? (current / total) : 0.0;

    return MobileUIImprovements.buildMobileCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '$current من $total',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          const SizedBox(height: 4),
          Text(
            '${(percentage * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  /// تبويب الواجبات
  Widget _buildHomeworksTab(
      BuildContext context, AdminMonitoringProvider provider) {
    return SingleChildScrollView(
      padding: MobileUIImprovements.getPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // المعلمون الذين وضعوا واجبات
          _buildSectionTitle(context, 'المعلمون الذين وضعوا واجبات'),
          _buildTeachersList(
            context,
            provider.filteredTeachersData
                .where((t) => t.totalHomeworks >= 5)
                .toList(),
          ),
          const SizedBox(height: 24),

          // المعلمون مع واجبات قليلة (المتبقون)
          _buildSectionTitle(context, 'المعلمون المتبقون (واجبات قليلة)'),
          _buildTeachersList(
            context,
            provider.filteredTeachersData
                .where((t) => t.totalHomeworks > 0 && t.totalHomeworks < 5)
                .toList(),
          ),
          const SizedBox(height: 24),

          // المعلمون بدون واجبات
          _buildSectionTitle(context, 'المعلمون بدون واجبات'),
          _buildTeachersList(context, provider.teachersWithoutHomeworks),
        ],
      ),
    );
  }

  /// تبويب الخطط الأسبوعية
  Widget _buildWeeklyPlansTab(
      BuildContext context, AdminMonitoringProvider provider) {
    return SingleChildScrollView(
      padding: MobileUIImprovements.getPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // المعلمون الذين وضعوا خطط أسبوعية
          _buildSectionTitle(context, 'المعلمون الذين وضعوا خطط أسبوعية'),
          _buildTeachersList(
            context,
            provider.filteredTeachersData
                .where((t) => t.totalWeeklyPlans >= 3)
                .toList(),
          ),
          const SizedBox(height: 24),

          // المعلمون مع خطط قليلة (المتبقون)
          _buildSectionTitle(context, 'المعلمون المتبقون (خطط قليلة)'),
          _buildTeachersList(
            context,
            provider.filteredTeachersData
                .where((t) => t.totalWeeklyPlans > 0 && t.totalWeeklyPlans < 3)
                .toList(),
          ),
          const SizedBox(height: 24),

          // المعلمون بدون خطط أسبوعية
          _buildSectionTitle(context, 'المعلمون بدون خطط أسبوعية'),
          _buildTeachersList(context, provider.teachersWithoutWeeklyPlans),
        ],
      ),
    );
  }

  /// تبويب المعلمين
  Widget _buildTeachersTab(
      BuildContext context, AdminMonitoringProvider provider) {
    return SingleChildScrollView(
      padding: MobileUIImprovements.getPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, 'جميع المعلمين'),
          _buildTeachersList(context, provider.filteredTeachersData),
        ],
      ),
    );
  }

  /// قائمة المعلمين
  Widget _buildTeachersList(
      BuildContext context, List<TeacherMonitoringData> teachers) {
    if (teachers.isEmpty) {
      return MonitoringWidgets.buildEmptyState(
        context,
        title: 'ممتاز!',
        message: 'لا توجد مشاكل في هذا القسم',
        icon: Icons.check_circle,
      );
    }

    return Column(
      children: teachers
          .map((teacher) => _buildTeacherCard(context, teacher))
          .toList(),
    );
  }

  /// بطاقة المعلم
  Widget _buildTeacherCard(
      BuildContext context, TeacherMonitoringData teacher) {
    return MonitoringWidgets.buildTeacherCard(
      context,
      teacher: teacher,
      onTap: () => _showTeacherDetails(context, teacher),
    );
  }

  /// عرض تفاصيل المعلم
  void _showTeacherDetails(
      BuildContext context, TeacherMonitoringData teacher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.teacherName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailSection('معلومات عامة', [
                          'البريد الإلكتروني: ${teacher.email}',
                          'المرحلة: ${_getEducationLevelText(teacher.educationLevel)}',
                          'المواد: ${teacher.subjects.join(', ')}',
                        ]),
                        _buildDetailSection('إحصائيات الواجبات', [
                          'إجمالي الواجبات: ${teacher.totalHomeworks}',
                          'هذا الأسبوع: ${teacher.homeworksThisWeek}',
                          'هذا الشهر: ${teacher.homeworksThisMonth}',
                          if (teacher.lastHomeworkDate != null)
                            'آخر واجب: ${_formatDate(teacher.lastHomeworkDate!)}',
                        ]),
                        _buildDetailSection('إحصائيات الخطط الأسبوعية', [
                          'إجمالي الخطط: ${teacher.totalWeeklyPlans}',
                          'هذا الشهر: ${teacher.weeklyPlansThisMonth}',
                          if (teacher.lastWeeklyPlanDate != null)
                            'آخر خطة: ${_formatDate(teacher.lastWeeklyPlanDate!)}',
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// قسم التفاصيل
  Widget _buildDetailSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $item'),
            )),
        const SizedBox(height: 16),
      ],
    );
  }

  /// تنسيق التاريخ
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// الحصول على نص المرحلة التعليمية
  String _getEducationLevelText(EducationLevel? level) {
    if (level == null) return 'غير محدد';
    switch (level) {
      case EducationLevel.middle:
        return 'متوسط';
      case EducationLevel.high:
        return 'ثانوي';
    }
  }

  /// تصدير التقرير
  void _exportReport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصدير التقرير'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('تصدير كـ PDF'),
              onTap: () {
                Navigator.pop(context);
                _exportToPDF();
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('تصدير كـ Excel'),
              onTap: () {
                Navigator.pop(context);
                _exportToExcel();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  /// إرسال التذكيرات
  void _sendReminders(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إرسال تذكيرات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('تذكير بالواجبات'),
              subtitle: const Text('للمعلمين الذين لم يضعوا واجبات'),
              onTap: () {
                Navigator.pop(context);
                _sendHomeworkReminders();
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('تذكير بالخطط الأسبوعية'),
              subtitle: const Text('للمعلمين الذين لم يضعوا خطط'),
              onTap: () {
                Navigator.pop(context);
                _sendWeeklyPlanReminders();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  /// إعدادات المراقبة
  void _showMonitoringSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعدادات المراقبة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('تحديث تلقائي'),
              subtitle: const Text('تحديث البيانات كل 5 دقائق'),
              value: true,
              onChanged: (value) {
                // TODO: تطبيق التحديث التلقائي
              },
            ),
            SwitchListTile(
              title: const Text('إشعارات فورية'),
              subtitle: const Text('إشعار عند عدم وضع واجبات أو خطط'),
              value: false,
              onChanged: (value) {
                // TODO: تطبيق الإشعارات الفورية
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  /// تصدير إلى PDF
  void _exportToPDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جاري تصدير التقرير كـ PDF...'),
        duration: Duration(seconds: 2),
      ),
    );
    // TODO: تطبيق تصدير PDF
  }

  /// تصدير إلى Excel
  void _exportToExcel() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جاري تصدير التقرير كـ Excel...'),
        duration: Duration(seconds: 2),
      ),
    );
    // TODO: تطبيق تصدير Excel
  }

  /// إرسال تذكيرات الواجبات
  void _sendHomeworkReminders() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إرسال تذكيرات الواجبات للمعلمين'),
        duration: Duration(seconds: 3),
      ),
    );
    // TODO: تطبيق إرسال التذكيرات
  }

  /// إرسال تذكيرات الخطط الأسبوعية
  void _sendWeeklyPlanReminders() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إرسال تذكيرات الخطط الأسبوعية للمعلمين'),
        duration: Duration(seconds: 3),
      ),
    );
    // TODO: تطبيق إرسال التذكيرات
  }

  /// عرض حوار التصفية
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية البيانات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.school),
              title: const Text('المرحلة التعليمية'),
              subtitle: const Text('تصفية حسب المرحلة'),
              onTap: () {
                Navigator.pop(context);
                _showEducationLevelFilter();
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('نشاط المعلم'),
              subtitle: const Text('تصفية حسب مستوى النشاط'),
              onTap: () {
                Navigator.pop(context);
                _showActivityFilter();
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('إعادة تعيين'),
              subtitle: const Text('إزالة جميع المرشحات'),
              onTap: () {
                Navigator.pop(context);
                _resetFilters();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  /// تصفية المرحلة التعليمية
  void _showEducationLevelFilter() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('سيتم تطبيق تصفية المرحلة التعليمية قريباً'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// تصفية النشاط
  void _showActivityFilter() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('سيتم تطبيق تصفية النشاط قريباً'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// إعادة تعيين المرشحات
  void _resetFilters() {
    final provider =
        Provider.of<AdminMonitoringProvider>(context, listen: false);
    provider.applyFilter(const MonitoringFilter());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إعادة تعيين جميع المرشحات'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
