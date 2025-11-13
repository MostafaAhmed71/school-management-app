import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../providers/subjects_management_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import 'create_subject_screen.dart';
import 'edit_subject_screen.dart';

class SubjectsManagementScreen extends StatefulWidget {
  const SubjectsManagementScreen({super.key});

  @override
  State<SubjectsManagementScreen> createState() =>
      _SubjectsManagementScreenState();
}

class _SubjectsManagementScreenState extends State<SubjectsManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // تحميل البيانات بعد بناء الواجهة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSubjects();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    if (!mounted) return;
    final provider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);
    await provider.loadSubjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المواد الدراسية'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showStatistics,
            icon: const Icon(Icons.analytics),
            tooltip: 'الإحصائيات',
          ),
          IconButton(
            onPressed: () => _navigateToCreateSubject(),
            icon: const Icon(Icons.add),
            tooltip: 'إضافة مادة جديدة',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'المتوسطة', icon: Icon(Icons.school_outlined)),
            Tab(text: 'الثانوية', icon: Icon(Icons.school_rounded)),
          ],
        ),
      ),
      body: Consumer<SubjectsManagementProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'خطأ: ${provider.errorMessage}',
                    style: AppTheme.bodyStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadSubjects,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildSubjectsList(EducationLevel.middle, provider),
              _buildSubjectsList(EducationLevel.high, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSubjectsList(
      EducationLevel level, SubjectsManagementProvider provider) {
    final subjects = provider.getSubjectsByLevel(level);

    if (subjects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'لا توجد مواد في هذه المرحلة',
              style: AppTheme.subHeadingStyle.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _navigateToCreateSubject(level: level),
              icon: const Icon(Icons.add),
              label: const Text('إضافة مادة جديدة'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSubjects,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.getEducationLevelColor(
                    Helpers.getEducationLevelArabic(subject.educationLevel)),
                child: Text(
                  subject.name.isNotEmpty ? subject.name[0] : 'م',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                subject.name,
                style: AppTheme.subHeadingStyle,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Helpers.getEducationLevelArabic(subject.educationLevel),
                    style: AppTheme.captionStyle,
                  ),
                  Text(
                    'الصفوف: ${subject.grades.map((grade) => Helpers.getGradeArabic(grade, subject.educationLevel)).join("، ")}',
                    style: AppTheme.captionStyle,
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Active/Inactive indicator
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: subject.isActive ? Colors.green : Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleSubjectAction(value, subject),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit),
                          title: Text('تعديل'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: ListTile(
                          leading: Icon(subject.isActive
                              ? Icons.visibility_off
                              : Icons.visibility),
                          title: Text(
                              subject.isActive ? 'إلغاء التفعيل' : 'تفعيل'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete, color: Colors.red),
                          title:
                              Text('حذف', style: TextStyle(color: Colors.red)),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleSubjectAction(String action, SubjectModel subject) {
    switch (action) {
      case 'edit':
        _navigateToEditSubject(subject);
        break;
      case 'toggle':
        _toggleSubjectActive(subject);
        break;
      case 'delete':
        _confirmDeleteSubject(subject);
        break;
    }
  }

  void _navigateToCreateSubject({EducationLevel? level}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => CreateSubjectScreen(initialLevel: level),
          ),
        )
        .then((_) => _loadSubjects());
  }

  void _navigateToEditSubject(SubjectModel subject) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => EditSubjectScreen(subject: subject),
          ),
        )
        .then((_) => _loadSubjects());
  }

  Future<void> _toggleSubjectActive(SubjectModel subject) async {
    try {
      final provider =
          Provider.of<SubjectsManagementProvider>(context, listen: false);
      await provider.toggleSubjectActive(subject.id);

      Helpers.showSnackBar(
        context,
        subject.isActive ? 'تم إلغاء تفعيل المادة' : 'تم تفعيل المادة',
      );
    } catch (e) {
      Helpers.showErrorSnackBar(context, 'خطأ: $e');
    }
  }

  void _confirmDeleteSubject(SubjectModel subject) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف مادة "${subject.name}"؟\n\nهذا الإجراء لا يمكن التراجع عنه.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteSubject(subject);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSubject(SubjectModel subject) async {
    try {
      final provider =
          Provider.of<SubjectsManagementProvider>(context, listen: false);
      await provider.deleteSubject(subject.id);

      Helpers.showSnackBar(context, 'تم حذف المادة بنجاح');
    } catch (e) {
      Helpers.showErrorSnackBar(context, 'خطأ في حذف المادة: $e');
    }
  }

  void _showStatistics() {
    final provider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);
    final stats = provider.getSubjectStatistics();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إحصائيات المواد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatRow('إجمالي المواد', '${stats['total']}'),
            _buildStatRow('المواد المفعلة', '${stats['active']}'),
            _buildStatRow('المواد غير المفعلة', '${stats['inactive']}'),
            const Divider(),
            _buildStatRow('المتوسطة', '${stats['middle']}'),
            _buildStatRow('الثانوية', '${stats['high']}'),
          ],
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

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
