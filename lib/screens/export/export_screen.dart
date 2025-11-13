import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/enhanced_template_export_service.dart';
import '../../services/export_service.dart';
import '../../services/homework_aggregation_service.dart';
import '../../services/weekly_plan_aggregation_service.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../utils/arabic_numbers_helper.dart';

/// شاشة تصدير البيانات للوكيل والمدير
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final HomeworkAggregationService _homeworkService =
      HomeworkAggregationService.instance;
  final WeeklyPlanAggregationService _planService =
      WeeklyPlanAggregationService.instance;

  bool _isExporting = false;
  EducationLevel? _selectedLevel;
  DateTime _selectedDate = DateTime.now();
  int _selectedWeek = 1;

  // Enhanced export options
  final bool _includeEmptyClasses = false;
  final String _exportFormat = 'image'; // 'image' or 'pdf'
  final bool _showPreview = true;
  final List<String> _selectedSections = [];

  // Export progress tracking
  final double _exportProgress = 0.0;
  final String _exportStatus = '';

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser!;
    final isPrincipal = user.role == UserRole.principal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تصدير البيانات'),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات المستخدم
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معلومات التصدير',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text('المستخدم: ${user.name}'),
                    Text('الدور: ${_getRoleArabic(user.role)}'),
                    if (user.educationLevel != null)
                      Text(
                          'المرحلة: ${Helpers.getEducationLevelArabic(user.educationLevel!)}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // إعدادات التصدير
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إعدادات التصدير',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // تصفية المرحلة (للمدير فقط)
                    if (isPrincipal) ...[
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
                          ...EducationLevel.values
                              .map((level) => DropdownMenuItem(
                                    value: level,
                                    child: Text(
                                        Helpers.getEducationLevelArabic(level)),
                                  )),
                        ],
                        onChanged: (value) =>
                            setState(() => _selectedLevel = value),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // تاريخ الواجبات
                    const Text('تاريخ الواجبات:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020), // السماح بالتواريخ السابقة
                          lastDate: DateTime.now(), // حتى اليوم فقط
                          locale: const Locale('ar', 'SA'), // التوطين العربي
                          helpText: 'اختر تاريخ الواجبات',
                          cancelText: 'إلغاء',
                          confirmText: 'تأكيد',
                        );
                        if (date != null) {
                          setState(() => _selectedDate = date);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[50],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                color: Colors.blue),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                Helpers.formatDate(_selectedDate),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            if (_selectedDate.day == DateTime.now().day &&
                                _selectedDate.month == DateTime.now().month &&
                                _selectedDate.year == DateTime.now().year)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'اليوم',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.calendar_view_week,
                            color: Colors.orange),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      items: List.generate(20, (index) => index + 1)
                          .map((week) => DropdownMenuItem(
                                value: week,
                                child: Text(_getArabicWeekText(week)),
                              ))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedWeek = value ?? 1),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // خيارات التصدير
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'خيارات التصدير',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // تصدير الواجبات
                    _buildExportOption(
                      icon: Icons.assignment,
                      title: 'تصدير الواجبات',
                      subtitle: 'تصدير جميع الواجبات كصور باستخدام القوالب',
                      color: Colors.blue,
                      onTap: _exportHomeworks,
                    ),

                    const SizedBox(height: 12),

                    // تصدير الخطط الأسبوعية
                    _buildExportOption(
                      icon: Icons.table_chart,
                      title: 'تصدير الخطط الأسبوعية',
                      subtitle:
                          'تصدير جميع الخطط الأسبوعية كصور باستخدام القوالب',
                      color: Colors.green,
                      onTap: _exportWeeklyPlans,
                    ),

                    const SizedBox(height: 12),

                    // تصدير شامل
                    _buildExportOption(
                      icon: Icons.archive,
                      title: 'تصدير شامل',
                      subtitle: 'تصدير جميع البيانات (واجبات وخطط أسبوعية)',
                      color: Colors.orange,
                      onTap: _exportAll,
                    ),
                  ],
                ),
              ),
            ),

            if (_isExporting) ...[
              const SizedBox(height: 16),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'جاري التصدير... يرجى الانتظار',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isExporting ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey.shade400,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportHomeworks() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser!;

      // تحديد المرحلة التعليمية
      EducationLevel? targetLevel;
      if (user.role == UserRole.deputy) {
        targetLevel = user.educationLevel;
      } else if (user.role == UserRole.principal) {
        targetLevel = _selectedLevel;
      }

      // جمع الواجبات
      final templates = targetLevel != null
          ? await _homeworkService.aggregateHomeworksByLevel(
              educationLevel: targetLevel,
              date: _selectedDate,
            )
          : await _homeworkService.aggregateAllHomeworks(date: _selectedDate);

      // تصدير الواجبات باستخدام ProfessionalHomeworkExportService
      int exportedCount = 0;
      for (final template in templates) {
        if (template.homeworks.isNotEmpty) {
          await ExportService.instance.exportHomeworksProfessionally(template);
          exportedCount += template.homeworks.length;
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (mounted) {
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير $exportedCount واجب بنجاح',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير الواجبات: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _exportWeeklyPlans() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser!;

      // تحديد المرحلة التعليمية
      EducationLevel? targetLevel;
      if (user.role == UserRole.deputy) {
        targetLevel = user.educationLevel;
      } else if (user.role == UserRole.principal) {
        targetLevel = _selectedLevel;
      }

      // جمع الخطط الأسبوعية
      final templates = targetLevel != null
          ? await _planService.aggregateWeeklyPlansByLevel(
              educationLevel: targetLevel,
              weekNumber: _selectedWeek,
            )
          : await _planService.aggregateAllWeeklyPlans(
              weekNumber: _selectedWeek);

      // تصدير الخطط باستخدام النظام المحسن
      int exportedCount = 0;
      for (final template in templates) {
        for (final plan in template.sourcePlans) {
          await EnhancedTemplateExportService.exportWeeklyPlanWithTemplate(
              plan);
          exportedCount++;
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }

      if (mounted) {
        Helpers.showSuccessSnackBar(
          context,
          'تم تصدير $exportedCount خطة أسبوعية بنجاح',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تصدير الخطط الأسبوعية: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _exportAll() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      await _exportHomeworks();
      await _exportWeeklyPlans();

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم التصدير الشامل بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في التصدير الشامل: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  String _getRoleArabic(UserRole role) {
    switch (role) {
      case UserRole.teacher:
        return 'معلم';
      case UserRole.deputy:
        return 'وكيل';
      case UserRole.principal:
        return 'مدير';
    }
  }

  String _getArabicWeekText(int week) {
    return ArabicNumbersHelper.getArabicWeekText(week);
  }
}
