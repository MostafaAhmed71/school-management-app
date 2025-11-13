import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../models/aggregated_homework_model.dart';
import '../../models/aggregated_weekly_plan_model.dart';
import '../../services/homework_aggregation_service.dart';
import '../../services/weekly_plan_aggregation_service.dart';
import '../../services/template_image_export_service.dart';
import '../../services/professional_homework_export_service.dart';
import '../../services/professional_weekly_plan_export_service.dart';
import '../../utils/debug_helper.dart';
import '../../services/firebase_service.dart';
import '../../utils/unified_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/weekly_plan_model.dart';

import '../../utils/helpers.dart';
import 'homework_template_preview.dart';
import 'weekly_plan_template_preview.dart';

/// شاشة معاينة وتصدير القوالب الجاهزة
class TemplatesPreviewScreen extends StatefulWidget {
  const TemplatesPreviewScreen({super.key});

  @override
  State<TemplatesPreviewScreen> createState() => _TemplatesPreviewScreenState();
}

class _TemplatesPreviewScreenState extends State<TemplatesPreviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final HomeworkAggregationService _homeworkService =
      HomeworkAggregationService.instance;
  final WeeklyPlanAggregationService _planService =
      WeeklyPlanAggregationService.instance;
  final FirebaseService _firebase = FirebaseService.instance;

  List<AggregatedHomework> _homeworkTemplates = [];
  List<AggregatedWeeklyPlan> _planTemplates = [];

  bool _isLoading = false;
  String _searchQuery = '';
  EducationLevel? _selectedLevel;
  DateTime _selectedDate = DateTime.now();
  int _selectedWeek = 2; // تعديل للأسبوع الذي يحتوي على بيانات
  bool _showOnlyClassesWithData =
      true; // إظهار الفصول التي تحتوي على بيانات فقط

  // للاستماع للتغييرات في قاعدة البيانات
  StreamSubscription? _homeworkSubscription;
  StreamSubscription? _planSubscription;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // تأخير التهيئة لتجنب مشاكل التركيز
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeDefaultWeek();
        _loadTemplates();
        _setupDataListeners();
      }
    });
  }

  /// تحديد الأسبوع الافتراضي بناءً على البيانات المتاحة
  /// التاريخ يبقى دائماً اليوم الحالي للواجبات اليومية
  Future<void> _initializeDefaultWeek() async {
    try {
      // التاريخ دائماً هو اليوم الحالي للواجبات اليومية
      _selectedDate = DateTime.now();

      // البحث عن أول أسبوع يحتوي على خطط أسبوعية
      final plansSnapshot =
          await FirebaseFirestore.instance.collection('weekly_plans').get();

      if (plansSnapshot.docs.isNotEmpty) {
        final plans = plansSnapshot.docs
            .map((doc) => WeeklyPlanModel.fromFirestore(doc))
            .toList();

        final availableWeeks =
            plans.map((plan) => plan.weekNumber).toSet().toList()..sort();

        if (availableWeeks.isNotEmpty) {
          _selectedWeek = availableWeeks.first;
        }
      }
    } catch (e) {
      // الاحتفاظ بالقيم الافتراضية في حالة الخطأ
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _homeworkSubscription?.cancel();
    _planSubscription?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }

  /// إعداد الاستماع للتغييرات في قاعدة البيانات
  void _setupDataListeners() {
    // الاستماع للتغييرات في الواجبات
    _homeworkSubscription =
        _firebase.homeworksCollection.snapshots().listen((_) {
      if (mounted) {
        _scheduleRefresh();
      }
    });

    // الاستماع للتغييرات في الخطط الأسبوعية
    _planSubscription = _firebase.weeklyPlansCollection.snapshots().listen((_) {
      if (mounted) {
        _scheduleRefresh();
      }
    });
  }

  /// جدولة التحديث لتجنب التحديثات المتكررة
  void _scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        _loadTemplates();
      }
    });
  }

  Future<void> _loadTemplates() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser!;

      // تحميل القوالب حسب دور المستخدم

      if (user.role == UserRole.deputy) {
        // الوكيل يرى مرحلته فقط
        if (user.educationLevel != null) {
          _homeworkTemplates = await _homeworkService.aggregateHomeworksByLevel(
            educationLevel: user.educationLevel!,
            date: _selectedDate,
            includeEmptyClasses: !_showOnlyClassesWithData,
          );
          _planTemplates = await _planService.aggregateWeeklyPlansByLevel(
            educationLevel: user.educationLevel!,
            weekNumber: _selectedWeek,
            includeEmptyClasses: !_showOnlyClassesWithData,
          );
        }
      } else if (user.role == UserRole.principal) {
        // المدير يرى جميع المراحل
        if (_selectedLevel != null) {
          _homeworkTemplates = await _homeworkService.aggregateHomeworksByLevel(
            educationLevel: _selectedLevel!,
            date: _selectedDate,
            includeEmptyClasses: !_showOnlyClassesWithData,
          );
          _planTemplates = await _planService.aggregateWeeklyPlansByLevel(
            educationLevel: _selectedLevel!,
            weekNumber: _selectedWeek,
            includeEmptyClasses: !_showOnlyClassesWithData,
          );
        } else {
          _homeworkTemplates = await _homeworkService.aggregateAllHomeworks(
            date: _selectedDate,
            includeEmptyClasses: !_showOnlyClassesWithData,
          );
          _planTemplates = await _planService.aggregateAllWeeklyPlans(
            weekNumber: _selectedWeek,
            includeEmptyClasses: !_showOnlyClassesWithData,
          );
        }
      }

      // تم تحميل القوالب بنجاح
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل القوالب: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// التحقق من أن التاريخ هو اليوم الحالي
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية القوالب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // تصفية المرحلة (للمدير فقط)
            if (Provider.of<AuthProvider>(context, listen: false)
                .isPrincipal) ...[
              const Text('المرحلة التعليمية:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<EducationLevel?>(
                initialValue: _selectedLevel,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'جميع المراحل',
                ),
                items: [
                  const DropdownMenuItem<EducationLevel?>(
                    value: null,
                    child: Text('جميع المراحل'),
                  ),
                  ...EducationLevel.values.map((level) => DropdownMenuItem(
                        value: level,
                        child: Text(Helpers.getEducationLevelArabic(level)),
                      )),
                ],
                onChanged: (value) {
                  if (mounted) {
                    setState(() => _selectedLevel = value);
                  }
                },
              ),
              const SizedBox(height: 16),
            ],

            // تاريخ الواجبات
            const Text('تاريخ الواجبات:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'يُنصح بعرض الواجبات لليوم الحالي فقط',
                      style: TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null && mounted) {
                  setState(() => _selectedDate = date);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 8),
                    Expanded(child: Text(Helpers.formatDate(_selectedDate))),
                    if (!_isToday(_selectedDate))
                      TextButton(
                        onPressed: () {
                          if (mounted) {
                            setState(() => _selectedDate = DateTime.now());
                          }
                        },
                        child:
                            const Text('اليوم', style: TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // رقم الأسبوع
            const Text('رقم الأسبوع:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _selectedWeek,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: List.generate(16, (index) => index + 1)
                  .map((week) => DropdownMenuItem(
                        value: week,
                        child: Text('الأسبوع $week'),
                      ))
                  .toList(),
              onChanged: (value) {
                if (mounted) {
                  setState(() => _selectedWeek = value ?? 1);
                }
              },
            ),
            const SizedBox(height: 16),

            // خيار عرض الفصول التي تحتوي على بيانات فقط
            Row(
              children: [
                Checkbox(
                  value: _showOnlyClassesWithData,
                  onChanged: (value) {
                    if (mounted) {
                      setState(() {
                        _showOnlyClassesWithData = value ?? false;
                      });
                    }
                  },
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'إخفاء الفصول الفارغة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (mounted) {
                _loadTemplates();
              }
            },
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'خيارات التصدير',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.download,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('تصدير الواجبات المجمعة'),
              subtitle: Text('${_homeworkTemplates.length} قالب'),
              onTap: () {
                Navigator.pop(context);
                _exportAllHomeworkTemplates();
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('تصدير الخطط الأسبوعية'),
              subtitle: Text('${_planTemplates.length} قالب'),
              onTap: () {
                Navigator.pop(context);
                _exportAllPlanTemplates();
              },
            ),
            ListTile(
              leading: const Icon(Icons.archive,
                  color: UnifiedDesignSystem.primaryColor),
              title: const Text('تصدير جميع القوالب'),
              subtitle: const Text('واجبات وخطط أسبوعية'),
              onTap: () {
                Navigator.pop(context);
                _exportAllTemplates();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportAllHomeworkTemplates() async {
    try {
      Helpers.showLoadingDialog(
          context, 'جاري تصدير قوالب الواجبات بالتنسيق الاحترافي...');

      // تصدير كل قالب واجبات مجمع باستخدام الخدمة الاحترافية
      for (final template in _homeworkTemplates) {
        if (template.hasHomeworks) {
          await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
              template);
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
            context, 'تم تصدير قوالب الواجبات الاحترافية بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(
            context, 'خطأ في تصدير قوالب الواجبات الاحترافية: $e');
      }
    }
  }

  Future<void> _exportAllPlanTemplates() async {
    try {
      Helpers.showLoadingDialog(
          context, 'جاري تصدير قوالب الخطط الأسبوعية بالتنسيق الاحترافي...');

      // تصدير كل قالب خطة أسبوعية مجمعة باستخدام الخدمة الاحترافية
      for (final template in _planTemplates) {
        await ProfessionalWeeklyPlanExportService
            .exportWeeklyPlanProfessionally(template);
        await Future.delayed(const Duration(milliseconds: 500));
      }

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(
            context, 'تم تصدير قوالب الخطط الأسبوعية الاحترافية بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(
            context, 'خطأ في تصدير قوالب الخطط الأسبوعية الاحترافية: $e');
      }
    }
  }

  Future<void> _exportAllTemplates() async {
    try {
      Helpers.showLoadingDialog(context, 'جاري تصدير جميع القوالب...');

      // تصدير قوالب الواجبات
      for (final template in _homeworkTemplates) {
        for (final homework in template.homeworks) {
          await TemplateImageExportService.exportHomeworkAsImage(homework);
          await Future.delayed(const Duration(milliseconds: 200));
        }
      }

      // تصدير قوالب الخطط الأسبوعية
      for (final template in _planTemplates) {
        for (final plan in template.sourcePlans) {
          await TemplateImageExportService.exportWeeklyPlanAsImage(plan);
          await Future.delayed(const Duration(milliseconds: 200));
        }
      }

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(context, 'تم تصدير جميع القوالب بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير القوالب: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'القوالب الجاهزة',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () async {
              final currentContext = context;
              if (!mounted) return;

              Helpers.showLoadingDialog(
                  currentContext, 'جاري فحص قاعدة البيانات...');

              try {
                await DebugHelper.fullDatabaseCheck();
              } finally {
                if (mounted && currentContext.mounted) {
                  Helpers.hideLoadingDialog(currentContext);
                  Helpers.showSuccessSnackBar(
                      currentContext, 'تم الفحص - راجع وحدة التحكم للتفاصيل');
                }
              }
            },
            tooltip: 'فحص قاعدة البيانات',
          ),
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
            tooltip: 'تصفية',
          ),
          IconButton(
            onPressed: _showExportOptions,
            icon: const Icon(Icons.download),
            tooltip: 'تصدير',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'قوالب الواجبات', icon: Icon(Icons.assignment)),
            Tab(text: 'قوالب الخطط الأسبوعية', icon: Icon(Icons.table_chart)),
          ],
        ),
      ),
      body: Column(
        children: [
          // شريط البحث ومؤشر التاريخ
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // مؤشر التاريخ الحالي للواجبات
                if (!_isToday(_selectedDate))
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning,
                            color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تعرض الواجبات لتاريخ: ${Helpers.formatDate(_selectedDate)}',
                            style: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            if (mounted) {
                              setState(() => _selectedDate = DateTime.now());
                              _loadTemplates();
                            }
                          },
                          child: const Text('اليوم الحالي',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),

                // شريط البحث
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'البحث في القوالب...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    if (mounted) {
                      setState(() => _searchQuery = value);
                    }
                  },
                ),
              ],
            ),
          ),

          // محتوى التبويبات
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      // تبويب قوالب الواجبات
                      HomeworkTemplatePreview(
                        templates: _homeworkService.searchAggregatedHomeworks(
                          _homeworkTemplates,
                          _searchQuery,
                        ),
                        onRefresh: _loadTemplates,
                        onExportSingle: _exportSingleHomeworkTemplate,
                      ),

                      // تبويب قوالب الخطط الأسبوعية
                      WeeklyPlanTemplatePreview(
                        templates: _planService.searchAggregatedPlans(
                          _planTemplates,
                          _searchQuery,
                        ),
                        onRefresh: _loadTemplates,
                        onExportSingle: _exportSinglePlanTemplate,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// تصدير قالب واجبات واحد باستخدام الخدمة الاحترافية
  Future<void> _exportSingleHomeworkTemplate(
      AggregatedHomework template) async {
    try {
      if (!template.hasHomeworks) {
        Helpers.showErrorSnackBar(
            context, 'لا توجد واجبات في هذا القالب للتصدير');
        return;
      }

      Helpers.showLoadingDialog(context, 'جاري تصدير القالب الاحترافي...');

      // استخدام الخدمة الاحترافية الجديدة للواجبات
      await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
          template);

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(context, 'تم تصدير القالب الاحترافي بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير القالب الاحترافي: $e');
      }
    }
  }

  /// تصدير قالب خطة أسبوعية واحد باستخدام الخدمة الاحترافية
  Future<void> _exportSinglePlanTemplate(AggregatedWeeklyPlan template) async {
    try {
      Helpers.showLoadingDialog(context, 'جاري تصدير القالب الاحترافي...');

      // استخدام الخدمة الاحترافية المحددة
      await ProfessionalWeeklyPlanExportService.exportWeeklyPlanProfessionally(
          template);

      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showSuccessSnackBar(context, 'تم تصدير القالب الاحترافي بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.hideLoadingDialog(context);
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير القالب الاحترافي: $e');
      }
    }
  }
}
