import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/weekly_plan_provider.dart';
import '../models/weekly_plan_model.dart';
import '../models/user_model.dart';
import '../utils/design_system.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../services/weekly_plan_image_export.dart';
import '../widgets/modern_ui_components.dart';

class ProfessionalExportDialog extends StatefulWidget {
  final List<WeeklyPlanModel>? preSelectedPlans;

  const ProfessionalExportDialog({
    super.key,
    this.preSelectedPlans,
  });

  @override
  State<ProfessionalExportDialog> createState() =>
      _ProfessionalExportDialogState();
}

class _ProfessionalExportDialogState extends State<ProfessionalExportDialog> {
  final _formKey = GlobalKey<FormState>();
  final _schoolNameController =
      TextEditingController(text: 'مدرسة النور الأهلية');
  final _academicYearController = TextEditingController(text: '2024-2025');

  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSection;
  String? _selectedSubject;
  String? _selectedTeacher;
  int? _selectedWeek;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    if (widget.preSelectedPlans != null &&
        widget.preSelectedPlans!.isNotEmpty) {
      final firstPlan = widget.preSelectedPlans!.first;
      _selectedLevel = firstPlan.educationLevel;
      _selectedGrade = firstPlan.grade;
      _selectedSection = firstPlan.section;
      _selectedTeacher = firstPlan.teacherName;
      _selectedWeek = firstPlan.weekNumber;
    }
  }

  @override
  void dispose() {
    _schoolNameController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: DesignSystem.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignSystem.radius24),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(DesignSystem.space24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(DesignSystem.space12),
                    decoration: BoxDecoration(
                      color: DesignSystem.primary.withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(DesignSystem.radius12),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf_rounded,
                      color: DesignSystem.primary,
                      size: DesignSystem.iconLarge,
                    ),
                  ),
                  const SizedBox(width: DesignSystem.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تصدير الخطة الأسبوعية',
                          style: DesignSystem.headlineLarge.copyWith(
                            color: DesignSystem.onSurface,
                          ),
                        ),
                        Text(
                          'تصدير كصورة JPEG بتصميم أنيق ومنسق',
                          style: DesignSystem.bodyMedium.copyWith(
                            color: DesignSystem.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    color: DesignSystem.onSurfaceVariant,
                  ),
                ],
              ),

              const SizedBox(height: DesignSystem.space24),

              // معلومات المدرسة
              Text(
                'معلومات المدرسة',
                style: DesignSystem.titleLarge.copyWith(
                  color: DesignSystem.onSurface,
                ),
              ),
              const SizedBox(height: DesignSystem.space12),

              Row(
                children: [
                  Expanded(
                    child: ModernTextField(
                      controller: _schoolNameController,
                      label: 'اسم المدرسة',
                      prefixIcon: Icons.school_rounded,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال اسم المدرسة';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: DesignSystem.space16),
                  Expanded(
                    child: ModernTextField(
                      controller: _academicYearController,
                      label: 'العام الدراسي',
                      prefixIcon: Icons.calendar_today_rounded,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال العام الدراسي';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: DesignSystem.space24),

              // مرشحات التصدير
              Text(
                'مرشحات التصدير',
                style: DesignSystem.titleLarge.copyWith(
                  color: DesignSystem.onSurface,
                ),
              ),
              const SizedBox(height: DesignSystem.space12),

              // المرحلة والصف
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<EducationLevel>(
                      initialValue: _selectedLevel,
                      decoration: InputDecoration(
                        labelText: 'المرحلة التعليمية',
                        prefixIcon: const Icon(Icons.school_rounded),
                        filled: true,
                        fillColor:
                            DesignSystem.surfaceVariant.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(DesignSystem.radius12),
                        ),
                      ),
                      items: _getAvailableEducationLevels().map((level) {
                        return DropdownMenuItem(
                          value: level,
                          child: Text(Helpers.getEducationLevelArabic(level)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedLevel = value;
                          _selectedGrade = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: DesignSystem.space16),
                  if (_selectedLevel != null) ...[
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedGrade,
                        decoration: InputDecoration(
                          labelText: 'الصف',
                          prefixIcon: const Icon(Icons.class_rounded),
                          filled: true,
                          fillColor: DesignSystem.surfaceVariant
                              .withValues(alpha: 0.3),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(DesignSystem.radius12),
                          ),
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
                  ] else ...[
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),

              const SizedBox(height: DesignSystem.space16),

              // القسم والأسبوع
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedSection,
                      decoration: InputDecoration(
                        labelText: 'القسم',
                        prefixIcon: const Icon(Icons.group_rounded),
                        filled: true,
                        fillColor:
                            DesignSystem.surfaceVariant.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(DesignSystem.radius12),
                        ),
                      ),
                      items: AppConstants.defaultSections.map((section) {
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
                  const SizedBox(width: DesignSystem.space16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedWeek,
                      decoration: InputDecoration(
                        labelText: 'الأسبوع',
                        prefixIcon: const Icon(Icons.date_range_rounded),
                        filled: true,
                        fillColor:
                            DesignSystem.surfaceVariant.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(DesignSystem.radius12),
                        ),
                      ),
                      items:
                          List.generate(20, (index) => index + 1).map((week) {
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

              const SizedBox(height: DesignSystem.space32),

              // أزرار التحكم
              Row(
                children: [
                  Expanded(
                    child: ModernButton(
                      text: 'إلغاء',
                      isOutlined: true,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: DesignSystem.space16),
                  Expanded(
                    flex: 2,
                    child: ModernButton(
                      text: 'تصدير صورة',
                      icon: Icons.image_rounded,
                      isLoading: _isExporting,
                      onPressed: _exportWeeklyPlan,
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

  List<EducationLevel> _getAvailableEducationLevels() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user?.role == UserRole.deputy && user?.educationLevel != null) {
      // الوكيل يرى مرحلته فقط
      return [user!.educationLevel!];
    } else if (user?.role == UserRole.principal) {
      // المدير يرى جميع المراحل
      return EducationLevel.values;
    } else {
      // المعلم يرى جميع المراحل
      return EducationLevel.values;
    }
  }

  List<int> _getGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return [1, 2, 3];
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  Future<void> _exportWeeklyPlan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isExporting = true;
    });

    try {
      final weeklyPlanProvider =
          Provider.of<WeeklyPlanProvider>(context, listen: false);

      List<WeeklyPlanModel> plansToExport;

      if (widget.preSelectedPlans != null) {
        plansToExport = widget.preSelectedPlans!;
      } else {
        // تطبيق المرشحات
        plansToExport = weeklyPlanProvider.weeklyPlans.where((plan) {
          bool matches = true;

          if (_selectedLevel != null && plan.educationLevel != _selectedLevel) {
            matches = false;
          }

          if (_selectedGrade != null && plan.grade != _selectedGrade) {
            matches = false;
          }

          if (_selectedSection != null && plan.section != _selectedSection) {
            matches = false;
          }

          if (_selectedWeek != null && plan.weekNumber != _selectedWeek) {
            matches = false;
          }

          return matches;
        }).toList();
      }

      if (plansToExport.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لا توجد خطط أسبوعية تطابق المرشحات المحددة'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      await WeeklyPlanImageExport.saveAndShareWeeklyPlan(
        weeklyPlans: plansToExport,
        schoolName: _schoolNameController.text,
        academicYear: _academicYearController.text,
        teacherName: _selectedTeacher,
        subject: _selectedSubject,
        grade: _selectedGrade,
        section: _selectedSection,
        week: _selectedWeek,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تصدير الخطة الأسبوعية بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء تصدير الخطة الأسبوعية: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }
}
