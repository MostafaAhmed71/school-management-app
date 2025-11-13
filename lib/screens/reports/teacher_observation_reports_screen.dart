import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/student_observation_report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/student_observation_report_model.dart';
import '../../models/user_model.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';

class TeacherObservationReportsScreen extends StatefulWidget {
  const TeacherObservationReportsScreen({super.key});

  @override
  State<TeacherObservationReportsScreen> createState() =>
      _TeacherObservationReportsScreenState();
}

class _TeacherObservationReportsScreenState
    extends State<TeacherObservationReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // تأجيل تحميل التقارير حتى بعد اكتمال البناء
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReports();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadReports() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final reportProvider =
        Provider.of<StudentObservationReportProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      reportProvider.loadPendingReportsForTeacher(authProvider.currentUser!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'ملاحظات الطلاب',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(
              icon: Icon(Icons.pending_actions),
              text: 'معلقة',
            ),
            Tab(
              icon: Icon(Icons.check_circle),
              text: 'مكتملة',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingTab(),
          _buildCompletedTab(),
        ],
      ),
    );
  }

  Widget _buildPendingTab() {
    return Consumer<StudentObservationReportProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.pendingReports.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 48,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'لا توجد طلبات ملاحظات معلقة',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'جميع طلبات الملاحظات مكتملة',
                  style: TextStyle(
                    fontSize: 14,
                    color: UnifiedDesignSystem.textSecondary,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          );
        }

        // جمع جميع الملاحظات المعلقة في قائمة واحدة
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final teacherId = authProvider.currentUser!.id;
        final pendingObservations = <Map<String, dynamic>>[];

        for (var report in provider.pendingReports) {
          final teacherObs = report.getObservationsByTeacher(teacherId);
          for (var obs in teacherObs) {
            if (!obs.isCompleted) {
              pendingObservations.add({
                'report': report,
                'observation': obs,
              });
            }
          }
        }

        if (pendingObservations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 48,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'لا توجد طلبات ملاحظات معلقة',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadReports(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pendingObservations.length,
            itemBuilder: (context, index) {
              final item = pendingObservations[index];
              final report = item['report'] as StudentObservationReportModel;
              final observation = item['observation'] as TeacherObservation;
              return _buildObservationCard(
                context,
                report,
                observation,
                isPending: true,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCompletedTab() {
    return Consumer<StudentObservationReportProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // جمع جميع الملاحظات المكتملة
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final teacherId = authProvider.currentUser!.id;

        final completedReports = <StudentObservationReportModel>[];
        for (var report in provider.pendingReports) {
          final teacherObs = report.getObservationsByTeacher(teacherId);
          final completed = teacherObs.where((obs) => obs.isCompleted).toList();
          if (completed.isNotEmpty) {
            completedReports.add(report);
          }
        }

        if (completedReports.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:
                        UnifiedDesignSystem.successColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 48,
                    color: UnifiedDesignSystem.successColor,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'لا توجد ملاحظات مكتملة',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }

        // جمع جميع الملاحظات المكتملة في قائمة واحدة
        final completedObservations = <Map<String, dynamic>>[];
        for (var report in completedReports) {
          final teacherObs = report.getObservationsByTeacher(teacherId);
          for (var obs in teacherObs) {
            if (obs.isCompleted) {
              completedObservations.add({
                'report': report,
                'observation': obs,
              });
            }
          }
        }

        if (completedObservations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:
                        UnifiedDesignSystem.successColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 48,
                    color: UnifiedDesignSystem.successColor,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'لا توجد ملاحظات مكتملة',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadReports(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: completedObservations.length,
            itemBuilder: (context, index) {
              final item = completedObservations[index];
              final report = item['report'] as StudentObservationReportModel;
              final observation = item['observation'] as TeacherObservation;
              return _buildObservationCard(
                context,
                report,
                observation,
                isPending: false,
              );
            },
          ),
        );
      },
    );
  }

  /// بناء بطاقة ملاحظة متجاوبة مع الهواتف
  Widget _buildObservationCard(
    BuildContext context,
    StudentObservationReportModel report,
    TeacherObservation observation, {
    required bool isPending,
  }) {
    final isCompleted = observation.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showObservationDialog(context, report, observation),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // رأس البطاقة
                Row(
                  children: [
                    // أيقونة الحالة
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isCompleted
                                ? UnifiedDesignSystem.successColor
                                : UnifiedDesignSystem.warningColor)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isCompleted
                            ? Icons.check_circle_outline
                            : Icons.pending_outlined,
                        color: isCompleted
                            ? UnifiedDesignSystem.successColor
                            : UnifiedDesignSystem.warningColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // اسم الطالب
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.studentName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                              color: UnifiedDesignSystem.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            observation.subject,
                            style: TextStyle(
                              fontSize: 14,
                              color: UnifiedDesignSystem.textSecondary,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                    // شارة الحالة
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: (isCompleted
                                ? UnifiedDesignSystem.successColor
                                : UnifiedDesignSystem.warningColor)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isCompleted
                              ? UnifiedDesignSystem.successColor
                              : UnifiedDesignSystem.warningColor,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        isCompleted ? 'مكتمل' : 'معلق',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isCompleted
                              ? UnifiedDesignSystem.successColor
                              : UnifiedDesignSystem.warningColor,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                // معلومات إضافية
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: UnifiedDesignSystem.textHint,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'تاريخ الطلب: ${report.formattedCreatedDate}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: UnifiedDesignSystem.textSecondary,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
                if (isCompleted && observation.observations != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: UnifiedDesignSystem.primaryColor
                          .withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.note_outlined,
                          size: 18,
                          color: UnifiedDesignSystem.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            observation.observations!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: UnifiedDesignSystem.textSecondary,
                              fontFamily: 'Cairo',
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                // زر الإجراء
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _showObservationDialog(context, report, observation),
                    icon: Icon(
                      isCompleted
                          ? Icons.edit_outlined
                          : Icons.edit_note_outlined,
                      size: 18,
                    ),
                    label: Text(
                      isCompleted ? 'تعديل الملاحظات' : 'إضافة الملاحظات',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCompleted
                          ? UnifiedDesignSystem.warningColor
                          : UnifiedDesignSystem.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// حساب عدد الكلمات في النص
  int _countWords(String text) {
    if (text.trim().isEmpty) return 0;

    // إزالة المسافات الزائدة وتقسيم النص إلى كلمات
    final words = text.trim().split(RegExp(r'\s+'));
    return words.where((word) => word.isNotEmpty).length;
  }

  void _showObservationDialog(
    BuildContext context,
    StudentObservationReportModel report,
    TeacherObservation teacherObservation,
  ) {
    final observationController = TextEditingController(
      text: teacherObservation.observations ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // حساب عدد الكلمات
          int wordCount = _countWords(observationController.text);
          bool isExceeded = wordCount > 40;

          return AlertDialog(
            title: Text(
              'ملاحظات عن ${report.studentName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // معلومات الطالب (المرحلة، الصف، الفصل)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.school,
                            size: 20, color: Colors.black54),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                report.studentName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${report.educationLevel != null ? Helpers.getEducationLevelArabic(report.educationLevel!) : ''} ${report.grade != null ? Helpers.getGradeArabic(report.grade!, report.educationLevel ?? EducationLevel.middle) : ''} ${report.section ?? ''}',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // معلومات المادة
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: UnifiedDesignSystem.primaryColor
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.subject,
                          color: UnifiedDesignSystem.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'المادة: ${teacherObservation.subject}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: UnifiedDesignSystem.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // عداد الكلمات
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isExceeded
                          ? Colors.red.withValues(alpha: 0.1)
                          : Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isExceeded ? Colors.red : Colors.blue,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isExceeded ? Icons.warning : Icons.info_outline,
                          size: 20,
                          color: isExceeded ? Colors.red : Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isExceeded
                                ? 'تجاوزت الحد الأقصى! ($wordCount / 40 كلمة)'
                                : 'عدد الكلمات: $wordCount / 40',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isExceeded ? Colors.red : Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // حقل الملاحظات
                  TextField(
                    controller: observationController,
                    decoration: InputDecoration(
                      labelText: 'الملاحظات',
                      hintText: 'أدخل ملاحظاتك عن الطالب في هذه المادة...',
                      border: const OutlineInputBorder(),
                      errorText: isExceeded
                          ? 'يجب ألا تتجاوز الملاحظات 40 كلمة'
                          : null,
                    ),
                    maxLines: 5,
                    onChanged: (value) {
                      setState(() {
                        // تحديث عداد الكلمات
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              Consumer<StudentObservationReportProvider>(
                builder: (context, provider, child) {
                  return ElevatedButton(
                    onPressed: (provider.isUpdating || isExceeded)
                        ? null
                        : () => _submitObservation(
                              context,
                              report.id,
                              teacherObservation.teacherId,
                              observationController.text,
                              teacherObservation.subject, // تمرير المادة
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: UnifiedDesignSystem.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: provider.isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('حفظ الملاحظات'),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submitObservation(
    BuildContext context,
    String reportId,
    String teacherId,
    String observations,
    String subject, // المادة المراد تحديث ملاحظاتها
  ) async {
    if (observations.trim().isEmpty) {
      Helpers.showErrorSnackBar(context, 'يرجى إدخال الملاحظات');
      return;
    }

    // التحقق من عدد الكلمات
    final wordCount = _countWords(observations);
    if (wordCount > 40) {
      Helpers.showErrorSnackBar(
        context,
        'الملاحظات تحتوي على $wordCount كلمة. الحد الأقصى هو 40 كلمة',
      );
      return;
    }

    final provider =
        Provider.of<StudentObservationReportProvider>(context, listen: false);

    final success = await provider.updateTeacherObservation(
      reportId: reportId,
      teacherId: teacherId,
      observations: observations.trim(),
      subject: subject, // تمرير المادة
    );

    if (mounted) {
      Navigator.of(context).pop(); // إغلاق الحوار

      if (success) {
        Helpers.showSuccessSnackBar(context, 'تم حفظ الملاحظات بنجاح');
        _loadReports(); // إعادة تحميل القائمة
      } else {
        final errorMessage = provider.errorMessage ?? 'فشل في حفظ الملاحظات';
        Helpers.showErrorSnackBar(context, errorMessage);
      }
    }
  }
}
