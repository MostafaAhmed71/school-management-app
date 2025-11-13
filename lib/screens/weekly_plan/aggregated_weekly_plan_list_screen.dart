import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/aggregated_weekly_plan_model.dart';
import '../../models/weekly_plan_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/weekly_plan_aggregation_service.dart';
import '../../services/export_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';

/// شاشة عرض الخطط الأسبوعية المجمعة حسب الفصل
class AggregatedWeeklyPlanListScreen extends StatefulWidget {
  const AggregatedWeeklyPlanListScreen({super.key});

  @override
  State<AggregatedWeeklyPlanListScreen> createState() =>
      _AggregatedWeeklyPlanListScreenState();
}

class _AggregatedWeeklyPlanListScreenState
    extends State<AggregatedWeeklyPlanListScreen> {
  final WeeklyPlanAggregationService _planService =
      WeeklyPlanAggregationService.instance;

  List<AggregatedWeeklyPlan> _aggregatedPlans = [];
  bool _isLoading = false;
  String _searchQuery = '';
  int _selectedWeek = 1;
  EducationLevel? _selectedLevel;

  @override
  void initState() {
    super.initState();
    _loadAggregatedPlans();
  }

  Future<void> _loadAggregatedPlans() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser!;

      List<AggregatedWeeklyPlan> plans;

      if (user.role == UserRole.deputy) {
        // الوكيل يرى مرحلته فقط
        plans = await _planService.aggregateWeeklyPlansByLevel(
          educationLevel: user.educationLevel!,
          weekNumber: _selectedWeek,
        );
      } else if (user.role == UserRole.principal) {
        // المدير يرى المرحلة المختارة أو جميع المراحل
        if (_selectedLevel != null) {
          plans = await _planService.aggregateWeeklyPlansByLevel(
            educationLevel: _selectedLevel!,
            weekNumber: _selectedWeek,
          );
        } else {
          plans = await _planService.aggregateAllWeeklyPlans(
            weekNumber: _selectedWeek,
          );
        }
      } else {
        // المعلم لا يحتاج لهذه الشاشة
        plans = [];
      }

      if (mounted) {
        setState(() {
          _aggregatedPlans = plans;
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل الخطط: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<AggregatedWeeklyPlan> get _filteredPlans {
    return _planService.searchAggregatedPlans(_aggregatedPlans, _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('جداول الفصول'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showWeekPicker,
            icon: const Icon(Icons.calendar_view_week),
            tooltip: 'اختيار الأسبوع',
          ),
          if (user.role == UserRole.principal)
            IconButton(
              onPressed: _showLevelFilter,
              icon: const Icon(Icons.filter_list),
              tooltip: 'تصفية المرحلة',
            ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'البحث في الخطط...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // معلومات الأسبوع والمرحلة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[100],
            child: Row(
              children: [
                Icon(Icons.calendar_view_week,
                    color: Colors.grey[600], size: 16),
                const SizedBox(width: 8),
                Text(
                  'الأسبوع: $_selectedWeek',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                if (_selectedLevel != null) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.school, color: Colors.grey[600], size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'المرحلة: ${Helpers.getEducationLevelArabic(_selectedLevel!)}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ],
            ),
          ),

          // قائمة الخطط المجمعة
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPlans.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_today_outlined,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'لا توجد خطط للأسبوع المحدد',
                              style:
                                  TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAggregatedPlans,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredPlans.length,
                          itemBuilder: (context, index) {
                            final aggregated = _filteredPlans[index];
                            return _AggregatedWeeklyPlanCard(
                              aggregatedPlan: aggregated,
                              onTap: () => _viewPlanDetails(aggregated),
                              onExport: _exportProfessionalWeeklyPlan,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showWeekPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختيار الأسبوع'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: 52, // عدد الأسابيع في السنة
            itemBuilder: (context, index) {
              final week = index + 1;
              return ListTile(
                title: Text('الأسبوع $week'),
                leading: Radio<int>(
                  value: week,
                  groupValue: _selectedWeek,
                  onChanged: (value) {
                    setState(() => _selectedWeek = value!);
                    Navigator.pop(context);
                    _loadAggregatedPlans();
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showLevelFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختيار المرحلة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('جميع المراحل'),
              leading: Radio<EducationLevel?>(
                value: null,
                groupValue: _selectedLevel,
                onChanged: (value) {
                  setState(() => _selectedLevel = value);
                  Navigator.pop(context);
                  _loadAggregatedPlans();
                },
              ),
            ),
            ...EducationLevel.values.map((level) => ListTile(
                  title: Text(Helpers.getEducationLevelArabic(level)),
                  leading: Radio<EducationLevel?>(
                    value: level,
                    groupValue: _selectedLevel,
                    onChanged: (value) {
                      setState(() => _selectedLevel = value);
                      Navigator.pop(context);
                      _loadAggregatedPlans();
                    },
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _viewPlanDetails(AggregatedWeeklyPlan aggregated) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            _WeeklyPlanDetailsScreen(aggregatedPlan: aggregated),
      ),
    );
  }

  /// تصدير الخطة الأسبوعية بالتصميم الاحترافي الجديد
  Future<void> _exportProfessionalWeeklyPlan(
      AggregatedWeeklyPlan aggregated) async {
    try {
      Helpers.showLoadingDialog(context, 'جاري تصدير الخطة الاحترافية...');

      await ExportService.instance.exportAggregatedWeeklyPlan(aggregated);

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(context, 'تم تصدير الخطة الاحترافية بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير الخطة الاحترافية: $e');
      }
    }
  }
}

/// بطاقة عرض الخطط المجمعة
class _AggregatedWeeklyPlanCard extends StatelessWidget {
  final AggregatedWeeklyPlan aggregatedPlan;
  final VoidCallback onTap;
  final Function(AggregatedWeeklyPlan)? onExport;

  const _AggregatedWeeklyPlanCard({
    required this.aggregatedPlan,
    required this.onTap,
    this.onExport,
  });

  int _getFilledPeriodsCount(AggregatedWeeklyPlan plan) {
    int count = 0;
    for (final dayEntries in plan.schedule.values) {
      for (final entry in dayEntries.values) {
        if (entry.subject.isNotEmpty) {
          count++;
        }
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان الفصل
              Row(
                children: [
                  const Icon(Icons.table_chart, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      aggregatedPlan.displayName,
                      style: AppTheme.headingStyle,
                    ),
                  ),
                  // زر التصدير الاحترافي
                  if (aggregatedPlan.sourcePlans.isNotEmpty && onExport != null)
                    IconButton(
                      onPressed: () => onExport!(aggregatedPlan),
                      icon: const Icon(Icons.download_rounded),
                      tooltip: 'تصدير احترافي',
                      color: AppTheme.primaryColor,
                    ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: aggregatedPlan.sourcePlans.isNotEmpty
                          ? Colors.green[100]
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'الأسبوع ${aggregatedPlan.weekNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: aggregatedPlan.sourcePlans.isNotEmpty
                            ? Colors.green[700]
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (aggregatedPlan.sourcePlans.isNotEmpty) ...[
                // إحصائيات الجدول
                Row(
                  children: [
                    _buildStatChip(
                        '${_getFilledPeriodsCount(aggregatedPlan)} حصة',
                        Colors.blue),
                    const SizedBox(width: 8),
                    _buildStatChip(
                        '${aggregatedPlan.uniqueSubjects.length} مادة',
                        Colors.green),
                    const SizedBox(width: 8),
                    _buildStatChip('${aggregatedPlan.sourcePlans.length} معلم',
                        Colors.orange),
                  ],
                ),

                const SizedBox(height: 8),

                // المواد
                if (aggregatedPlan.uniqueSubjects.isNotEmpty)
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: aggregatedPlan.uniqueSubjects
                        .take(5)
                        .map((subject) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                subject,
                                style: TextStyle(
                                    fontSize: 10, color: Colors.blue[700]),
                              ),
                            ))
                        .toList(),
                  ),
              ] else ...[
                Text(
                  'لا توجد خطط لهذا الفصل',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}

/// شاشة تفاصيل الخطة المجمعة
class _WeeklyPlanDetailsScreen extends StatelessWidget {
  final AggregatedWeeklyPlan aggregatedPlan;

  const _WeeklyPlanDetailsScreen({required this.aggregatedPlan});

  int _getFilledPeriodsCount() {
    int count = 0;
    for (final dayEntries in aggregatedPlan.schedule.values) {
      for (final entry in dayEntries.values) {
        if (entry.subject.isNotEmpty) {
          count++;
        }
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(aggregatedPlan.displayName),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات الجدول
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('معلومات الجدول', style: AppTheme.headingStyle),
                    const SizedBox(height: 8),
                    Text('الأسبوع: ${aggregatedPlan.weekNumber}'),
                    Text('عدد الحصص: ${_getFilledPeriodsCount()}'),
                    Text('عدد المواد: ${aggregatedPlan.uniqueSubjects.length}'),
                    Text('عدد المعلمين: ${aggregatedPlan.sourcePlans.length}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // الجدول الأسبوعي
            if (aggregatedPlan.sourcePlans.isNotEmpty) ...[
              const Text('الجدول الأسبوعي', style: AppTheme.headingStyle),
              const SizedBox(height: 8),
              _buildScheduleTable(context),
            ] else ...[
              const Center(
                child: Text(
                  'لا توجد خطط لهذا الفصل',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleTable(BuildContext context) {
    // تحويل بيانات الجدول إلى تنسيق المكون الجديد
    final Map<dynamic, Map<int, dynamic>> scheduleData = {};

    for (final day in WeekDay.values) {
      scheduleData[day] = {};
      for (int period = 1; period <= AppConstants.periodsPerDay; period++) {
        final entry = aggregatedPlan.schedule[day]?[period];
        if (entry != null && entry.subject.isNotEmpty) {
          scheduleData[day]![period] = {
            'subject': entry.subject,
            'lessonTopic': entry.lessonTopic,
          };
        }
      }
    }

    // إنشاء جدول مخصص بدلاً من استخدام ProfessionalScheduleTable
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // عنوان الجدول
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withValues(alpha: 0.8)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_view_week,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'الجدول المجمع - ${aggregatedPlan.displayName}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // الجدول - مباشرة بدون حاويات إضافية
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _buildImprovedTable(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImprovedTable(BuildContext context) {
    return SizedBox(
      width: ResponsiveTableDesign.getTableWidth(context),
      child: Table(
        border: ResponsiveTableDesign.getTableBorder(context),
        columnWidths: ResponsiveTableDesign.getWeeklyTableColumnWidths(context),
        children: [
          // رأس الجدول
          TableRow(
            decoration: ResponsiveTableDesign.getHeaderDecoration(context),
            children: [
              _buildHeaderCell(context, 'الحصة'),
              _buildHeaderCell(context, 'الأحد'),
              _buildHeaderCell(context, 'الاثنين'),
              _buildHeaderCell(context, 'الثلاثاء'),
              _buildHeaderCell(context, 'الأربعاء'),
              _buildHeaderCell(context, 'الخميس'),
            ],
          ),

          // صفوف الحصص
          ...List.generate(AppConstants.periodsPerDay, (periodIndex) {
            final period = periodIndex + 1;
            return TableRow(
              decoration:
                  ResponsiveTableDesign.getRowDecoration(context, periodIndex),
              children: [
                _buildPeriodNumberCell(context, period),
                ...WeekDay.values.map((day) {
                  final entry = aggregatedPlan.schedule[day]?[period];
                  return _buildScheduleCell(context, entry);
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(BuildContext context, String text) {
    return Container(
      height: ResponsiveTableDesign.getCellHeight(context),
      padding: ResponsiveTableDesign.getCellPadding(context),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: ResponsiveTableDesign.getHeaderTextStyle(context),
        ),
      ),
    );
  }

  Widget _buildPeriodNumberCell(BuildContext context, int periodNumber) {
    return Container(
      height: ResponsiveTableDesign.getCellHeight(context),
      padding: ResponsiveTableDesign.getCellPadding(context),
      decoration: BoxDecoration(
        color: const Color(0xFF124586).withValues(alpha: 0.05),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF124586).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$periodNumber',
            style: ResponsiveTableDesign.getPeriodTextStyle(context),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleCell(BuildContext context, WeeklyPlanEntry? entry) {
    final hasContent = entry != null && entry.subject.isNotEmpty;
    final cellHeight = ResponsiveTableDesign.getCellHeight(context);
    final cellPadding = ResponsiveTableDesign.getCellPadding(context);
    final fontSize = ResponsiveTableDesign.getTableFontSize(context);

    return Container(
      height: cellHeight,
      padding: cellPadding,
      decoration: BoxDecoration(
        color: hasContent
            ? const Color(0xFF124586).withValues(alpha: 0.1)
            : Colors.grey[50],
        border: Border.all(
          color: hasContent
              ? const Color(0xFF124586).withValues(alpha: 0.3)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: hasContent
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.getDeviceType(context) ==
                            DeviceType.mobile
                        ? 3
                        : 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF124586).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    entry.subject,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF124586),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: ResponsiveHelper.getDeviceType(context) ==
                            DeviceType.mobile
                        ? 1
                        : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (entry.lessonTopic.isNotEmpty &&
                    ResponsiveHelper.getDeviceType(context) !=
                        DeviceType.mobile) ...[
                  const SizedBox(height: 2),
                  Text(
                    entry.lessonTopic,
                    style: TextStyle(
                      fontSize: fontSize - 1,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.remove_circle_outline,
                  size: 20,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 2),
                Text(
                  'فارغة',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }
}
