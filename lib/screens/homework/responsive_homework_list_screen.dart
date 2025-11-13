import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/homework_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../utils/responsive_breakpoints.dart';
import '../../widgets/responsive/responsive_builder.dart';
import '../../widgets/export_options.dart';
import 'create_homework_screen.dart';
import 'edit_homework_screen.dart';

class ResponsiveHomeworkListScreen extends StatefulWidget {
  const ResponsiveHomeworkListScreen({super.key});

  @override
  State<ResponsiveHomeworkListScreen> createState() =>
      _ResponsiveHomeworkListScreenState();
}

class _ResponsiveHomeworkListScreenState
    extends State<ResponsiveHomeworkListScreen> {
  EducationLevel? _filterLevel;
  int? _filterGrade;
  String? _filterSection;
  DateTime? _filterDate;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadHomeworks();
  }

  Future<void> _loadHomeworks() async {
    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    // Load homeworks based on user role
    if (user.role == UserRole.teacher) {
      homeworkProvider.loadTeacherHomeworks(user.id);
    } else if (user.role == UserRole.deputy) {
      homeworkProvider.loadHomeworksByEducationLevel(user.educationLevel!);
    } else if (user.role == UserRole.principal) {
      homeworkProvider.loadAllHomeworks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, deviceInfo) {
        return Scaffold(
          appBar: _buildAppBar(context, deviceInfo),
          body: ResponsiveLayout(
            child: Column(
              children: [
                _buildFiltersSection(context, deviceInfo),
                Expanded(
                  child: _buildHomeworksList(context, deviceInfo),
                ),
              ],
            ),
          ),
          floatingActionButton: _buildFloatingActionButton(context, deviceInfo),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, DeviceInfo deviceInfo) {
    return AppBar(
      title: const ResponsiveText.title(
        'قائمة الواجبات',
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => _showSearchDialog(context, deviceInfo),
        ),
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () => _showFiltersDialog(context, deviceInfo),
        ),
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'export',
              child: ListTile(
                leading: Icon(Icons.file_download),
                title: Text('تصدير'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'refresh',
              child: ListTile(
                leading: Icon(Icons.refresh),
                title: Text('تحديث'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFiltersSection(BuildContext context, DeviceInfo deviceInfo) {
    if (deviceInfo.type == DeviceType.mobile) {
      return const SizedBox.shrink(); // إخفاء الفلاتر في الموبايل
    }

    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ResponsiveText.large(
            'الفلاتر',
            fontWeight: FontWeight.bold,
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveRow(
            children: [
              Expanded(child: _buildEducationLevelFilter(context, deviceInfo)),
              Expanded(child: _buildGradeFilter(context, deviceInfo)),
              Expanded(child: _buildSectionFilter(context, deviceInfo)),
              Expanded(child: _buildDateFilter(context, deviceInfo)),
            ],
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveRow(
            children: [
              ResponsiveButton(
                text: 'تطبيق الفلاتر',
                onPressed: _applyFilters,
                icon: Icons.filter_alt,
              ),
              ResponsiveButton(
                text: 'مسح الفلاتر',
                onPressed: _clearFilters,
                icon: Icons.clear,
                backgroundColor: Colors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEducationLevelFilter(
      BuildContext context, DeviceInfo deviceInfo) {
    return DropdownButtonFormField<EducationLevel>(
      initialValue: _filterLevel,
      decoration: const InputDecoration(
        labelText: 'المرحلة التعليمية',
        border: OutlineInputBorder(),
      ),
      items: EducationLevel.values.map((level) {
        return DropdownMenuItem(
          value: level,
          child: Text(Helpers.getEducationLevelArabic(level)),
        );
      }).toList(),
      onChanged: (value) => setState(() => _filterLevel = value),
    );
  }

  Widget _buildGradeFilter(BuildContext context, DeviceInfo deviceInfo) {
    return DropdownButtonFormField<int>(
      initialValue: _filterGrade,
      decoration: const InputDecoration(
        labelText: 'الصف',
        border: OutlineInputBorder(),
      ),
      items: List.generate(12, (index) => index + 1).map((grade) {
        return DropdownMenuItem(
          value: grade,
          child: Text('الصف $grade'),
        );
      }).toList(),
      onChanged: (value) => setState(() => _filterGrade = value),
    );
  }

  Widget _buildSectionFilter(BuildContext context, DeviceInfo deviceInfo) {
    return DropdownButtonFormField<String>(
      initialValue: _filterSection,
      decoration: const InputDecoration(
        labelText: 'الشعبة',
        border: OutlineInputBorder(),
      ),
      items: ['أ', 'ب', 'ج', 'د', 'هـ'].map((section) {
        return DropdownMenuItem(
          value: section,
          child: Text(section),
        );
      }).toList(),
      onChanged: (value) => setState(() => _filterSection = value),
    );
  }

  Widget _buildDateFilter(BuildContext context, DeviceInfo deviceInfo) {
    return TextFormField(
      decoration: const InputDecoration(
        labelText: 'التاريخ',
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_today),
      ),
      readOnly: true,
      onTap: () => _selectDate(context),
      controller: TextEditingController(
        text: _filterDate != null ? Helpers.formatDate(_filterDate!) : '',
      ),
    );
  }

  Widget _buildHomeworksList(BuildContext context, DeviceInfo deviceInfo) {
    return Consumer<HomeworkProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final filteredHomeworks = _getFilteredHomeworks(provider.homeworks);

        if (filteredHomeworks.isEmpty) {
          return _buildEmptyState(context, deviceInfo);
        }

        if (deviceInfo.type == DeviceType.mobile) {
          return _buildMobileList(context, deviceInfo, filteredHomeworks);
        } else {
          return _buildDesktopGrid(context, deviceInfo, filteredHomeworks);
        }
      },
    );
  }

  Widget _buildMobileList(BuildContext context, DeviceInfo deviceInfo,
      List<HomeworkModel> homeworks) {
    return ListView.builder(
      padding: ResponsiveBreakpoints.getScreenPadding(context),
      itemCount: homeworks.length,
      itemBuilder: (context, index) {
        final homework = homeworks[index];
        return ResponsiveCard(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor,
              child: Text(
                homework.subject.substring(0, 1),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: ResponsiveText(
              homework.subject,
              fontWeight: FontWeight.bold,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ResponsiveText.small(homework.homeworkText),
                SizedBox(
                    height: ResponsiveBreakpoints.getSpacing(context) * 0.5),
                ResponsiveText.small(
                  '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)} (${homework.sections.join(', ')})',
                  color: Colors.grey[600],
                ),
                ResponsiveText.small(
                  'التاريخ: ${Helpers.formatDate(homework.date)}',
                  color: Colors.grey[600],
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (action) => _handleHomeworkAction(action, homework),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('تعديل'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete),
                    title: Text('حذف'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            onTap: () => _viewHomeworkDetails(homework),
          ),
        );
      },
    );
  }

  Widget _buildDesktopGrid(BuildContext context, DeviceInfo deviceInfo,
      List<HomeworkModel> homeworks) {
    return ResponsiveGrid(
      mobileColumns: 1,
      tabletColumns: 2,
      desktopColumns: 3,
      children: homeworks
          .map((homework) => _buildHomeworkCard(context, deviceInfo, homework))
          .toList(),
    );
  }

  Widget _buildHomeworkCard(
      BuildContext context, DeviceInfo deviceInfo, HomeworkModel homework) {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Text(
                  homework.subject.substring(0, 1),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(width: ResponsiveBreakpoints.getSpacing(context)),
              Expanded(
                child: ResponsiveText(
                  homework.subject,
                  fontWeight: FontWeight.bold,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (action) => _handleHomeworkAction(action, homework),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('تعديل'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete),
                      title: Text('حذف'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveText.small(homework.homeworkText),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveText.small(
            '${Helpers.getEducationLevelArabic(homework.educationLevel)} - الصف ${homework.grade}',
            color: Colors.grey[600],
          ),
          ResponsiveText.small(
            'الشعب: ${homework.sections.join(', ')}',
            color: Colors.grey[600],
          ),
          ResponsiveText.small(
            'التاريخ: ${Helpers.formatDate(homework.date)}',
            color: Colors.grey[600],
          ),

          // Upload time for Principal only
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              final user = authProvider.currentUser;
              if (user?.role == UserRole.principal) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                        height:
                            ResponsiveBreakpoints.getSpacing(context) * 0.5),
                    Row(
                      children: [
                        const Icon(
                          Icons.upload_outlined,
                          size: 12,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        ResponsiveText.small(
                          'رُفع: ${homework.formattedUploadTime}',
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        ResponsiveText.small(
                          '(${homework.detailedUploadTime})',
                          color: AppTheme.primaryColor.withOpacity(0.7),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveButton(
            text: 'عرض التفاصيل',
            onPressed: () => _viewHomeworkDetails(homework),
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, DeviceInfo deviceInfo) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: deviceInfo.type == DeviceType.mobile ? 64 : 96,
            color: Colors.grey[400],
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          ResponsiveText.title(
            'لا توجد واجبات',
            color: Colors.grey[600],
          ),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 0.5),
          ResponsiveText.small(
            'لم يتم العثور على واجبات تطابق المعايير المحددة',
            color: Colors.grey[500],
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget? _buildFloatingActionButton(
      BuildContext context, DeviceInfo deviceInfo) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user?.role != UserRole.teacher) return null;

    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateHomeworkScreen()),
        );
      },
      child: const Icon(Icons.add),
    );
  }

  // Helper methods
  List<HomeworkModel> _getFilteredHomeworks(List<HomeworkModel> homeworks) {
    return homeworks.where((homework) {
      if (_filterLevel != null && homework.educationLevel != _filterLevel) {
        return false;
      }
      if (_filterGrade != null && homework.grade != _filterGrade) return false;
      if (_filterSection != null &&
          !homework.sections.contains(_filterSection)) {
        return false;
      }
      if (_filterDate != null &&
          !Helpers.isSameDay(homework.date, _filterDate!)) {
        return false;
      }
      if (_searchQuery.isNotEmpty &&
          !homework.subject
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) &&
          !homework.homeworkText
              .toLowerCase()
              .contains(_searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  void _applyFilters() {
    setState(() {}); // Trigger rebuild with current filters
  }

  void _clearFilters() {
    setState(() {
      _filterLevel = null;
      _filterGrade = null;
      _filterSection = null;
      _filterDate = null;
      _searchQuery = '';
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _filterDate = date);
    }
  }

  void _showSearchDialog(BuildContext context, DeviceInfo deviceInfo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('البحث'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'ابحث في الواجبات...',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => _searchQuery = value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('بحث'),
          ),
        ],
      ),
    );
  }

  void _showFiltersDialog(BuildContext context, DeviceInfo deviceInfo) {
    // Implementation for mobile filters dialog
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'export':
        _showExportOptions();
        break;
      case 'refresh':
        _loadHomeworks();
        break;
    }
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => const ExportOptions(),
    );
  }

  void _handleHomeworkAction(String action, HomeworkModel homework) {
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditHomeworkScreen(homework: homework),
          ),
        );
        break;
      case 'delete':
        _deleteHomework(homework);
        break;
    }
  }

  Future<void> _deleteHomework(HomeworkModel homework) async {
    final confirmed = await Helpers.showConfirmDialog(
      context,
      'حذف الواجب',
      'هل أنت متأكد من حذف هذا الواجب؟',
    );

    if (confirmed == true && mounted) {
      final provider = Provider.of<HomeworkProvider>(context, listen: false);
      final success = await provider.deleteHomework(homework.id);

      if (mounted) {
        if (success) {
          Helpers.showSuccessSnackBar(context, 'تم حذف الواجب بنجاح');
        } else {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف الواجب');
        }
      }
    }
  }

  void _viewHomeworkDetails(HomeworkModel homework) {
    // Navigate to homework details screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditHomeworkScreen(homework: homework),
      ),
    );
  }
}
