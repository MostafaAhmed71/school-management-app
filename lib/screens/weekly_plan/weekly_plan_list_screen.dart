import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/weekly_plan_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../widgets/export_options.dart';
import '../../widgets/custom_app_bar.dart';
import 'enhanced_create_weekly_plan_screen.dart';
import 'weekly_plan_detail_screen.dart';

class WeeklyPlanListScreen extends StatefulWidget {
  const WeeklyPlanListScreen({super.key});

  @override
  State<WeeklyPlanListScreen> createState() => _WeeklyPlanListScreenState();
}

class _WeeklyPlanListScreenState extends State<WeeklyPlanListScreen> {
  EducationLevel? _filterLevel;
  int? _filterGrade;
  String? _filterSection;
  int? _filterWeek;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload plans when returning to this screen
    _loadPlans();
  }

  // Database diagnosis method
  Future<void> _runDatabaseDiagnosis() async {
    if (!mounted) return; // Add mounted check

    try {
      final planProvider =
          Provider.of<WeeklyPlanProvider>(context, listen: false);
      print('\n🔍 === DATABASE DIAGNOSIS ===');
      await planProvider.diagnoseWeeklyPlans();
      print('=== END DIAGNOSIS ===\n');
    } catch (e) {
      print('❌ Error running diagnosis: $e');
    }
  }

  Future<void> _loadPlans() async {
    if (!mounted) return; // Add mounted check

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final planProvider =
        Provider.of<WeeklyPlanProvider>(context, listen: false);
    final user = authProvider.currentUser;

    // التحقق من وجود المستخدم
    if (user == null) return;

    // Debug: Print current user info and date
    print('🔍 Loading plans for teacher: ${user.id} (${user.name})');
    print('📅 Current date: ${DateTime.now()}');

    // Load plans based on user role
    if (user.role == UserRole.teacher) {
      planProvider.loadTeacherWeeklyPlans(user.id);

      // Debug: Wait a moment and then check what plans were loaded
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return; // Add mounted check

        final loadedPlans = planProvider.weeklyPlans;
        print('📊 Total plans loaded: ${loadedPlans.length}');

        if (loadedPlans.isEmpty) {
          print('⚠️ No plans found for teacher ${user.id}');
          // Run full database diagnosis
          if (mounted) {
            _runDatabaseDiagnosis();
          }
        } else {
          print('📋 Plans found:');
          for (int i = 0; i < loadedPlans.length; i++) {
            final plan = loadedPlans[i];
            print('  Plan ${i + 1}:');
            print('    - ID: ${plan.id}');
            print('    - Week: ${plan.weekNumber}');
            print('    - Grade/Section: ${plan.grade}/${plan.section}');
            print('    - Created: ${plan.createdAt}');
            print('    - Entries: ${plan.entries.length}');
          }
        }
      });
    } else if (user.role == UserRole.deputy) {
      if (user.educationLevel != null) {
        planProvider.loadWeeklyPlansByEducationLevel(
          user.educationLevel!,
          currentUser: user,
        );
      }
    } else if (user.role == UserRole.principal) {
      planProvider.loadAllWeeklyPlans(currentUser: user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final planProvider = Provider.of<WeeklyPlanProvider>(context);
    final user = authProvider.currentUser;

    // التحقق من وجود المستخدم
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    List<WeeklyPlanModel> filteredPlans = planProvider.weeklyPlans;

    // Apply user role filtering
    if (user.role == UserRole.teacher) {
      filteredPlans =
          filteredPlans.where((p) => p.teacherId == user.id).toList();
    } else if (user.role == UserRole.deputy) {
      filteredPlans = filteredPlans
          .where((p) => p.educationLevel == user.educationLevel)
          .toList();
    }

    // Apply filters
    filteredPlans = planProvider.filterWeeklyPlans(
      plans: filteredPlans,
      level: _filterLevel,
      grade: _filterGrade,
      section: _filterSection,
      weekNumber: _filterWeek,
      searchQuery: _searchQuery,
    );

    // استخراج جميع أرقام الأسابيع المتوفرة للمعلم
    final weekNumbers = filteredPlans.map((p) => p.weekNumber).toSet().toList()
      ..sort();

    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: CustomAppBar(
        title: 'الخطط الأسبوعية',
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          AppBarIconButton(
            icon: Icons.filter_list,
            onPressed: _showFilters,
            tooltip: 'تصفية',
          ),
          AppBarIconButton(
            icon: Icons.bug_report,
            onPressed: _runDatabaseDiagnosis,
            tooltip: 'تشخيص قاعدة البيانات',
          ),
          if (user.role != UserRole.teacher)
            AppBarIconButton(
              icon: Icons.download,
              onPressed: _showExportOptions,
              tooltip: 'تصدير',
            ),
        ],
      ),
      body: Column(
        children: [
          // Modern Search Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            color: Colors.white,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'البحث في الخطط...',
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: UnifiedDesignSystem.backgroundColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Week Filter - Modern Design
          if (user.role == UserRole.teacher && weekNumbers.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'اختر الأسبوع:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: UnifiedDesignSystem.backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButton<int>(
                        value: _filterWeek,
                        hint: const Text(
                          'كل الأسابيع',
                          style: TextStyle(fontFamily: 'Cairo'),
                        ),
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: [
                          const DropdownMenuItem<int>(
                            value: null,
                            child: Text('كل الأسابيع',
                                style: TextStyle(fontFamily: 'Cairo')),
                          ),
                          ...weekNumbers.map((w) => DropdownMenuItem<int>(
                                value: w,
                                child: Text(
                                  'الأسبوع $w',
                                  style: const TextStyle(fontFamily: 'Cairo'),
                                ),
                              )),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _filterWeek = val;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Modern Plans List
          Expanded(
            child: planProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredPlans.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: UnifiedDesignSystem.primaryColor
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.calendar_view_week_outlined,
                                  size: 48,
                                  color: UnifiedDesignSystem.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'لا توجد خطط أسبوعية',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'ابدأ بإنشاء خطتك الأسبوعية الأولى',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: UnifiedDesignSystem.textSecondary,
                                  fontFamily: 'Cairo',
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const EnhancedCreateWeeklyPlanScreen(),
                                    ),
                                  );
                                },
                                style: UnifiedDesignSystem.primaryButtonStyle,
                                icon: const Icon(Icons.add),
                                label: const Text('إنشاء خطة جديدة'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadPlans,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: filteredPlans.length,
                          itemBuilder: (context, index) {
                            final plan = filteredPlans[index];
                            return _ModernWeeklyPlanItem(
                              plan: plan,
                              canEdit: user.role == UserRole.teacher &&
                                  plan.teacherId == user.id,
                              onTap: () => _viewPlanDetails(plan),
                              onDelete: () => _deletePlan(plan),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: user.role == UserRole.teacher
          ? FloatingActionButton.extended(
              heroTag: "weekly_plan_fab",
              onPressed: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const EnhancedCreateWeeklyPlanScreen(),
                      ),
                    )
                    .then((_) => _loadPlans());
              },
              backgroundColor: UnifiedDesignSystem.primaryColor,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'خطة جديدة',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  void _showFilters() {
    // TODO: Implement filters sheet
    Helpers.showSnackBar(context, 'تصفية الخطط (قيد التطوير)');
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const ExportOptions(),
    );
  }

  void _viewPlanDetails(WeeklyPlanModel plan) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WeeklyPlanDetailScreen(plan: plan),
      ),
    );
  }

  Future<void> _deletePlan(WeeklyPlanModel plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه الخطة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final planProvider =
            Provider.of<WeeklyPlanProvider>(context, listen: false);
        await planProvider.deleteWeeklyPlan(plan.id);
        if (mounted) {
          Helpers.showSuccessSnackBar(context, 'تم حذف الخطة بنجاح');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف الخطة: $e');
        }
      }
    }
  }
}

