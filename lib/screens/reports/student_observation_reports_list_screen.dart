import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/student_observation_report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/student_observation_report_model.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../services/student_observation_export_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/app_logger.dart';
import 'create_student_observation_report_screen.dart';
import 'student_observation_report_detail_screen.dart';
import '../../providers/parent_observation_request_provider.dart';
import '../../models/parent_observation_request_model.dart';
import '../../services/parent_observation_request_service.dart';
import '../../widgets/assign_teachers_dialog.dart';

class StudentObservationReportsListScreen extends StatefulWidget {
  const StudentObservationReportsListScreen({super.key});

  @override
  State<StudentObservationReportsListScreen> createState() =>
      _StudentObservationReportsListScreenState();
}

class _StudentObservationReportsListScreenState
    extends State<StudentObservationReportsListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
    final parentRequestProvider =
        Provider.of<ParentObservationRequestProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      reportProvider.loadReportsForPrincipal(authProvider.currentUser!.id);
      parentRequestProvider.loadAllRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'تقارير ملاحظات الطلاب',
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
              text: 'قيد الانتظار',
            ),
            Tab(
              icon: Icon(Icons.assignment_turned_in),
              text: 'مكتملة',
            ),
            Tab(
              icon: Icon(Icons.people),
              text: 'طلبات أولياء الأمور',
            ),
          ],
        ),
      ),
      body: Consumer2<StudentObservationReportProvider,
          ParentObservationRequestProvider>(
        builder: (context, reportProvider, parentRequestProvider, child) {
          if (reportProvider.isLoading || parentRequestProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPendingReportsTab(reportProvider),
              _buildCompletedReportsTab(reportProvider),
              _buildParentRequestsTab(parentRequestProvider),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "create_observation_report_fab",
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  const CreateStudentObservationReportScreen(),
            ),
          );
        },
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('تقرير جديد'),
      ),
    );
  }

  Widget _buildPendingReportsTab(StudentObservationReportProvider provider) {
    final pendingReports = provider.pendingReportsOnly;

    if (pendingReports.isEmpty) {
      return _buildEmptyState(
        icon: Icons.pending_actions,
        title: 'لا توجد تقارير معلقة',
        subtitle: 'جميع التقارير مكتملة أو لم يتم إنشاء أي تقارير بعد',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadReports(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pendingReports.length,
        itemBuilder: (context, index) {
          final report = pendingReports[index];
          return _buildReportCard(context, report, isPending: true);
        },
      ),
    );
  }

  Widget _buildCompletedReportsTab(StudentObservationReportProvider provider) {
    final completedReports = provider.completedReports;

    if (completedReports.isEmpty) {
      return _buildEmptyState(
        icon: Icons.assignment_turned_in,
        title: 'لا توجد تقارير مكتملة',
        subtitle: 'لم يتم إكمال أي تقارير بعد',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadReports(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: completedReports.length,
        itemBuilder: (context, index) {
          final report = completedReports[index];
          return _buildReportCard(context, report, isPending: false);
        },
      ),
    );
  }

  Widget _buildParentRequestsTab(ParentObservationRequestProvider provider) {
    // عرض الطلبات الجديدة والمعالجة معاً
    final pendingRequests = provider.pendingRequests;
    final inProgressRequests = provider.inProgressRequests;
    final allRequests = [...pendingRequests, ...inProgressRequests];

    // تسجيل تشخيصي
    print('🔍 [DEBUG] _buildParentRequestsTab:');
    print('  - pendingRequests: ${pendingRequests.length}');
    print('  - inProgressRequests: ${inProgressRequests.length}');
    print('  - allRequests: ${allRequests.length}');
    print('  - isLoading: ${provider.isLoading}');
    print('  - error: ${provider.error}');

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return RefreshIndicator(
        onRefresh: () async => _loadReports(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  'حدث خطأ في تحميل الطلبات',
                  style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                ),
                const SizedBox(height: 8),
                Text(
                  provider.error ?? 'خطأ غير معروف',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _loadReports(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (allRequests.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => _loadReports(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: _buildEmptyState(
            icon: Icons.people,
            title: 'لا توجد طلبات من أولياء الأمور',
            subtitle: 'جميع الطلبات مكتملة أو لم يتم إنشاء أي طلبات بعد',
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        print('🔄 [DEBUG] Pull to refresh triggered');
        _loadReports();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allRequests.length + 1, // +1 للعنوان التوضيحي
        itemBuilder: (context, index) {
          // عرض عنوان توضيحي في البداية
          if (index == 0) {
            return Container(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: UnifiedDesignSystem.primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'إجمالي الطلبات: ${allRequests.length} (جديدة: ${pendingRequests.length}، معالجة: ${inProgressRequests.length})',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final request = allRequests[index - 1];
          print(
              '📋 [DEBUG] Building card for request: ${request.id} - Status: ${request.status}');
          return _buildParentRequestCard(request);
        },
      ),
    );
  }

  Widget _buildParentRequestCard(ParentObservationRequestModel request) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _processParentRequest(request);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس البطاقة
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.people,
                      color: Colors.blue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.parentName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'طلب ملاحظات طالب',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      request.statusArabic,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // شريط تتبع حالة الطلب
              _buildRequestProgressBar(request),

              const SizedBox(height: 16),

              // معلومات الطلب
              _buildInfoRow(Icons.calendar_today, 'تاريخ الطلب',
                  request.formattedCreatedDate),
              const SizedBox(height: 8),
              _buildInfoRow(
                  Icons.school, 'عدد الطلاب', '${request.totalStudentsCount}'),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.phone, 'رقم الواتساب', request.parentPhone),

              const SizedBox(height: 16),

              // المواد
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: request.students
                    .expand((student) => student.requestedSubjects)
                    .toSet() // Remove duplicates
                    .take(3)
                    .map(
                      (subject) => Chip(
                        label: Text(
                          subject,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor:
                            UnifiedDesignSystem.primaryColor.withOpacity(0.1),
                        labelStyle: const TextStyle(
                            color: UnifiedDesignSystem.primaryColor),
                      ),
                    )
                    .toList()
                  ..addAll(request.students
                              .expand((student) => student.requestedSubjects)
                              .toSet() // Remove duplicates
                              .length >
                          3
                      ? [
                          Chip(
                            label: Text(
                              '+${request.students.expand((student) => student.requestedSubjects).toSet().length - 3}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: Colors.grey[200],
                            labelStyle: TextStyle(color: Colors.grey[700]),
                          ),
                        ]
                      : []),
              ),

              const SizedBox(height: 12),

              // أزرار العمل
              if (request.status == RequestStatus.pending)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _viewParentRequestDetails(request);
                        },
                        icon: const Icon(Icons.visibility),
                        label: const Text('عرض التفاصيل'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: UnifiedDesignSystem.primaryColor,
                          side: const BorderSide(
                              color: UnifiedDesignSystem.primaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _processParentRequest(request),
                        icon: const Icon(Icons.check),
                        label: const Text('معالجة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UnifiedDesignSystem.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                )
              else if (request.status == RequestStatus.inProgress)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _viewParentRequestDetails(request);
                        },
                        icon: const Icon(Icons.visibility),
                        label: const Text('عرض التفاصيل'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: UnifiedDesignSystem.primaryColor,
                          side: const BorderSide(
                              color: UnifiedDesignSystem.primaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _editParentRequest(request),
                        icon: const Icon(Icons.edit),
                        label: const Text('تعديل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                )
              else
                OutlinedButton.icon(
                  onPressed: () {
                    _viewParentRequestDetails(request);
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('عرض التفاصيل'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: UnifiedDesignSystem.primaryColor,
                    side: const BorderSide(
                        color: UnifiedDesignSystem.primaryColor),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة المعالجة - تحول الطلب إلى تقرير ملاحظات
  Future<void> _processParentRequest(
      ParentObservationRequestModel request) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final studentReportProvider =
          Provider.of<StudentObservationReportProvider>(context, listen: false);
      final parentRequestProvider =
          Provider.of<ParentObservationRequestProvider>(context, listen: false);

      if (authProvider.currentUser == null) {
        Helpers.showErrorSnackBar(context, 'يجب تسجيل الدخول أولاً');
        return;
      }

      // Ask admin to choose teachers per subject for each student
      final result = await AssignTeachersDialog.show(context, request);

      // If admin cancelled the dialog, do nothing
      if (result == null) return;

      // استخراج البيانات من النتيجة
      final rawSelections =
          (result['selections'] as Map<dynamic, dynamic>? ?? {});
      final selections = rawSelections.map((key, value) => MapEntry(key as int,
          Map<String, String>.from(value as Map<dynamic, dynamic>)));
      final modifiedStudents =
          (result['modifiedStudents'] as List<dynamic>? ?? [])
              .cast<StudentRequestInfo>();

      // تحديث بيانات الطلاب في الطلب إذا تم تعديلها
      final parentRequestService = ParentObservationRequestService.instance;
      final hasChanges = modifiedStudents.asMap().entries.any((entry) {
        final index = entry.key;
        final modified = entry.value;
        final original = request.students[index];
        return modified.educationLevel != original.educationLevel ||
            modified.grade != original.grade ||
            modified.section != original.section;
      });

      if (hasChanges) {
        // عرض مؤشر التحميل
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('جاري تحديث بيانات الطلب...'),
              ],
            ),
          ),
        );

        // تحديث بيانات الطلاب في Firestore
        final updateSuccess = await parentRequestService.updateStudentInfo(
          requestId: request.id,
          updatedStudents: modifiedStudents,
        );

        // إخفاء مؤشر التحميل
        if (mounted) Navigator.of(context).pop();

        if (!updateSuccess) {
          if (mounted) {
            Helpers.showErrorSnackBar(context,
                'فشل في تحديث بيانات الطلب. سيتم المتابعة بالبيانات الأصلية.');
          }
        } else {
          if (mounted) {
            Helpers.showSnackBar(context, 'تم تحديث بيانات الطلب بنجاح');
          }
        }
      }

      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري إنشاء التقارير...'),
            ],
          ),
        ),
      );

      // إنشاء تقرير ملاحظات لكل طالب في الطلب حسب اختيار المدير
      // استخدام البيانات المعدلة بدلاً من البيانات الأصلية
      bool allReportsCreated = true;

      for (int i = 0; i < modifiedStudents.length; i++) {
        final student = modifiedStudents[i];
        final selectionMap = selections[i] ?? {};

        // Check if admin assigned a teacher for every subject
        final allAssigned = student.requestedSubjects
            .every((s) => (selectionMap[s] ?? '').isNotEmpty);

        if (allAssigned) {
          // Build mapping teacherId -> subjects
          final Map<String, List<String>> subjectsByTeacher = {};
          for (final subject in student.requestedSubjects) {
            final teacherId = selectionMap[subject] ?? '';
            if (teacherId.isEmpty) continue;
            subjectsByTeacher.putIfAbsent(teacherId, () => []).add(subject);
          }

          final selectedTeacherIds = subjectsByTeacher.keys.toList();

          if (selectedTeacherIds.isEmpty) {
            // Fallback to subject-based creation if no teacher selected
            final success = await studentReportProvider.createReport(
              studentName: student.studentName,
              requestedBy: authProvider.currentUser!.id,
              requestedByName: authProvider.currentUser!.name,
              subjects: student.requestedSubjects,
              educationLevel: student.educationLevel,
              grade: student.grade,
              section: student.section,
              parentPhone: request.parentPhone,
              parentName: request.parentName,
            );

            if (!success) allReportsCreated = false;
            continue;
          }

          final success = await studentReportProvider.createReportByTeachers(
            studentName: student.studentName,
            requestedBy: authProvider.currentUser!.id,
            requestedByName: authProvider.currentUser!.name,
            selectedTeacherIds: selectedTeacherIds,
            selectedSubjectsByTeacher: subjectsByTeacher,
            grade: student.grade,
            section: student.section,
            educationLevel: student.educationLevel,
            parentPhone: request.parentPhone,
            parentName: request.parentName,
          );

          if (!success) allReportsCreated = false;
        } else {
          // Not all subjects assigned -> fallback to subject-based creation
          final success = await studentReportProvider.createReport(
            studentName: student.studentName,
            requestedBy: authProvider.currentUser!.id,
            requestedByName: authProvider.currentUser!.name,
            subjects: student.requestedSubjects,
            educationLevel: student.educationLevel,
            grade: student.grade,
            section: student.section,
            parentPhone: request.parentPhone,
            parentName: request.parentName,
          );

          if (!success) allReportsCreated = false;
        }
      }

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (allReportsCreated && mounted) {
        // تحديث حالة الطلب إلى inProgress
        await parentRequestProvider.updateRequestStatus(
          requestId: request.id,
          status: RequestStatus.inProgress,
          processedBy: authProvider.currentUser!.id,
          processedByName: authProvider.currentUser!.name,
        );

        Helpers.showSnackBar(context, 'تم معالجة الطلب وإنشاء التقارير بنجاح');

        // إعادة تحميل الطلبات
        _loadReports();
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'حدث خطأ في إنشاء بعض التقارير');
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        Helpers.showErrorSnackBar(context, 'حدث خطأ أثناء معالجة الطلب: $e');
      }
    }
  }

  // عرض تفاصيل الطلب
  void _viewParentRequestDetails(ParentObservationRequestModel request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفاصيل الطلب'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('اسم ولي الأمر: ${request.parentName}'),
              const SizedBox(height: 8),
              Text('رقم الواتساب: ${request.parentPhone}'),
              const SizedBox(height: 8),
              Text('تاريخ الطلب: ${request.formattedCreatedDate}'),
              const SizedBox(height: 16),
              const Text(
                'الطلاب:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...request.students.map((student) {
                final sectionLabel = student.section.trim().isEmpty
                    ? 'غير محدد'
                    : student.section;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الطالب: ${student.studentName}'),
                        Text('المرحلة: ${student.educationLevelArabic}'),
                        Text('الصف: ${student.grade}'),
                        Text('الفصل: $sectionLabel'),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          children: student.requestedSubjects
                              .map((subject) => Chip(
                                    label: Text(subject,
                                        style: const TextStyle(fontSize: 10)),
                                    padding: const EdgeInsets.all(0),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  // تعديل طلب ولي الأمر (للتعديل بعد المعالجة)
  Future<void> _editParentRequest(ParentObservationRequestModel request) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (authProvider.currentUser == null) {
        Helpers.showErrorSnackBar(context, 'يجب تسجيل الدخول أولاً');
        return;
      }

      // عرض حوار تعيين المعلمين مع إمكانية تعديل بيانات الطلاب
      final result = await AssignTeachersDialog.show(context, request);

      // إذا ألغى المدير الحوار، لا نفعل شيئاً
      if (result == null) return;

      // عرض مؤشر التحميل
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // استخراج البيانات من النتيجة
      final rawSelections =
          (result['selections'] as Map<dynamic, dynamic>? ?? {});
      final selections = rawSelections.map((key, value) => MapEntry(key as int,
          Map<String, String>.from(value as Map<dynamic, dynamic>)));
      final modifiedStudents =
          (result['modifiedStudents'] as List<dynamic>? ?? [])
              .map((e) => StudentRequestInfo.fromMap(
                  Map<String, dynamic>.from(e as Map<dynamic, dynamic>)))
              .toList();

      // التحقق من وجود تغييرات في بيانات الطلاب
      bool hasChanges = false;
      for (int i = 0;
          i < modifiedStudents.length && i < request.students.length;
          i++) {
        final original = request.students[i];
        final modified = modifiedStudents[i];
        if (original.educationLevel != modified.educationLevel ||
            original.grade != modified.grade ||
            original.section != modified.section) {
          hasChanges = true;
          break;
        }
      }

      // تحديث بيانات الطلاب في الطلب إذا كانت هناك تغييرات
      if (hasChanges) {
        final updateSuccess =
            await ParentObservationRequestService.instance.updateStudentInfo(
          requestId: request.id,
          updatedStudents: modifiedStudents,
        );

        if (!updateSuccess) {
          if (mounted) {
            Navigator.of(context).pop(); // إغلاق مؤشر التحميل
            Helpers.showErrorSnackBar(
                context, 'فشل في تحديث بيانات الطلاب في الطلب');
          }
          return;
        }
      }

      // تحديث التقارير المرتبطة إذا كان هناك تقرير مرتبط
      if (request.linkedReportId != null &&
          request.linkedReportId!.isNotEmpty) {
        try {
          // جلب التقرير المرتبط
          final reportDoc = await FirebaseService.instance.firestore
              .collection('student_observation_reports')
              .doc(request.linkedReportId!)
              .get();

          if (reportDoc.exists) {
            final reportData = reportDoc.data() as Map<String, dynamic>;

            // البحث عن الطالب المطابق في الطلب
            final matchingStudentIndex = modifiedStudents.indexWhere(
              (s) => s.studentName == reportData['studentName'],
            );

            if (matchingStudentIndex >= 0) {
              final student = modifiedStudents[matchingStudentIndex];
              final studentSelections = selections[matchingStudentIndex] ?? {};

              // تحديث معلومات الطالب في التقرير
              final updateData = <String, dynamic>{
                'educationLevel':
                    student.educationLevel.toString().split('.').last,
                'grade': student.grade,
                'section': student.section,
                'updatedAt': Timestamp.now(),
              };

              // إذا كانت هناك تعيينات معلمين جديدة، نحتاج إلى تحديث teacherObservations
              if (studentSelections.isNotEmpty) {
                try {
                  // جلب التقرير ككائن
                  final report =
                      StudentObservationReportModel.fromFirestore(reportDoc);

                  // جلب معلومات المعلمين من قاعدة البيانات
                  final usersCollection =
                      FirebaseService.instance.usersCollection;
                  final updatedObservations = <TeacherObservation>[];

                  for (final entry in studentSelections.entries) {
                    final subject = entry.key;
                    final teacherId = entry.value;

                    // البحث عن ملاحظة موجودة لهذا المعلم والمادة
                    TeacherObservation? existingObs;
                    try {
                      existingObs = report.teacherObservations.firstWhere(
                        (obs) =>
                            obs.teacherId == teacherId &&
                            obs.subject == subject,
                      );
                    } catch (e) {
                      // لا توجد ملاحظة موجودة، سننشئ واحدة جديدة
                    }

                    if (existingObs != null) {
                      // استخدام الملاحظة الموجودة
                      updatedObservations.add(existingObs);
                    } else {
                      // إنشاء ملاحظة جديدة - جلب اسم المعلم
                      String teacherName = '';
                      try {
                        final teacherDoc =
                            await usersCollection.doc(teacherId).get();
                        if (teacherDoc.exists) {
                          final teacherData =
                              teacherDoc.data() as Map<String, dynamic>?;
                          teacherName = teacherData?['name'] ?? '';
                        }
                      } catch (e) {
                        AppLogger.error('خطأ في جلب اسم المعلم: $teacherId',
                            error: e);
                      }

                      updatedObservations.add(TeacherObservation(
                        teacherId: teacherId,
                        teacherName: teacherName,
                        subject: subject,
                        observations: null,
                        submittedAt: null,
                      ));
                    }
                  }

                  updateData['teacherObservations'] =
                      updatedObservations.map((obs) => obs.toMap()).toList();
                } catch (e) {
                  AppLogger.error('خطأ في تحديث teacherObservations', error: e);
                  // نستمر في التحديث حتى لو فشل تحديث teacherObservations
                }
              }

              // تحديث التقرير
              await FirebaseService.instance.firestore
                  .collection('student_observation_reports')
                  .doc(request.linkedReportId!)
                  .update(updateData);
            } else {
              AppLogger.warning(
                  'لم يتم العثور على طالب مطابق في الطلب للتقرير المرتبط');
            }
          } else {
            AppLogger.warning(
                'التقرير المرتبط غير موجود: ${request.linkedReportId}');
          }
        } catch (e) {
          AppLogger.error('خطأ في تحديث التقرير المرتبط', error: e);
          // لا نوقف العملية، فقط نسجل الخطأ
        }
      }

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        Helpers.showSnackBar(
            context, 'تم تحديث الطلب والتقارير المرتبطة بنجاح');

        // إعادة تحميل الطلبات
        _loadReports();
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        Helpers.showErrorSnackBar(context, 'حدث خطأ أثناء تعديل الطلب: $e');
      }
    }
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context,
    StudentObservationReportModel report, {
    required bool isPending,
  }) {
    final statusColor = isPending ? Colors.orange : Colors.green;
    final statusIcon =
        isPending ? Icons.pending_actions : Icons.assignment_turned_in;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => StudentObservationReportDetailScreen(
                reportId: report.id,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس البطاقة
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      statusIcon,
                      color: statusColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.studentName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'تقرير ملاحظات الطالب',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      report.statusArabic,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // معلومات التقرير
              _buildInfoRow(Icons.calendar_today, 'تاريخ الإنشاء',
                  report.formattedCreatedDate),
              const SizedBox(height: 8),
              // Parent info (if available)
              if (report.parentName != null && report.parentName!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ولي الأمر: ${report.parentName}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (report.parentPhone != null && report.parentPhone!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'واتساب: ${report.parentPhone}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              _buildInfoRow(
                  Icons.subject, 'عدد المواد', '${report.subjects.length}'),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.people, 'عدد المعلمين',
                  '${report.totalObservationsCount}'),

              if (isPending) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.hourglass_empty,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'التقدم: ',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            '${report.completedObservationsCount}/${report.totalObservationsCount}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: report.completionPercentage,
                              backgroundColor: Colors.grey[300],
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(statusColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              // المواد
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: report.subjects
                    .take(3)
                    .map(
                      (subject) => Chip(
                        label: Text(
                          subject,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor:
                            UnifiedDesignSystem.primaryColor.withOpacity(0.1),
                        labelStyle: const TextStyle(
                            color: UnifiedDesignSystem.primaryColor),
                      ),
                    )
                    .toList()
                  ..addAll(report.subjects.length > 3
                      ? [
                          Chip(
                            label: Text(
                              '+${report.subjects.length - 3}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: Colors.grey[200],
                            labelStyle: TextStyle(color: Colors.grey[700]),
                          ),
                        ]
                      : []),
              ),

              const SizedBox(height: 12),

              // أزرار العمل
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                StudentObservationReportDetailScreen(
                              reportId: report.id,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.visibility),
                      label: const Text('عرض'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: UnifiedDesignSystem.primaryColor,
                        side: const BorderSide(
                            color: UnifiedDesignSystem.primaryColor),
                      ),
                    ),
                  ),
                  if (!isPending) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _exportReport(report),
                        icon: const Icon(Icons.download),
                        label: const Text('تصدير'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UnifiedDesignSystem.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  // زر القائمة المنسدلة للمزيد من الخيارات
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _showDeleteConfirmationDialog(report);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('حذف التقرير',
                                style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestProgressBar(ParentObservationRequestModel request) {
    // تحديد المرحلة الحالية
    int currentStep = 0;

    if (request.status == RequestStatus.completed) {
      currentStep = 2; // مكتمل
    } else if (request.status == RequestStatus.inProgress) {
      if (request.linkedReportId != null &&
          request.linkedReportId!.isNotEmpty) {
        currentStep = 1; // انتظار الرد
      } else {
        currentStep = 0; // تم المعالجة
      }
    } else {
      currentStep = -1; // لم يتم المعالجة بعد
    }

    // إذا كان الطلب لم يتم معالجته بعد، لا نعرض شريط التقدم
    if (currentStep == -1) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'حالة الطلب',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // المرحلة 1: تم المعالجة
              Expanded(
                child: _buildProgressStep(
                  step: 0,
                  label: 'تم المعالجة',
                  icon: Icons.check_circle,
                  isActive: currentStep >= 0,
                  isCompleted: currentStep > 0,
                ),
              ),
              // الخط الفاصل
              Container(
                height: 2,
                width: 20,
                color: currentStep > 0
                    ? UnifiedDesignSystem.primaryColor
                    : Colors.grey[300],
              ),
              // المرحلة 2: انتظار الرد
              Expanded(
                child: _buildProgressStep(
                  step: 1,
                  label: 'انتظار الرد',
                  icon: Icons.hourglass_empty,
                  isActive: currentStep >= 1,
                  isCompleted: currentStep > 1,
                ),
              ),
              // الخط الفاصل
              Container(
                height: 2,
                width: 20,
                color: currentStep > 1
                    ? UnifiedDesignSystem.primaryColor
                    : Colors.grey[300],
              ),
              // المرحلة 3: مكتمل
              Expanded(
                child: _buildProgressStep(
                  step: 2,
                  label: 'مكتمل',
                  icon: Icons.done_all,
                  isActive: currentStep >= 2,
                  isCompleted: currentStep >= 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStep({
    required int step,
    required String label,
    required IconData icon,
    required bool isActive,
    required bool isCompleted,
  }) {
    final color = isCompleted
        ? UnifiedDesignSystem.primaryColor
        : isActive
            ? UnifiedDesignSystem.primaryColor.withOpacity(0.6)
            : Colors.grey[400]!;

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isCompleted || isActive
                ? color.withOpacity(0.1)
                : Colors.grey[100]!,
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _exportReport(StudentObservationReportModel report) async {
    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        // تصدير التقرير
        await StudentObservationExportService
            .exportStudentObservationReportProfessionally(report);

        // إخفاء مؤشر التحميل
        if (mounted) Navigator.of(context).pop();

        if (mounted) {
          Helpers.showSnackBar(context, 'تم تصدير التقرير بنجاح');
        }
      } catch (e) {
        // إخفاء مؤشر التحميل
        if (mounted) Navigator.of(context).pop();

        if (mounted) {
          Helpers.showSnackBar(context, 'فشل في تصدير التقرير: $e');
        }
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) {
        Navigator.of(context).pop();
        Helpers.showSnackBar(context, 'حدث خطأ أثناء التصدير: $e');
      }
    }
  }

  /// عرض مربع حوار تأكيد الحذف
  void _showDeleteConfirmationDialog(StudentObservationReportModel report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('تأكيد الحذف'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('هل أنت متأكد من حذف هذا التقرير؟'),
            const SizedBox(height: 8),
            Text(
              'الطالب: ${report.studentName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'تاريخ الإنشاء: ${report.formattedCreatedDate}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تحذير: لا يمكن التراجع عن هذا الإجراء',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteReport(report);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  /// حذف التقرير
  void _deleteReport(StudentObservationReportModel report) async {
    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري حذف التقرير...'),
            ],
          ),
        ),
      );

      // حذف التقرير
      final provider = Provider.of<StudentObservationReportProvider>(
        context,
        listen: false,
      );
      final success = await provider.deleteReport(report.id);

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        if (success) {
          Helpers.showSnackBar(context, 'تم حذف التقرير بنجاح');
          // إعادة تحميل التقارير
          _loadReports();
        } else {
          Helpers.showErrorSnackBar(context, 'فشل في حذف التقرير');
        }
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) {
        Navigator.of(context).pop();
        Helpers.showErrorSnackBar(context, 'حدث خطأ أثناء حذف التقرير: $e');
      }
    }
  }
}
