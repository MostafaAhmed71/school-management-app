import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/homework_provider.dart';
import '../providers/weekly_plan_provider.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';

class RecentActivities extends StatelessWidget {
  const RecentActivities({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'الأنشطة الحديثة',
                  style: AppTheme.subHeadingStyle.copyWith(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Consumer2<HomeworkProvider, WeeklyPlanProvider>(
              builder: (context, homeworkProvider, weeklyPlanProvider, child) {
                final recentHomeworks =
                    homeworkProvider.homeworks.take(3).toList();
                final recentPlans =
                    weeklyPlanProvider.weeklyPlans.take(2).toList();

                if (recentHomeworks.isEmpty && recentPlans.isEmpty) {
                  return const _EmptyActivities();
                }

                return Column(
                  children: [
                    // Recent Homeworks
                    ...recentHomeworks.map((homework) => ActivityItem(
                          icon: Icons.assignment,
                          iconColor: AppTheme.primaryColor,
                          title: 'واجب ${homework.subject}',
                          subtitle:
                              '${homework.educationLevelArabic} ${homework.grade}${homework.sectionsText}',
                          time: Helpers.formatDateTime(homework.createdAt),
                          onTap: () {
                            // TODO: Navigate to homework details
                          },
                        )),

                    // Recent Weekly Plans
                    ...recentPlans.map((plan) => ActivityItem(
                          icon: Icons.calendar_today,
                          iconColor: AppTheme.warningColor,
                          title: 'خطة الأسبوع ${plan.weekNumber}',
                          subtitle:
                              '${plan.educationLevelArabic} ${plan.grade}${plan.section}',
                          time: Helpers.formatDateTime(plan.createdAt),
                          onTap: () {
                            // TODO: Navigate to weekly plan details
                          },
                        )),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyActivities extends StatelessWidget {
  const _EmptyActivities();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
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
            style: AppTheme.captionStyle.copyWith(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ابدأ بإضافة واجب أو خطة أسبوعية',
            style: AppTheme.captionStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class ActivityItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;
  final VoidCallback? onTap;

  const ActivityItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.bodyStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTheme.captionStyle.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: AppTheme.captionStyle.copyWith(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(height: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: Colors.grey[400],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityTimeline extends StatelessWidget {
  final List<ActivityTimelineItem> items;

  const ActivityTimeline({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الجدول الزمني للأنشطة',
              style: AppTheme.subHeadingStyle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const _EmptyActivities()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isLast = index == items.length - 1;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: item.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 40,
                              color: Colors.grey[300],
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: AppTheme.bodyStyle.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              style: AppTheme.captionStyle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.time,
                              style: AppTheme.captionStyle.copyWith(
                                color: Colors.grey[500],
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class ActivityTimelineItem {
  final String title;
  final String description;
  final String time;
  final Color color;

  ActivityTimelineItem({
    required this.title,
    required this.description,
    required this.time,
    required this.color,
  });
}

class ActivitySummary extends StatelessWidget {
  final String title;
  final List<ActivitySummaryItem> items;

  const ActivitySummary({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.subHeadingStyle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: AppTheme.bodyStyle.copyWith(fontSize: 14),
                        ),
                      ),
                      Text(
                        item.value,
                        style: AppTheme.bodyStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          color: item.color,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class ActivitySummaryItem {
  final String label;
  final String value;
  final Color color;

  ActivitySummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });
}
