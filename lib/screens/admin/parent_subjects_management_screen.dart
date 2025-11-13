import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../providers/subjects_management_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';

class ParentSubjectsManagementScreen extends StatefulWidget {
  const ParentSubjectsManagementScreen({super.key});

  @override
  State<ParentSubjectsManagementScreen> createState() =>
      _ParentSubjectsManagementScreenState();
}

class _ParentSubjectsManagementScreenState
    extends State<ParentSubjectsManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
        title: const Text('إدارة المواد المتاحة لولي الأمر'),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSubjects,
            tooltip: 'تحديث',
          ),
        ],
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
    final allSubjects = provider.getSubjectsByLevel(level);
    final availableSubjects =
        allSubjects.where((s) => s.isAvailableForParents).toList();
    final unavailableSubjects =
        allSubjects.where((s) => !s.isAvailableForParents).toList();

    if (allSubjects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'لا توجد مواد في هذه المرحلة',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSubjects,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // المواد المتاحة
            if (availableSubjects.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'المواد المتاحة لولي الأمر (${availableSubjects.length})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...availableSubjects
                  .map((subject) => _buildSubjectCard(subject, provider, true)),
              const SizedBox(height: 24),
            ],
            // المواد غير المتاحة
            if (unavailableSubjects.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.cancel, color: Colors.grey, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'المواد غير المتاحة (${unavailableSubjects.length})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...unavailableSubjects.map(
                  (subject) => _buildSubjectCard(subject, provider, false)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectCard(SubjectModel subject,
      SubjectsManagementProvider provider, bool isAvailable) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isAvailable
              ? Colors.green.withOpacity(0.3)
              : Colors.grey.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAvailable
              ? Colors.green.withOpacity(0.2)
              : Colors.grey.withOpacity(0.2),
          child: Icon(
            isAvailable ? Icons.check_circle : Icons.cancel,
            color: isAvailable ? Colors.green : Colors.grey,
          ),
        ),
        title: Text(
          subject.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isAvailable ? Colors.green[900] : Colors.grey[800],
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'المرحلة: ${subject.educationLevelArabic}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            Text(
              'الصفوف: ${subject.grades.join(", ")}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isAvailable ? Colors.green[50] : Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isAvailable ? 'متاحة لولي الأمر' : 'غير متاحة لولي الأمر',
                style: TextStyle(
                  fontSize: 11,
                  color: isAvailable ? Colors.green[700] : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        trailing: Switch(
          value: isAvailable,
          onChanged: (value) => _toggleAvailability(subject, value, provider),
          activeThumbColor: Colors.green,
        ),
      ),
    );
  }

  Future<void> _toggleAvailability(SubjectModel subject, bool value,
      SubjectsManagementProvider provider) async {
    try {
      // تحديث المادة في Firestore
      await provider.updateSubject(
        subject.copyWith(
          isAvailableForParents: value,
          updatedAt: DateTime.now(),
        ),
      );

      if (mounted) {
        Helpers.showSnackBar(
          context,
          value
              ? 'تم تفعيل المادة لولي الأمر'
              : 'تم إلغاء تفعيل المادة لولي الأمر',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث المادة: $e');
      }
    }
  }
}
