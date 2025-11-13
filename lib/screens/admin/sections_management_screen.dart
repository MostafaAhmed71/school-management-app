import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/section_model.dart';
import '../../models/user_model.dart';
import '../../providers/sections_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class SectionsManagementScreen extends StatefulWidget {
  const SectionsManagementScreen({super.key});

  @override
  State<SectionsManagementScreen> createState() =>
      _SectionsManagementScreenState();
}

class _SectionsManagementScreenState extends State<SectionsManagementScreen> {
  @override
  void initState() {
    super.initState();
    _loadSections();
  }

  Future<void> _loadSections() async {
    final sectionsProvider =
        Provider.of<SectionsProvider>(context, listen: false);
    await sectionsProvider.loadSections();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final sectionsProvider = Provider.of<SectionsProvider>(context);
    final currentUser = authProvider.currentUser!;

    // Only principals can access this screen
    if (currentUser.role != UserRole.principal) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('غير مصرح'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('ليس لديك صلاحية للوصول لهذه الصفحة'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الفصول'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showAddSectionDialog,
            icon: const Icon(Icons.add),
            tooltip: 'إضافة فصل جديد',
          ),
          IconButton(
            onPressed: _resetToDefault,
            icon: const Icon(Icons.restore),
            tooltip: 'استعادة الافتراضي',
          ),
        ],
      ),
      body: Column(
        children: [
          // Info Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.blue[700],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إدارة الفصول',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'يمكنك إضافة أو حذف الفصول (أ، ب، ج، د، إلخ) التي ستظهر للمعلمين عند إنشاء الواجبات والخطط',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sections List
          Expanded(
            child: sectionsProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : sectionsProvider.sections.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.class_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا يوجد فصول',
                              style: AppTheme.subHeadingStyle.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'اضغط على + لإضافة فصل جديد',
                              style: AppTheme.bodyStyle.copyWith(
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadSections,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: sectionsProvider.sections.length,
                          itemBuilder: (context, index) {
                            final section = sectionsProvider.sections[index];
                            return _SectionCard(
                              section: section,
                              onToggleActive: () =>
                                  _toggleSectionActive(section),
                              onDelete: () => _deleteSection(section),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showAddSectionDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة فصل جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الفصل',
                hintText: 'مثال: هـ، و، ز',
                border: OutlineInputBorder(),
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'سيتم إضافة هذا الفصل لجميع المراحل التعليمية',
              style: AppTheme.captionStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                await _addSection(name);
                if (mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  Future<void> _addSection(String name) async {
    try {
      final sectionsProvider =
          Provider.of<SectionsProvider>(context, listen: false);

      // Check if section already exists
      final exists = sectionsProvider.sections.any((s) => s.name == name);
      if (exists) {
        Helpers.showErrorSnackBar(context, 'الفصل "$name" موجود بالفعل');
        return;
      }

      final newSection = SectionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await sectionsProvider.addSection(newSection);

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم إضافة الفصل "$name" بنجاح');
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في إضافة الفصل: $e');
      }
    }
  }

  Future<void> _toggleSectionActive(SectionModel section) async {
    try {
      final sectionsProvider =
          Provider.of<SectionsProvider>(context, listen: false);
      await sectionsProvider.toggleSectionActive(section.id);

      if (mounted) {
        Helpers.showSuccessSnackBar(
          context,
          section.isActive ? 'تم إلغاء تفعيل الفصل' : 'تم تفعيل الفصل',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث حالة الفصل: $e');
      }
    }
  }

  Future<void> _deleteSection(SectionModel section) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف الفصل "${section.name}"؟\n\nهذا الإجراء لا يمكن التراجع عنه.'),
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

    if (confirmed == true) {
      try {
        final sectionsProvider =
            Provider.of<SectionsProvider>(context, listen: false);
        await sectionsProvider.deleteSection(section.id);

        if (mounted) {
          Helpers.showSuccessSnackBar(context, 'تم حذف الفصل بنجاح');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف الفصل: $e');
        }
      }
    }
  }

  Future<void> _resetToDefault() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('استعادة الافتراضي'),
        content:
            const Text('هل تريد استعادة الفصول الافتراضية (أ، ب، ج، د)؟\n\n'
                'سيتم حذف جميع الفصول الحالية واستبدالها بالفصول الافتراضية.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('استعادة'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final sectionsProvider =
            Provider.of<SectionsProvider>(context, listen: false);
        await sectionsProvider.resetToDefaultSections();

        if (mounted) {
          Helpers.showSuccessSnackBar(
              context, 'تم استعادة الفصول الافتراضية بنجاح');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(
              context, 'خطأ في استعادة الفصول الافتراضية: $e');
        }
      }
    }
  }
}

// Section Card Widget
class _SectionCard extends StatelessWidget {
  final SectionModel section;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _SectionCard({
    required this.section,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              section.isActive ? AppTheme.primaryColor : Colors.grey,
          child: Text(
            section.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        title: Text(
          'فصل ${section.name}',
          style: AppTheme.subHeadingStyle,
        ),
        subtitle: Text(
          section.isActive ? 'نشط' : 'غير نشط',
          style: TextStyle(
            color: section.isActive ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'toggle_active':
                onToggleActive();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'toggle_active',
              child: Row(
                children: [
                  Icon(
                    section.isActive ? Icons.visibility_off : Icons.visibility,
                    color: section.isActive ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    section.isActive ? 'إلغاء التفعيل' : 'تفعيل',
                    style: TextStyle(
                      color: section.isActive ? Colors.orange : Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('حذف', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