class _ModernWeeklyPlanItem extends StatelessWidget {
  final WeeklyPlanModel plan;
  final bool canEdit;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ModernWeeklyPlanItem({
    required this.plan,
    required this.canEdit,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: UnifiedDesignSystem.dividerColor,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: UnifiedDesignSystem.warningColor
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_view_week_outlined,
                      color: UnifiedDesignSystem.warningColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الأسبوع ${plan.weekNumber}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            color: UnifiedDesignSystem.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.class_outlined,
                              size: 16,
                              color: UnifiedDesignSystem.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${Helpers.getGradeArabic(plan.grade, plan.educationLevel)} - فصل ${plan.section}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: UnifiedDesignSystem.textSecondary,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (canEdit)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 22,
                      ),
                      tooltip: 'حذف',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Stats
              Row(
                children: [
                  Expanded(
                    child: _buildStat(
                      'عدد الحصص',
                      '${plan.entries.length}',
                      Icons.book_outlined,
                      UnifiedDesignSystem.primaryColor,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: UnifiedDesignSystem.dividerColor,
                  ),
                  Expanded(
                    child: _buildStat(
                      'المعلم',
                      plan.teacherName,
                      Icons.person_outline,
                      UnifiedDesignSystem.successColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: UnifiedDesignSystem.textHint,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: UnifiedDesignSystem.textPrimary,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
