import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/weekly_plan_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/export_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import 'edit_weekly_plan_screen.dart';

class WeeklyPlanDetailScreen extends StatelessWidget {
  final WeeklyPlanModel plan;

  const WeeklyPlanDetailScreen({
    super.key,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser!;
    final isTeacher = user.role == UserRole.teacher;
    final canExport = !isTeacher;

    return Scaffold(
      appBar: AppBar(
        title: Text('الأسبوع ${plan.weekNumber}'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (canExport)
            IconButton(
              onPressed: () => _exportPlan(context),
              icon: const Icon(Icons.download),
              tooltip: 'تصدير',
            ),
          if (isTeacher)
            IconButton(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditWeeklyPlanScreen(plan: plan),
                  ),
                );
                // يمكنك هنا تحديث الخطة بعد العودة من شاشة التعديل إذا لزم الأمر
              },
              icon: const Icon(Icons.edit),
              tooltip: 'تعديل',
            ),
        ],
      ),
// ...existing code...
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: AppTheme.primaryColor.withOpacity(0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الخطة الأسبوعية - الأسبوع ${plan.weekNumber}',
                    style: AppTheme.headingStyle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${Helpers.getGradeArabic(plan.grade, plan.educationLevel)} - فصل ${plan.section}',
                    style: AppTheme.subHeadingStyle.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'المعلم: ${plan.teacherName}',
                        style: AppTheme.bodyStyle,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Schedule Table
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الجدول الأسبوعي',
                    style: AppTheme.subHeadingStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildScheduleTable(),
                ],
              ),
            ),

            // Statistics
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إحصائيات',
                    style: AppTheme.subHeadingStyle,
                  ),
                  const SizedBox(height: 16),
                  _buildStatistics(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleTable() {
    // Group entries by day
    final entriesByDay = <WeekDay, List<WeeklyPlanEntry>>{};
    for (final day in WeekDay.values) {
      entriesByDay[day] = plan.entries
          .where((entry) => entry.day == day)
          .toList()
        ..sort((a, b) => a.period.compareTo(b.period));
    }

    return Table(
      border: TableBorder.all(color: Colors.grey[300]!),
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(2),
      },
      children: [
        // Header
        TableRow(
          decoration:
              BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1)),
          children: const [
            Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'اليوم',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'الحصة',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'المادة',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'موضوع الدرس',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        // Entries
        ...WeekDay.values.expand((day) {
          final dayEntries = entriesByDay[day] ?? [];
          if (dayEntries.isEmpty) {
            return [
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      Helpers.getWeekDayArabic(day),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('-', textAlign: TextAlign.center),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('لا توجد حصص', textAlign: TextAlign.center),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('-', textAlign: TextAlign.center),
                  ),
                ],
              ),
            ];
          }

          return dayEntries.asMap().entries.map((entry) {
            final index = entry.key;
            final planEntry = entry.value;

            return TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: index == 0
                      ? Text(
                          Helpers.getWeekDayArabic(day),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        )
                      : const SizedBox(),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '${planEntry.period}',
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    planEntry.subject,
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    planEntry.lessonTopic,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            );
          }).toList();
        }),
      ],
    );
  }

  Widget _buildStatistics() {
    final subjectCounts = <String, int>{};
    for (final entry in plan.entries) {
      subjectCounts[entry.subject] = (subjectCounts[entry.subject] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.bar_chart, color: AppTheme.primaryColor),
                SizedBox(width: 8),
                Text(
                  'توزيع المواد',
                  style: AppTheme.subHeadingStyle,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...subjectCounts.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(entry.key),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: entry.value / plan.entries.length,
                        backgroundColor: Colors.grey[200],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${entry.value} حصة'),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard('إجمالي الحصص', '${plan.entries.length}'),
                const SizedBox(width: 16),
                _buildStatCard('عدد المواد', '${subjectCounts.length}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.captionStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPlan(BuildContext context) async {
    try {
      final exportService = ExportService.instance;
      final filePath =
          await exportService.exportWeeklyPlan(plan, shareFile: true);

      if (context.mounted) {
        Helpers.showSuccessSnackBar(context, 'تم تصدير الخطة بنجاح');
      }
    } catch (e) {
      if (context.mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير الخطة: $e');
      }
    }
  }
}
