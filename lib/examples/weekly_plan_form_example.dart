import 'package:flutter/material.dart';
import '../widgets/week_selector_widget.dart';
import '../utils/week_validation_helper.dart';
import '../services/week_calculation_service.dart';
import '../models/weekly_plan_model.dart';

/// مثال على كيفية استخدام نظام الأسابيع في نموذج إنشاء الخطة الأسبوعية
class WeeklyPlanFormExample extends StatefulWidget {
  final WeeklyPlanModel? existingPlan; // للتعديل

  const WeeklyPlanFormExample({
    super.key,
    this.existingPlan,
  });

  @override
  State<WeeklyPlanFormExample> createState() => _WeeklyPlanFormExampleState();
}

class _WeeklyPlanFormExampleState extends State<WeeklyPlanFormExample> {
  final _formKey = GlobalKey<FormState>();

  // بيانات النموذج
  int? _selectedWeekNumber;
  String? _subject;
  String? _grade;
  String? _section;

  // حالة النموذج
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.existingPlan != null) {
      // وضع التعديل
      _selectedWeekNumber = widget.existingPlan!.weekNumber;
      // WeeklyPlanModel doesn't have a single subject field
      // It has entries with multiple subjects
      // _subject = widget.existingPlan!.subject;
      _grade = widget.existingPlan!.grade.toString();
      _section = widget.existingPlan!.section;
    } else {
      // وضع الإنشاء - استخدام الأسبوع الافتراضي
      _selectedWeekNumber = WeekValidationHelper.getDefaultWeekNumber();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingPlan != null
            ? 'تعديل الخطة الأسبوعية'
            : 'إنشاء خطة أسبوعية جديدة'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // معلومات الأسبوع الحالي
              _buildCurrentWeekInfo(),

              const SizedBox(height: 24),

              // اختيار الأسبوع
              WeekSelectorWidget(
                initialWeekNumber: _selectedWeekNumber,
                onWeekSelected: (weekNumber) {
                  setState(() {
                    _selectedWeekNumber = weekNumber;
                    _errorMessage = null; // مسح رسالة الخطأ عند تغيير الأسبوع
                  });
                },
                label: 'الأسبوع الدراسي',
                hint: 'اختر الأسبوع المناسب',
                showWarnings: true,
              ),

              const SizedBox(height: 24),

              // باقي حقول النموذج
              _buildSubjectField(),
              const SizedBox(height: 16),
              _buildGradeField(),
              const SizedBox(height: 16),
              _buildSectionField(),

              const SizedBox(height: 24),

              // رسالة خطأ
              if (_errorMessage != null) _buildErrorMessage(),

              const SizedBox(height: 16),

              // أزرار الحفظ والإلغاء
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentWeekInfo() {
    final currentWeek = WeekCalculationService.instance.getCurrentWeekNumber();
    final weekInfo = WeekCalculationService.instance.getWeekInfo(currentWeek);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue.shade600),
              const SizedBox(width: 8),
              Text(
                'معلومات الأسبوع الحالي',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'الأسبوع الحالي: $currentWeek',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'ينتهي في: ${_formatDateTime(weekInfo.endDate)}',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
          if (weekInfo.status == WeekStatus.current)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '✅ يمكن إنشاء خطط لهذا الأسبوع',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSubjectField() {
    return TextFormField(
      initialValue: _subject,
      decoration: const InputDecoration(
        labelText: 'المادة',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.book),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إدخال اسم المادة';
        }
        return null;
      },
      onSaved: (value) => _subject = value?.trim(),
    );
  }

  Widget _buildGradeField() {
    return TextFormField(
      initialValue: _grade,
      decoration: const InputDecoration(
        labelText: 'الصف',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.school),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إدخال الصف';
        }
        return null;
      },
      onSaved: (value) => _grade = value?.trim(),
    );
  }

  Widget _buildSectionField() {
    return TextFormField(
      initialValue: _section,
      decoration: const InputDecoration(
        labelText: 'الفصل',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.class_),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إدخال الفصل';
        }
        return null;
      },
      onSaved: (value) => _section = value?.trim(),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red.shade600, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(widget.existingPlan != null
                    ? 'حفظ التعديلات'
                    : 'إنشاء الخطة'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('إلغاء'),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSave() async {
    // التحقق من صحة النموذج
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // التحقق من اختيار الأسبوع
    if (_selectedWeekNumber == null) {
      setState(() {
        _errorMessage = 'يرجى اختيار الأسبوع';
      });
      return;
    }

    // التحقق من صحة الأسبوع
    final weekValidation = widget.existingPlan != null
        ? WeekValidationHelper.validateWeekForEditing(_selectedWeekNumber!)
        : WeekValidationHelper.validateWeekForCreation(_selectedWeekNumber!);

    if (!weekValidation.isValid) {
      setState(() {
        _errorMessage = weekValidation.errorMessage;
      });
      return;
    }

    // حفظ البيانات
    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // هنا يتم حفظ البيانات في قاعدة البيانات
      await _savePlan();

      // العودة للشاشة السابقة
      if (mounted) {
        Navigator.of(context).pop(true); // true يعني تم الحفظ بنجاح
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'خطأ في حفظ الخطة: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _savePlan() async {
    // محاكاة حفظ البيانات
    await Future.delayed(const Duration(seconds: 2));

    // هنا يتم استدعاء خدمة حفظ الخطة الأسبوعية
    // final planService = WeeklyPlanService.instance;
    // await planService.createWeeklyPlan(plan);
  }

  String _formatDateTime(DateTime dateTime) {
    final weekdays = [
      '',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد'
    ];
    final months = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];

    return '${weekdays[dateTime.weekday]} ${dateTime.day} ${months[dateTime.month]} '
        'الساعة ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
