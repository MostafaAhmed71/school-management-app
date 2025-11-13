import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_monitoring_provider.dart';
import '../../models/admin_monitoring_model.dart';
import '../../utils/work_days_helper.dart';

class SimpleMonitoringScreen extends StatefulWidget {
  const SimpleMonitoringScreen({super.key});

  @override
  State<SimpleMonitoringScreen> createState() => _SimpleMonitoringScreenState();
}

class _SimpleMonitoringScreenState extends State<SimpleMonitoringScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminMonitoringProvider>(context, listen: false)
          .refreshData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('مراقبة المعلمين'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<AdminMonitoringProvider>(context, listen: false)
                  .refreshData();
            },
            tooltip: 'تحديث عادي',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              final provider =
                  Provider.of<AdminMonitoringProvider>(context, listen: false);
              switch (value) {
                case 'force_refresh':
                  provider.forceRefresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إجبار تحديث البيانات من الخادم'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                  break;
                case 'clear_cache':
                  provider.forceRefresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('تم مسح التخزين المؤقت وإعادة تحميل البيانات'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'force_refresh',
                child: Row(
                  children: [
                    Icon(Icons.sync, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('إجبار التحديث'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_cache',
                child: Row(
                  children: [
                    Icon(Icons.clear_all, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('مسح التخزين المؤقت'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<AdminMonitoringProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && !provider.hasData) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري تحميل بيانات المراقبة...'),
                  SizedBox(height: 8),
                  Text(
                    'إذا لم تظهر البيانات الجديدة، استخدم "إجبار التحديث" من القائمة',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (provider.error != null) {
            return _buildErrorState(provider);
          }

          if (!provider.hasData) {
            return _buildEmptyState();
          }

          return _buildContent(context, provider);
        },
      ),
    );
  }

  Widget _buildErrorState(AdminMonitoringProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text('حدث خطأ في تحميل البيانات',
              style: TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => provider.refreshData(),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('لا توجد بيانات متاحة', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, AdminMonitoringProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // معلومات اليوم والأسبوع
          _buildCurrentPeriodInfo(provider),
          const SizedBox(height: 24),

          // إحصائيات اليوم الحالي
          _buildDailyStats(provider),
          const SizedBox(height: 24),

          // إحصائيات الأسبوع الحالي
          _buildWeeklyStats(provider),
          const SizedBox(height: 16),
          _buildWeekSelector(provider),
          const SizedBox(height: 24),

          // المراقبة اليومية
          _buildDailyMonitoring(provider),
          const SizedBox(height: 24),

          // المراقبة الأسبوعية
          _buildWeeklyMonitoring(provider),
        ],
      ),
    );
  }

  Widget _buildCurrentPeriodInfo(AdminMonitoringProvider provider) {
    final now = DateTime.now();
    final dayName = WorkDaysHelper.getArabicDayName(now);
    final isWorkDay = WorkDaysHelper.isWorkDay(now);

    return Card(
      elevation: 2,
      color: isWorkDay ? Colors.blue[50] : Colors.grey[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isWorkDay ? Icons.work : Icons.weekend,
                  color: isWorkDay ? Colors.blue : Colors.grey,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  '$dayName - ${now.day}/${now.month}/${now.year}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isWorkDay ? 'يوم عمل' : 'يوم عطلة',
              style: TextStyle(
                fontSize: 14,
                color: isWorkDay ? Colors.blue[700] : Colors.grey[600],
              ),
            ),
            if (isWorkDay) ...[
              const SizedBox(height: 8),
              Text(
                WorkDaysHelper.getTimeRemainingMessage(),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDailyStats(AdminMonitoringProvider provider) {
    final stats = provider.dailyStats;
    final isWorkDay = WorkDaysHelper.isWorkDay(DateTime.now());

    if (!isWorkDay) {
      return const Card(
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.weekend, color: Colors.grey, size: 32),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'يوم عطلة - لا يتطلب واجبات اليوم',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مراقبة الواجبات اليومية',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'أكملوا اليوم',
                    stats['completed_today'].toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                const VerticalDivider(),
                Expanded(
                  child: _buildStatItem(
                    'متبقون',
                    stats['pending_today'].toString(),
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
                const VerticalDivider(),
                Expanded(
                  child: _buildStatItem(
                    'فاتهم الوقت',
                    stats['missed_today'].toString(),
                    Icons.error,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: provider.dailyCompletionRate,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            ),
            const SizedBox(height: 8),
            Text(
              provider.dailyStatusMessage,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(AdminMonitoringProvider provider) {
    final stats = provider.selectedWeekStats;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مراقبة الخطط الأسبوعية',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'مكتملة',
                    (stats['completed_selected_week'] ??
                            stats['completed_this_week'] ??
                            0)
                        .toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                const VerticalDivider(),
                Expanded(
                  child: _buildStatItem(
                    'ناقصة',
                    (stats['incomplete_selected_week'] ?? 0).toString(),
                    Icons.warning,
                    Colors.amber,
                  ),
                ),
                const VerticalDivider(),
                Expanded(
                  child: _buildStatItem(
                    'متبقون',
                    (stats['pending_selected_week'] ??
                            stats['pending_this_week'] ??
                            0)
                        .toString(),
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
                const VerticalDivider(),
                Expanded(
                  child: _buildStatItem(
                    'فاتهم الوقت',
                    (stats['missed_selected_week'] ??
                            stats['missed_this_week'] ??
                            0)
                        .toString(),
                    Icons.error,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: provider.selectedWeekCompletionRate,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
            const SizedBox(height: 8),
            Text(
              provider.selectedWeekStatusMessage,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            if (provider.selectedWeekNumber == null) ...[
              const SizedBox(height: 8),
              Text(
                WorkDaysHelper.getDaysRemainingInWeekMessage(),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeekSelector(AdminMonitoringProvider provider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'اختيار الأسبوع للمراقبة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (provider.selectedWeekNumber != null)
                  TextButton(
                    onPressed: () => provider.selectWeek(null),
                    child: const Text('الأسبوع الحالي'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'الأسبوع المحدد: ${provider.selectedWeekDisplay}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),

            // حقل إدخال رقم الأسبوع
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    key: ValueKey(provider.selectedWeekNumber),
                    initialValue: provider.selectedWeekNumber?.toString() ?? '',
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'رقم الأسبوع',
                      hintText: 'أدخل رقم الأسبوع (1-52)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.numbers),
                      suffixIcon: Icon(Icons.keyboard_return),
                    ),
                    onFieldSubmitted: (value) {
                      _selectWeekFromInput(value, provider);
                    },
                    onChanged: (value) {
                      // تحديث فوري عند الكتابة (اختياري)
                      if (value.isNotEmpty) {
                        final weekNumber = int.tryParse(value);
                        if (weekNumber != null &&
                            weekNumber >= 1 &&
                            weekNumber <= 52) {
                          // يمكن إضافة تحديث فوري هنا إذا أردت
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    // الحصول على القيمة من TextField وتطبيقها
                    final textField =
                        context.findAncestorWidgetOfExactType<TextFormField>();
                    // يمكن تحسين هذا بطريقة أفضل باستخدام controller
                  },
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('بحث'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => provider
                      .selectWeek(WorkDaysHelper.getWeekNumber(DateTime.now())),
                  icon: const Icon(Icons.today, size: 18),
                  label: const Text('الحالي'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // أسابيع سريعة للاختيار
            const Text(
              'اختيار سريع:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // الأسبوع الحالي
                _buildQuickWeekChip(
                  'الحالي',
                  WorkDaysHelper.getWeekNumber(DateTime.now()),
                  provider,
                  Colors.blue,
                ),
                // الأسبوع الماضي
                _buildQuickWeekChip(
                  'الماضي',
                  WorkDaysHelper.getWeekNumber(DateTime.now()) - 1,
                  provider,
                  Colors.orange,
                ),
                // الأسبوع القادم
                _buildQuickWeekChip(
                  'القادم',
                  WorkDaysHelper.getWeekNumber(DateTime.now()) + 1,
                  provider,
                  Colors.green,
                ),
                // بداية الشهر
                _buildQuickWeekChip(
                  'بداية الشهر',
                  _getFirstWeekOfMonth(),
                  provider,
                  Colors.purple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickWeekChip(String label, int weekNumber,
      AdminMonitoringProvider provider, Color color) {
    final isSelected = provider.selectedWeekNumber == weekNumber;

    return FilterChip(
      label: Text('$label ($weekNumber)'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          provider.selectWeek(weekNumber);
        }
      },
      selectedColor: color.withValues(alpha: 0.2),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: isSelected ? color : null,
        fontWeight: isSelected ? FontWeight.bold : null,
      ),
    );
  }

  int _getFirstWeekOfMonth() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    return WorkDaysHelper.getWeekNumber(firstDayOfMonth);
  }

  void _selectWeekFromInput(String value, AdminMonitoringProvider provider) {
    final weekNumber = int.tryParse(value);
    if (weekNumber != null && weekNumber >= 1 && weekNumber <= 52) {
      provider.selectWeek(weekNumber);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال رقم أسبوع صحيح (1-52)'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildStatItem(
      String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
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
          style: const TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDailyMonitoring(AdminMonitoringProvider provider) {
    final isWorkDay = WorkDaysHelper.isWorkDay(DateTime.now());

    if (!isWorkDay) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تفاصيل المراقبة اليومية',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // المعلمون الذين أكملوا اليوم
        _buildDailySection(
          'أكملوا واجبات اليوم',
          provider.teachersWithHomeworkToday,
          Colors.green,
          Icons.check_circle,
          showTime: true,
        ),
        const SizedBox(height: 16),

        // المعلمون المتبقون
        _buildDailySection(
          'متبقون (لديهم وقت)',
          provider.teachersPendingHomeworkToday,
          Colors.orange,
          Icons.pending,
        ),
        const SizedBox(height: 16),

        // المعلمون الذين فاتهم الوقت
        _buildDailySection(
          'فاتهم الوقت',
          provider.teachersMissedHomeworkToday,
          Colors.red,
          Icons.error,
        ),
      ],
    );
  }

  Widget _buildWeeklyMonitoring(AdminMonitoringProvider provider) {
    final weekDisplay = provider.selectedWeekNumber == null
        ? 'الأسبوع الحالي'
        : 'الأسبوع ${provider.selectedWeekNumber}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تفاصيل المراقبة الأسبوعية - $weekDisplay',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // المعلمون الذين أكملوا الأسبوع المحدد
        _buildWeeklySection(
          'أكملوا خطط $weekDisplay',
          provider.teachersWithWeeklyPlanInSelectedWeek,
          Colors.green,
          Icons.check_circle,
          showTime: true,
        ),
        const SizedBox(height: 16),

        // المعلمون الذين وضعوا خطط ناقصة
        _buildWeeklySection(
          'خطط ناقصة في $weekDisplay',
          provider.teachersWithIncompleteWeeklyPlanInSelectedWeek,
          Colors.amber,
          Icons.warning,
          showTime: true,
          showMissingLessons: true,
        ),
        const SizedBox(height: 16),

        // المعلمون المتبقون
        _buildWeeklySection(
          'متبقون (لديهم وقت)',
          provider.teachersPendingWeeklyPlanInSelectedWeek,
          Colors.orange,
          Icons.pending,
        ),
        const SizedBox(height: 16),

        // المعلمون الذين فاتهم الوقت
        _buildWeeklySection(
          'فاتهم الوقت',
          provider.teachersWithoutWeeklyPlanInSelectedWeek,
          Colors.red,
          Icons.error,
        ),
      ],
    );
  }

  Widget _buildDailySection(
    String title,
    List<TeacherMonitoringData> teachers,
    Color color,
    IconData icon, {
    bool showTime = false,
  }) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text('${teachers.length} معلم'),
        children: teachers
            .map((teacher) => _buildDailyTeacherTile(teacher, showTime))
            .toList(),
      ),
    );
  }

  Widget _buildWeeklySection(
    String title,
    List<TeacherMonitoringData> teachers,
    Color color,
    IconData icon, {
    bool showTime = false,
    bool showMissingLessons = false,
  }) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text('${teachers.length} معلم'),
        children: teachers
            .map((teacher) => _buildWeeklyTeacherTile(teacher, showTime,
                showMissingLessons: showMissingLessons))
            .toList(),
      ),
    );
  }

  Widget _buildDailyTeacherTile(TeacherMonitoringData teacher, bool showTime) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getDailyStatusColor(teacher.dailyStatus),
        child: Text(
          teacher.teacherName[0],
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(teacher.teacherName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(teacher.dailyHomeworkStatus),
          if (showTime && teacher.lastHomeworkTimeToday != null)
            Text(
              'الوقت: ${WorkDaysHelper.formatTimeArabic(teacher.lastHomeworkTimeToday!)}',
              style: const TextStyle(fontSize: 12, color: Colors.green),
            ),
          if (!showTime)
            Text(
              teacher.dailyHomeworkDetails,
              style: const TextStyle(fontSize: 12),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (teacher.dailyStatus == DailyStatus.missed ||
              teacher.dailyStatus == DailyStatus.pending)
            IconButton(
              icon: const Icon(Icons.message, color: Colors.blue),
              onPressed: () => _sendDailyReminder(teacher),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showTeacherDetails(teacher),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTeacherTile(TeacherMonitoringData teacher, bool showTime,
      {bool showMissingLessons = false}) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getWeeklyStatusColor(teacher.weeklyStatus),
        child: Text(
          teacher.teacherName[0],
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(teacher.teacherName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(teacher.weeklyPlanStatus),
          if (showTime && teacher.lastWeeklyPlanTimeThisWeek != null)
            Text(
              'التاريخ: ${WorkDaysHelper.formatDateTimeArabic(teacher.lastWeeklyPlanTimeThisWeek!)}',
              style: const TextStyle(fontSize: 12, color: Colors.green),
            ),
          if (!showTime)
            Text(
              teacher.weeklyPlanDetails,
              style: const TextStyle(fontSize: 12),
            ),
          if (showMissingLessons) _buildMissingLessonsInfo(teacher),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (teacher.weeklyStatus == WeeklyStatus.missed ||
              teacher.weeklyStatus == WeeklyStatus.pending)
            IconButton(
              icon: const Icon(Icons.message, color: Colors.blue),
              onPressed: () => _sendWeeklyReminder(teacher),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showTeacherDetails(teacher),
          ),
        ],
      ),
    );
  }

  Widget _buildMissingLessonsInfo(TeacherMonitoringData teacher) {
    // البحث عن الخطة للأسبوع المحدد أو الحالي
    final selectedWeek =
        context.read<AdminMonitoringProvider>().selectedWeekNumber;
    final weekNumber =
        selectedWeek ?? WorkDaysHelper.getWeekNumber(DateTime.now());

    final weekPlan = teacher.recentWeeklyPlans
        .where((plan) => plan.weekNumber == weekNumber)
        .firstOrNull;

    if (weekPlan == null) {
      return const Text(
        'لا توجد خطة للأسبوع',
        style: TextStyle(fontSize: 12, color: Colors.red),
      );
    }

    // الحصول على جدولة المعلم للحساب الذكي
    final provider = context.read<AdminMonitoringProvider>();
    final teacherSchedules = provider.getTeacherSchedules(teacher.teacherId);
    final missingLessons = WorkDaysHelper.getMissingLessonsInWeeklyPlan(
        weekPlan,
        teacherSchedules: teacherSchedules);

    if (missingLessons.isEmpty) {
      return const Text(
        'الخطة مكتملة',
        style: TextStyle(fontSize: 12, color: Colors.green),
      );
    }

    final displayLessons = missingLessons
        .take(5)
        .map(
          (lesson) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              children: [
                const Icon(Icons.warning, size: 16, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    lesson,
                    style: const TextStyle(fontSize: 11, color: Colors.red),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();

    if (missingLessons.length > 5) {
      displayLessons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            'و ${missingLessons.length - 5} حصص أخرى...',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      );
    }

    return ExpansionTile(
      title: Text(
        'حصص مفقودة (${missingLessons.length})',
        style: const TextStyle(
            fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
      ),
      children: displayLessons,
    );
  }

  Color _getDailyStatusColor(DailyStatus status) {
    switch (status) {
      case DailyStatus.completed:
        return Colors.green;
      case DailyStatus.pending:
        return Colors.orange;
      case DailyStatus.missed:
        return Colors.red;
      case DailyStatus.weekend:
        return Colors.grey;
    }
  }

  Color _getWeeklyStatusColor(WeeklyStatus status) {
    switch (status) {
      case WeeklyStatus.completed:
        return Colors.green;
      case WeeklyStatus.pending:
        return Colors.orange;
      case WeeklyStatus.missed:
        return Colors.red;
    }
  }

  void _sendDailyReminder(TeacherMonitoringData teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تذكير يومي'),
        content: Text(
            'هل تريد إرسال تذكير للمعلم ${teacher.teacherName} لوضع واجب اليوم؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('تم إرسال تذكير يومي للمعلم ${teacher.teacherName}'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _sendWeeklyReminder(TeacherMonitoringData teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تذكير أسبوعي'),
        content: Text(
            'هل تريد إرسال تذكير للمعلم ${teacher.teacherName} لوضع خطة أسبوعية؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'تم إرسال تذكير أسبوعي للمعلم ${teacher.teacherName}'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _showTeacherDetails(TeacherMonitoringData teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(teacher.teacherName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('إجمالي الواجبات', '${teacher.totalHomeworks}'),
            _buildDetailRow(
                'حالة الواجبات اليومية', teacher.dailyHomeworkDetails),
            const SizedBox(height: 8),
            _buildDetailRow(
                'إجمالي الخطط الأسبوعية', '${teacher.totalWeeklyPlans}'),
            _buildDetailRow('حالة الخطط الأسبوعية', teacher.weeklyPlanDetails),
            const SizedBox(height: 8),
            _buildDetailRow('الحالة العامة', teacher.statusMessage),
            const Divider(),
            Text(
              'ملاحظة: أيام العمل من الأحد إلى الخميس',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          if (teacher.dailyStatus == DailyStatus.missed ||
              teacher.dailyStatus == DailyStatus.pending)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _sendDailyReminder(teacher);
              },
              child: const Text('تذكير يومي'),
            ),
          if (teacher.weeklyStatus == WeeklyStatus.missed ||
              teacher.weeklyStatus == WeeklyStatus.pending)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _sendWeeklyReminder(teacher);
              },
              child: const Text('تذكير أسبوعي'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
