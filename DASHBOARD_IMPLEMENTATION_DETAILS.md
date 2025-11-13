# تفاصيل التنفيذ - تحديث داش بورد المدير

## 1. بطاقات الإحصائيات المحسّنة

### التصميم الحالي:
```dart
DashboardCard(
  title: 'إجمالي الواجبات',
  value: '${homeworkStats['total'] ?? 0}',
  icon: Icons.assignment,
  color: UnifiedDesignSystem.primaryColor,
)
```

### التصميم المقترح:
```dart
EnhancedStatisticsCard(
  title: 'إجمالي الواجبات',
  value: 125,
  previousValue: 110,
  icon: Icons.assignment,
  color: UnifiedDesignSystem.primaryColor,
  chart: LineChart(...), // رسم بياني صغير
  percentage: 13.6, // النسبة المئوية للتغير
)
```

## 2. قسم النشاط الأخير

### الهيكل المقترح:
```dart
class RecentActivitySection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('النشاط الأخير', style: headingSmall),
        ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) {
            return ActivityTile(
              title: 'تم إضافة واجب جديد',
              subtitle: 'الرياضيات - الصف الثاني',
              timestamp: DateTime.now(),
              icon: Icons.assignment,
            );
          },
        ),
      ],
    );
  }
}
```

## 3. قسم التنبيهات والتحذيرات

### الأنواع المقترحة:
- **تنبيهات حمراء**: واجبات متأخرة، معلمين غير نشطين
- **تنبيهات برتقالية**: خطط غير مكتملة، مستخدمين جدد
- **تنبيهات زرقاء**: معلومات عامة، تحديثات

### الهيكل المقترح:
```dart
class AlertsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('التنبيهات', style: headingSmall),
        AlertCard(
          type: AlertType.warning,
          title: 'واجبات متأخرة',
          message: '5 واجبات لم تكتمل',
          action: 'عرض',
        ),
      ],
    );
  }
}
```

## 4. قسم الأداء والإحصائيات

### الرسوم البيانية المقترحة:
1. **رسم بياني خطي**: عدد الواجبات الأسبوعي
2. **رسم بياني عمودي**: عدد الخطط الأسبوعي
3. **رسم بياني دائري**: توزيع المواد
4. **رسم بياني دائري**: توزيع المراحل التعليمية

### الهيكل المقترح:
```dart
class PerformanceSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('الأداء والإحصائيات', style: headingSmall),
        LineChart(...), // رسم بياني خطي
        BarChart(...), // رسم بياني عمودي
        PieChart(...), // رسم بياني دائري
      ],
    );
  }
}
```

## 5. الإجراءات السريعة المحسّنة

### التصميم الحالي:
```dart
GridView.count(
  crossAxisCount: 2,
  children: [
    ElevatedButton.icon(...),
    ElevatedButton.icon(...),
  ],
)
```

### التصميم المقترح:
```dart
GridView.count(
  crossAxisCount: 3, // أو 4 على الشاشات الكبيرة
  children: [
    QuickActionButton(
      icon: Icons.assignment_add,
      label: 'واجب جديد',
      onPressed: () => navigateToCreateHomework(),
    ),
    QuickActionButton(
      icon: Icons.calendar_today,
      label: 'خطة جديدة',
      onPressed: () => navigateToCreatePlan(),
    ),
    QuickActionButton(
      icon: Icons.person_add,
      label: 'مستخدم جديد',
      onPressed: () => navigateToCreateUser(),
    ),
    QuickActionButton(
      icon: Icons.assessment,
      label: 'التقارير',
      onPressed: () => navigateToReports(),
    ),
    QuickActionButton(
      icon: Icons.download,
      label: 'تصدير',
      onPressed: () => showExportOptions(),
    ),
  ],
)
```

## 6. Pull-to-Refresh

### الهيكل المقترح:
```dart
RefreshIndicator(
  onRefresh: () async {
    await Future.wait([
      homeworkProvider.loadAllHomeworks(),
      weeklyPlanProvider.loadAllWeeklyPlans(),
      subjectProvider.loadAllSubjects(),
    ]);
  },
  child: SingleChildScrollView(
    child: Column(...),
  ),
)
```

## 7. الفلاتر والبحث

### الهيكل المقترح:
```dart
class DashboardFilters extends StatefulWidget {
  @override
  State<DashboardFilters> createState() => _DashboardFiltersState();
}

class _DashboardFiltersState extends State<DashboardFilters> {
  EducationLevel? selectedLevel;
  DateTimeRange? selectedRange;
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DropdownButton<EducationLevel>(...),
        DateRangePickerButton(...),
        SearchField(...),
      ],
    );
  }
}
```

## 8. التخصيص والتفضيلات

### الهيكل المقترح:
```dart
class DashboardPreferences {
  bool showRecentActivity = true;
  bool showAlerts = true;
  bool showPerformance = true;
  List<String> sectionOrder = [
    'statistics',
    'recentActivity',
    'alerts',
    'performance',
  ];
  
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dashboardPrefs', jsonEncode(toJson()));
  }
}
```

## 9. الملفات المطلوبة الجديدة

1. `lib/widgets/enhanced_statistics_card.dart`
2. `lib/widgets/recent_activity_section.dart`
3. `lib/widgets/alerts_section.dart`
4. `lib/widgets/performance_section.dart`
5. `lib/widgets/quick_action_button.dart`
6. `lib/models/activity_model.dart`
7. `lib/models/alert_model.dart`
8. `lib/providers/dashboard_preferences_provider.dart`

## 10. التعديلات المطلوبة على الملفات الموجودة

1. `lib/screens/dashboard/principal_dashboard.dart` - إضافة الأقسام الجديدة
2. `lib/providers/homework_provider.dart` - إضافة دوال للنشاط الأخير
3. `lib/providers/weekly_plan_provider.dart` - إضافة دوال للنشاط الأخير
4. `lib/utils/unified_design_system.dart` - إضافة أنماط جديدة

