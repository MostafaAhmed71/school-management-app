import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/weekly_plan_model.dart';
import '../../models/user_model.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../widgets/export_options.dart';
import '../../widgets/professional_export_dialog.dart';

class EnhancedWeeklyPlanListScreen extends StatefulWidget {
  const EnhancedWeeklyPlanListScreen({super.key});

  @override
  State<EnhancedWeeklyPlanListScreen> createState() =>
      _EnhancedWeeklyPlanListScreenState();
}

class _EnhancedWeeklyPlanListScreenState
    extends State<EnhancedWeeklyPlanListScreen> {
  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSection;
  int? _selectedWeek;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadWeeklyPlans();
  }

  void _loadWeeklyPlans() {
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null) {
      switch (user.role) {
        case UserRole.teacher:
          // Teachers see only their own weekly plans
          weeklyPlanProvider.loadTeacherWeeklyPlans(user.id);
          break;
        case UserRole.deputy:
          // Deputies see weekly plans for their education level only
          if (user.educationLevel != null) {
            weeklyPlanProvider.loadWeeklyPlansByEducationLevel(
              user.educationLevel!,
              currentUser: user,
            );
          }
          break;
        case UserRole.principal:
          // Principals see all weekly plans
          weeklyPlanProvider.loadAllWeeklyPlans(currentUser: user);
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'إدارة الخطط الأسبوعية',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: _showProfessionalExport,
            tooltip: 'تصدير احترافي',
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            onPressed: _showExportOptions,
            tooltip: 'تصدير الخطط الأسبوعية',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadWeeklyPlans,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط التصفية
          _buildFilterBar(),

          // قائمة الخطط الأسبوعية
          Expanded(
            child: _buildWeeklyPlansList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          // صف البحث
          TextField(
            decoration: const InputDecoration(
              hintText: 'البحث في الخطط الأسبوعية...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 12),

          // صف المرشحات
          Row(
            children: [
              // المرحلة التعليمية
              Expanded(
                child: DropdownButtonFormField<EducationLevel>(
                  initialValue: _selectedLevel,
                  decoration: const InputDecoration(
                    labelText: 'المرحلة',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: EducationLevel.values.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(Helpers.getEducationLevelArabic(level)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedLevel = value;
                      _selectedGrade = null; // إعادة تعيين الصف
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),

              // الصف
              if (_selectedLevel != null) ...[
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedGrade,
                    decoration: const InputDecoration(
                      labelText: 'الصف',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _getGradesForLevel(_selectedLevel!).map((grade) {
                      return DropdownMenuItem(
                        value: grade,
                        child: Text(
                            Helpers.getGradeArabic(grade, _selectedLevel!)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedGrade = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
              ],

              // الفصل
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSection,
                  decoration: const InputDecoration(
                    labelText: 'الفصل',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ['أ', 'ب', 'ج', 'د', 'هـ'].map((section) {
                    return DropdownMenuItem(
                      value: section,
                      child: Text('فصل $section'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSection = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),

              // الأسبوع
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _selectedWeek,
                  decoration: const InputDecoration(
                    labelText: 'الأسبوع',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: List.generate(20, (index) => index + 1).map((week) {
                    return DropdownMenuItem(
                      value: week,
                      child: Text('الأسبوع $week'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedWeek = value;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // أزرار التحكم
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear),
                label: const Text('مسح المرشحات'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                'عدد الخطط: ${_getFilteredWeeklyPlans().length}',
                style: UnifiedDesignSystem.bodyMedium
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyPlansList() {
    return Selector<WeeklyPlanProvider,
        ({bool isLoading, String? errorMessage, List<WeeklyPlanModel> plans})>(
      selector: (context, provider) => (
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        plans: provider.weeklyPlans,
      ),
      builder: (context, data, child) {
        if (data.isLoading) {
          return UnifiedDesignSystem.buildLoadingIndicator(
            message: 'جاري تحميل الخطط الأسبوعية...',
          );
        }

        if (data.errorMessage != null) {
          return UnifiedDesignSystem.buildErrorState(
            message: data.errorMessage!,
            onRetry: _loadWeeklyPlans,
          );
        }

        final filteredPlans = _getFilteredWeeklyPlans();

        if (filteredPlans.isEmpty) {
          return UnifiedDesignSystem.buildEmptyStateEnhanced(
            icon: Icons.calendar_view_week,
            title: 'لا توجد خطط أسبوعية',
            message: 'لا توجد خطط أسبوعية تطابق المرشحات المحددة',
            iconColor: Colors.grey[400],
          );
        }

        // تجميع الخطط حسب الفصل والأسبوع
        final groupedPlans = _groupPlansByClassAndWeek(filteredPlans);

        return ListView.builder(
          padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
          itemCount: groupedPlans.length,
          itemBuilder: (context, index) {
            final entry = groupedPlans.entries.elementAt(index);
            final classWeekKey = entry.key;
            final plans = entry.value;

            return _buildClassWeekCard(classWeekKey, plans);
          },
        );
      },
    );
  }

  Widget _buildClassWeekCard(String classWeekKey, List<WeeklyPlanModel> plans) {
    final parts = classWeekKey.split('_');
    final displayName = parts.length >= 4
        ? '${parts[0]} ${parts[1]} (${parts[2]}) - الأسبوع ${parts[3]}'
        : classWeekKey;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        title: Text(
          displayName,
          style: UnifiedDesignSystem.headingMedium,
        ),
        subtitle: Text(
          '${plans.length} خطة من ${plans.map((p) => p.teacherName).toSet().length} معلم',
          style: UnifiedDesignSystem.bodyMedium,
        ),
        leading: CircleAvatar(
          backgroundColor: UnifiedDesignSystem.warningColor,
          child: Text(
            '${plans.length}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        children: plans.map((plan) => _buildWeeklyPlanTile(plan)).toList(),
      ),
    );
  }

  Widget _buildWeeklyPlanTile(WeeklyPlanModel plan) {
    return ListTile(
      title: Text('👨‍🏫 ${plan.teacherName}'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📚 ${plan.entries.length} حصة مخططة'),
          Text('📅 تم الإنشاء: ${Helpers.formatDate(plan.createdAt)}'),
          if (plan.entries.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'المواد: ${plan.entries.map((e) => e.subject).toSet().join(', ')}',
              style: UnifiedDesignSystem.bodyMedium
                  .copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
      trailing: Chip(
        label: Text('الأسبوع ${plan.weekNumber}'),
        backgroundColor:
            UnifiedDesignSystem.warningColor.withValues(alpha: 0.1),
      ),
    );
  }

  List<WeeklyPlanModel> _getFilteredWeeklyPlans() {
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);
    var plans = weeklyPlanProvider.weeklyPlans;

    // تطبيق المرشحات
    if (_selectedLevel != null) {
      plans =
          plans.where((plan) => plan.educationLevel == _selectedLevel).toList();
    }

    if (_selectedGrade != null) {
      plans = plans.where((plan) => plan.grade == _selectedGrade).toList();
    }

    if (_selectedSection != null) {
      plans = plans.where((plan) => plan.section == _selectedSection).toList();
    }

    if (_selectedWeek != null) {
      plans = plans.where((plan) => plan.weekNumber == _selectedWeek).toList();
    }

    if (_searchQuery.isNotEmpty) {
      plans = plans
          .where((plan) =>
              plan.teacherName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              plan.entries.any((entry) =>
                  entry.subject
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ||
                  entry.lessonTopic
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase())))
          .toList();
    }

    return plans;
  }

  Map<String, List<WeeklyPlanModel>> _groupPlansByClassAndWeek(
      List<WeeklyPlanModel> plans) {
    final Map<String, List<WeeklyPlanModel>> grouped = {};

    for (final plan in plans) {
      final key =
          '${plan.educationLevelArabic}_${plan.grade}_${plan.section}_${plan.weekNumber}';
      grouped.putIfAbsent(key, () => []).add(plan);
    }

    return grouped;
  }

  List<int> _getGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return [1, 2, 3];
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedLevel = null;
      _selectedGrade = null;
      _selectedSection = null;
      _selectedWeek = null;
      _searchQuery = '';
    });
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const ExportOptions(),
    );
  }

  void _showProfessionalExport() {
    final weeklyPlanProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => ProfessionalExportDialog(
        preSelectedPlans: weeklyPlanProvider.weeklyPlans,
      ),
    );
  }
}
