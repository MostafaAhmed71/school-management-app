import 'package:flutter/material.dart';
import '../../models/admin_monitoring_model.dart';
import '../../models/user_model.dart';
import '../../utils/mobile_ui_improvements.dart';

/// مكونات مراقبة المدير المتخصصة
class MonitoringWidgets {
  /// بطاقة إحصائية محسنة
  static Widget buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return MobileUIImprovements.buildMobileCard(
      context,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: MobileUIImprovements.getIconSize(context) * 1.2,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// بطاقة تقدم مع نسبة مئوية
  static Widget buildProgressCard(
    BuildContext context, {
    required String title,
    required int current,
    required int total,
    required Color color,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    final percentage = total > 0 ? (current / total) : 0.0;

    return MobileUIImprovements.buildMobileCard(
      context,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Text(
                    '${(percentage * 100).toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '$current من $total',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: percentage,
                backgroundColor: color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// بطاقة معلم محسنة
  static Widget buildTeacherCard(
    BuildContext context, {
    required TeacherMonitoringData teacher,
    VoidCallback? onTap,
    List<Widget>? actions,
  }) {
    return MobileUIImprovements.buildMobileCard(
      context,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // معلومات المعلم الأساسية
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getStatusColor(teacher.activityStatus),
                    radius: 24,
                    child: Text(
                      teacher.teacherName.isNotEmpty
                          ? teacher.teacherName[0]
                          : 'م',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          teacher.teacherName,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          teacher.email,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                        if (teacher.educationLevel != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            _getEducationLevelText(teacher.educationLevel!),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // حالة النشاط
                  Column(
                    children: [
                      Icon(
                        _getStatusIcon(teacher.activityStatus),
                        color: _getStatusColor(teacher.activityStatus),
                        size: 20,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getStatusText(teacher.activityStatus),
                        style: TextStyle(
                          fontSize: 10,
                          color: _getStatusColor(teacher.activityStatus),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // إحصائيات سريعة
              Row(
                children: [
                  Expanded(
                    child: _buildQuickStat(
                      context,
                      'الواجبات',
                      teacher.totalHomeworks.toString(),
                      Icons.assignment,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickStat(
                      context,
                      'الخطط',
                      teacher.totalWeeklyPlans.toString(),
                      Icons.calendar_today,
                      Colors.purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickStat(
                      context,
                      'هذا الأسبوع',
                      teacher.homeworksThisWeek.toString(),
                      Icons.today,
                      Colors.green,
                    ),
                  ),
                ],
              ),

              // معلومات إضافية
              if (teacher.lastHomeworkDate != null ||
                  teacher.lastWeeklyPlanDate != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                if (teacher.lastHomeworkDate != null)
                  _buildInfoRow(
                    context,
                    Icons.assignment,
                    'آخر واجب: ${_formatDate(teacher.lastHomeworkDate!)}',
                    Colors.blue,
                  ),
                if (teacher.lastWeeklyPlanDate != null)
                  _buildInfoRow(
                    context,
                    Icons.calendar_today,
                    'آخر خطة: ${_formatDate(teacher.lastWeeklyPlanDate!)}',
                    Colors.purple,
                  ),
              ],

              // الإجراءات
              if (actions != null && actions.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// إحصائية سريعة صغيرة
  static Widget _buildQuickStat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// صف معلومات
  static Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String text,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  /// قائمة فارغة مع رسالة
  static Widget buildEmptyState(
    BuildContext context, {
    required String title,
    required String message,
    IconData? icon,
    Widget? action,
  }) {
    return MobileUIImprovements.buildMobileCard(
      context,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon ?? Icons.check_circle,
              size: 64,
              color: Colors.green[300],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }

  /// الحصول على لون حالة النشاط
  static Color _getStatusColor(TeacherActivityStatus status) {
    switch (status) {
      case TeacherActivityStatus.active:
        return Colors.green;
      case TeacherActivityStatus.moderate:
        return Colors.orange;
      case TeacherActivityStatus.inactive:
        return Colors.red;
    }
  }

  /// الحصول على أيقونة حالة النشاط
  static IconData _getStatusIcon(TeacherActivityStatus status) {
    switch (status) {
      case TeacherActivityStatus.active:
        return Icons.check_circle;
      case TeacherActivityStatus.moderate:
        return Icons.warning;
      case TeacherActivityStatus.inactive:
        return Icons.error;
    }
  }

  /// الحصول على نص حالة النشاط
  static String _getStatusText(TeacherActivityStatus status) {
    switch (status) {
      case TeacherActivityStatus.active:
        return 'نشط';
      case TeacherActivityStatus.moderate:
        return 'متوسط';
      case TeacherActivityStatus.inactive:
        return 'غير نشط';
    }
  }

  /// تنسيق التاريخ
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// الحصول على نص المرحلة التعليمية
  static String _getEducationLevelText(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return 'متوسط';
      case EducationLevel.high:
        return 'ثانوي';
    }
  }

  /// مكون فلتر سريع
  static Widget buildQuickFilter(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    return FilterChip(
      label: Text(title),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: color?.withOpacity(0.1),
      selectedColor: color?.withOpacity(0.2),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: isSelected ? color : null,
        fontWeight: isSelected ? FontWeight.bold : null,
      ),
    );
  }

  /// شريط فلاتر سريعة
  static Widget buildQuickFilters(
    BuildContext context, {
    required MonitoringFilter currentFilter,
    required Function(MonitoringFilter) onFilterChanged,
  }) {
    return MobileUIImprovements.buildMobileCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'فلترة سريعة',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),

          // فلتر حسب حالة النشاط
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              buildQuickFilter(
                context,
                title: 'نشط',
                isSelected: currentFilter.activityStatus ==
                    TeacherActivityStatus.active,
                onTap: () {
                  final newFilter = currentFilter.activityStatus ==
                          TeacherActivityStatus.active
                      ? currentFilter.copyWith(activityStatus: null)
                      : currentFilter.copyWith(
                          activityStatus: TeacherActivityStatus.active);
                  onFilterChanged(newFilter);
                },
                color: Colors.green,
              ),
              buildQuickFilter(
                context,
                title: 'متوسط',
                isSelected: currentFilter.activityStatus ==
                    TeacherActivityStatus.moderate,
                onTap: () {
                  final newFilter = currentFilter.activityStatus ==
                          TeacherActivityStatus.moderate
                      ? currentFilter.copyWith(activityStatus: null)
                      : currentFilter.copyWith(
                          activityStatus: TeacherActivityStatus.moderate);
                  onFilterChanged(newFilter);
                },
                color: Colors.orange,
              ),
              buildQuickFilter(
                context,
                title: 'غير نشط',
                isSelected: currentFilter.activityStatus ==
                    TeacherActivityStatus.inactive,
                onTap: () {
                  final newFilter = currentFilter.activityStatus ==
                          TeacherActivityStatus.inactive
                      ? currentFilter.copyWith(activityStatus: null)
                      : currentFilter.copyWith(
                          activityStatus: TeacherActivityStatus.inactive);
                  onFilterChanged(newFilter);
                },
                color: Colors.red,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // فلتر حسب وجود الواجبات والخطط
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              buildQuickFilter(
                context,
                title: 'لديهم واجبات',
                isSelected: currentFilter.hasHomeworks == true,
                onTap: () {
                  final newFilter = currentFilter.hasHomeworks == true
                      ? currentFilter.copyWith(hasHomeworks: null)
                      : currentFilter.copyWith(hasHomeworks: true);
                  onFilterChanged(newFilter);
                },
                color: Colors.blue,
              ),
              buildQuickFilter(
                context,
                title: 'بدون واجبات',
                isSelected: currentFilter.hasHomeworks == false,
                onTap: () {
                  final newFilter = currentFilter.hasHomeworks == false
                      ? currentFilter.copyWith(hasHomeworks: null)
                      : currentFilter.copyWith(hasHomeworks: false);
                  onFilterChanged(newFilter);
                },
                color: Colors.red,
              ),
              buildQuickFilter(
                context,
                title: 'لديهم خطط',
                isSelected: currentFilter.hasWeeklyPlans == true,
                onTap: () {
                  final newFilter = currentFilter.hasWeeklyPlans == true
                      ? currentFilter.copyWith(hasWeeklyPlans: null)
                      : currentFilter.copyWith(hasWeeklyPlans: true);
                  onFilterChanged(newFilter);
                },
                color: Colors.purple,
              ),
              buildQuickFilter(
                context,
                title: 'بدون خطط',
                isSelected: currentFilter.hasWeeklyPlans == false,
                onTap: () {
                  final newFilter = currentFilter.hasWeeklyPlans == false
                      ? currentFilter.copyWith(hasWeeklyPlans: null)
                      : currentFilter.copyWith(hasWeeklyPlans: false);
                  onFilterChanged(newFilter);
                },
                color: Colors.red,
              ),
            ],
          ),

          // زر مسح الفلاتر
          if (!currentFilter.isEmpty) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => onFilterChanged(const MonitoringFilter()),
              icon: const Icon(Icons.clear),
              label: const Text('مسح جميع الفلاتر'),
            ),
          ],
        ],
      ),
    );
  }

  /// مكون إحصائيات دائرية
  static Widget buildCircularStat(
    BuildContext context, {
    required String title,
    required int current,
    required int total,
    required Color color,
    double size = 80,
  }) {
    final percentage = total > 0 ? (current / total) : 0.0;

    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              CircularProgressIndicator(
                value: percentage,
                backgroundColor: color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                strokeWidth: 6,
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      current.toString(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      '/$total',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        Text(
          '${(percentage * 100).toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
