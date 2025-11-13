import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/teacher_subject_assignment_model.dart';
import '../../providers/teacher_subject_assignment_provider.dart';
import '../../providers/user_management_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import 'teacher_subject_assignment_form_screen.dart';

class TeacherSubjectAssignmentScreen extends StatefulWidget {
  const TeacherSubjectAssignmentScreen({super.key});

  @override
  State<TeacherSubjectAssignmentScreen> createState() =>
      _TeacherSubjectAssignmentScreenState();
}

class _TeacherSubjectAssignmentScreenState
    extends State<TeacherSubjectAssignmentScreen> {
  @override
  void initState() {
    super.initState();
    // تأخير تحميل البيانات حتى يكون context جاهزاً
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    final assignmentProvider =
        Provider.of<TeacherSubjectAssignmentProvider>(context, listen: false);
    final userProvider =
        Provider.of<UserManagementProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);

    try {
      await Future.wait([
        assignmentProvider.loadAssignments(forceRefresh: forceRefresh),
        userProvider.loadUsers(forceRefresh: forceRefresh),
        subjectProvider.loadSubjects(),
      ]);

      // التحقق من تحميل البيانات
      if (mounted) {
        final teachers = userProvider.users
            .where((user) => user.role == UserRole.teacher && user.isActive)
            .toList();
        if (teachers.isEmpty && userProvider.users.isNotEmpty) {
          // يوجد مستخدمين لكن لا يوجد معلمين نشطين
          Helpers.showSnackBar(context, 'لا يوجد معلمين نشطين في النظام');
        }
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل البيانات: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser?.role != UserRole.principal) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('غير مصرح'),
          backgroundColor: Colors.red,
        ),
        body: const Center(
          child: Text('هذه الصفحة متاحة للمدير فقط'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text('إسناد المواد للمعلمين'),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openAssignmentForm(context, null),
            tooltip: 'إسناد مواد جديدة',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadData(forceRefresh: true),
            tooltip: 'تحديث من السيرفر',
          ),
        ],
      ),
      body: Consumer<TeacherSubjectAssignmentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage!,
                      style: TextStyle(color: Colors.red[700]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'إذا استمرت المشكلة، جرب التحديث من السيرفر مباشرة',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () => _loadData(forceRefresh: false),
                          child: const Text('إعادة المحاولة'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => _loadData(forceRefresh: true),
                          icon: const Icon(Icons.refresh),
                          label: const Text('تحديث من السيرفر'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.assignments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد إسنادات مواد',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اضغط على زر + لإضافة إسناد جديد',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          // تجميع الإسنادات حسب المعلم
          final assignmentsByTeacher =
              <String, List<TeacherSubjectAssignmentModel>>{};
          for (final assignment in provider.assignments) {
            assignmentsByTeacher
                .putIfAbsent(assignment.teacherId, () => [])
                .add(assignment);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: assignmentsByTeacher.length,
            itemBuilder: (context, index) {
              final teacherId = assignmentsByTeacher.keys.elementAt(index);
              final teacherAssignments = assignmentsByTeacher[teacherId]!;
              final firstAssignment = teacherAssignments.first;

              // حساب إجمالي المواد والصفوف والفصول
              final allSubjects = <String>{};
              final allClasses = <String>{};
              for (final assignment in teacherAssignments) {
                allSubjects.addAll(assignment.subjects);
                allClasses.add(assignment.classInfo);
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: UnifiedDesignSystem.primaryColor,
                    radius: 28,
                    child: Text(
                      firstAssignment.teacherName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    firstAssignment.teacherName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${teacherAssignments.length} إسناد • ${allSubjects.length} مادة مختلفة',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: allSubjects.take(5).map((subject) {
                          return Chip(
                            label: Text(
                              subject,
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: UnifiedDesignSystem.primaryColor
                                .withOpacity(0.1),
                            labelStyle: const TextStyle(
                              color: UnifiedDesignSystem.primaryColor,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                          );
                        }).toList()
                          ..addAll(
                            allSubjects.length > 5
                                ? [
                                    Chip(
                                      label: Text(
                                        '+${allSubjects.length - 5}',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      backgroundColor: Colors.grey[200],
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                    ),
                                  ]
                                : [],
                          ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'add') {
                        _openAssignmentForm(context, null);
                      } else if (value == 'view_all') {
                        _showTeacherAssignmentsDialog(context,
                            firstAssignment.teacherName, teacherAssignments);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'add',
                        child: Row(
                          children: [
                            const Icon(Icons.add, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('إضافة إسناد جديد'),
                                  Text(
                                    'لنفس المعلم بصفوف/فصول مختلفة',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'view_all',
                        child: Row(
                          children: [
                            Icon(Icons.list, size: 20),
                            SizedBox(width: 8),
                            Text('عرض جميع الإسنادات'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  children: teacherAssignments.map((assignment) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.class_,
                          size: 20, color: Colors.grey),
                      title: Text(
                        assignment.classInfo,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: assignment.subjects.map((subject) {
                          return Chip(
                            label: Text(
                              subject,
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: UnifiedDesignSystem.primaryColor
                                .withOpacity(0.1),
                            labelStyle: const TextStyle(
                              color: UnifiedDesignSystem.primaryColor,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                          );
                        }).toList(),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _openAssignmentForm(context, assignment);
                          } else if (value == 'delete') {
                            _showDeleteConfirmation(
                                context, assignment, provider);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 18),
                                SizedBox(width: 8),
                                Text('تعديل'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red, size: 18),
                                SizedBox(width: 8),
                                Text('حذف',
                                    style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openAssignmentForm(
      BuildContext context, TeacherSubjectAssignmentModel? assignment) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            TeacherSubjectAssignmentFormScreen(existingAssignment: assignment),
      ),
    );
    // إعادة تحميل البيانات بعد العودة من الشاشة
    _loadData();
  }

  void _showTeacherAssignmentsDialog(
    BuildContext context,
    String teacherName,
    List<TeacherSubjectAssignmentModel> assignments,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.person, color: UnifiedDesignSystem.primaryColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'إسنادات $teacherName',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.class_, size: 20),
                  title: Text(
                    assignment.classInfo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: assignment.subjects.map((subject) {
                        return Chip(
                          label: Text(
                            subject,
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor:
                              UnifiedDesignSystem.primaryColor.withOpacity(0.1),
                          labelStyle: const TextStyle(
                            color: UnifiedDesignSystem.primaryColor,
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              );
            },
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

  void _showDeleteConfirmation(
    BuildContext context,
    TeacherSubjectAssignmentModel assignment,
    TeacherSubjectAssignmentProvider provider,
  ) async {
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
        content: Text(
          'هل أنت متأكد من حذف إسناد المواد للمعلم "${assignment.teacherName}"؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await provider.deleteAssignment(assignment.id);
              if (context.mounted) {
                Navigator.of(context).pop();
                if (success) {
                  Helpers.showSnackBar(context, 'تم حذف الإسناد بنجاح');
                } else {
                  Helpers.showErrorSnackBar(context, 'فشل في حذف الإسناد');
                }
              }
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
}
