import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/homework_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../widgets/export_options.dart';
import '../../widgets/homework_detail_dialog.dart';
import '../../widgets/custom_app_bar.dart';
import 'create_homework_screen.dart';
import 'edit_homework_screen.dart';

class HomeworkListScreen extends StatefulWidget {
  const HomeworkListScreen({super.key});

  @override
  State<HomeworkListScreen> createState() => _HomeworkListScreenState();
}

class _HomeworkListScreenState extends State<HomeworkListScreen> {
  EducationLevel? _filterLevel;
  int? _filterGrade;
  String? _filterSection;
  DateTime? _filterDate;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure context is ready and check if data needs loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeworkProvider =
          Provider.of<HomeworkProvider>(context, listen: false);

      // Only load if not already loading and no data exists
      if (!homeworkProvider.isLoading && homeworkProvider.homeworks.isEmpty) {
        _loadHomeworks();
      }
    });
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
      homeworkProvider.loadHomeworksByEducationLevel(
        user.educationLevel!,
        currentUser: user,
      );
    } else if (user.role == UserRole.principal) {
      homeworkProvider.loadAllHomeworks(currentUser: user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final homeworkProvider = Provider.of<HomeworkProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    List<HomeworkModel> filteredHomeworks = homeworkProvider.homeworks;

    // Apply user role filtering (only for deputy, teacher filtering is handled in loadTeacherHomeworks)
    if (user.role == UserRole.deputy) {
      filteredHomeworks = filteredHomeworks
          .where((h) => h.educationLevel == user.educationLevel)
          .toList();
    }

    // Apply filters
    filteredHomeworks = homeworkProvider.filterHomeworks(
      homeworks: filteredHomeworks,
      level: _filterLevel,
      grade: _filterGrade,
      section: _filterSection,
      date: _filterDate,
      searchQuery: _searchQuery,
    );

    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: CustomAppBar(
        title: 'قائمة الواجبات',
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          AppBarIconButton(
            icon: Icons.filter_list,
            onPressed: _showFilters,
            tooltip: 'تصفية',
          ),
          if (user.role != UserRole.teacher)
            AppBarIconButton(
              icon: Icons.download,
              onPressed: _showExportOptions,
              tooltip: 'تصدير',
            ),
        ],
      ),
      body: Column(
        children: [
          // Modern Search Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            color: Colors.white,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'البحث في الواجبات...',
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: UnifiedDesignSystem.backgroundColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Filters Summary - Modern Design
          if (_hasActiveFilters())
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color:
                      UnifiedDesignSystem.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list,
                    size: 18,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getFiltersText(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: UnifiedDesignSystem.primaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _clearFilters,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'مسح',
                      style: TextStyle(
                        color: UnifiedDesignSystem.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Modern Homeworks List
          Expanded(
            child: homeworkProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredHomeworks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: UnifiedDesignSystem.primaryColor
                                    .withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.assignment_outlined,
                                size: 48,
                                color: UnifiedDesignSystem.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'لا توجد واجبات',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'لم يتم العثور على واجبات تطابق المعايير المحددة',
                              style: TextStyle(
                                fontSize: 14,
                                color: UnifiedDesignSystem.textSecondary,
                                fontFamily: 'Cairo',
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadHomeworks,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: filteredHomeworks.length,
                          itemBuilder: (context, index) {
                            final homework = filteredHomeworks[index];
                            return _ModernHomeworkItem(
                              homework: homework,
                              canEdit: user.role == UserRole.teacher &&
                                  homework.teacherId == user.id &&
                                  Helpers.isSameDay(
                                      homework.date, DateTime.now()),
                              onEdit: () => _editHomework(homework),
                              onDelete: () => _deleteHomework(homework),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: user.role == UserRole.teacher
          ? FloatingActionButton.extended(
              heroTag: "homework_fab",
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateHomeworkScreen(),
                  ),
                );
              },
              backgroundColor: UnifiedDesignSystem.primaryColor,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'إضافة واجب',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _FiltersSheet(
        currentLevel: _filterLevel,
        currentGrade: _filterGrade,
        currentSection: _filterSection,
        currentDate: _filterDate,
        onApply: (level, grade, section, date) {
          setState(() {
            _filterLevel = level;
            _filterGrade = grade;
            _filterSection = section;
            _filterDate = date;
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const ExportOptions(),
    );
  }

  void _editHomework(HomeworkModel homework) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditHomeworkScreen(homework: homework),
      ),
    );
  }

  Future<void> _deleteHomework(HomeworkModel homework) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا الواجب؟'),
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

    if (confirmed == true && mounted) {
      try {
        final homeworkProvider =
            Provider.of<HomeworkProvider>(context, listen: false);
        await homeworkProvider.deleteHomework(homework.id);
        if (mounted) {
          Helpers.showSuccessSnackBar(context, 'تم حذف الواجب بنجاح');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف الواجب: $e');
        }
      }
    }
  }

  bool _hasActiveFilters() {
    return _filterLevel != null ||
        _filterGrade != null ||
        _filterSection != null ||
        _filterDate != null;
  }

  String _getFiltersText() {
    final filters = <String>[];
    if (_filterLevel != null) {
      filters.add(Helpers.getEducationLevelArabic(_filterLevel!));
    }
    if (_filterGrade != null) {
      filters.add('الصف $_filterGrade');
    }
    if (_filterSection != null) {
      filters.add('فصل $_filterSection');
    }
    if (_filterDate != null) {
      filters.add(Helpers.formatDate(_filterDate!));
    }
    return filters.join(' • ');
  }

  void _clearFilters() {
    setState(() {
      _filterLevel = null;
      _filterGrade = null;
      _filterSection = null;
      _filterDate = null;
    });
  }
}

class _ModernHomeworkItem extends StatelessWidget {
  final HomeworkModel homework;
  final bool canEdit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ModernHomeworkItem({
    required this.homework,
    required this.canEdit,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            HomeworkDetailDialog.show(context, homework);
          });
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: UnifiedDesignSystem.dividerColor,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          homework.subject,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            color: UnifiedDesignSystem.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.class_outlined,
                              size: 16,
                              color: UnifiedDesignSystem.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)} ${homework.sectionsText}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: UnifiedDesignSystem.textSecondary,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (canEdit) ...[
                    IconButton(
                      onPressed: onEdit,
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: UnifiedDesignSystem.primaryColor,
                        size: 22,
                      ),
                      tooltip: 'تعديل',
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 22,
                      ),
                      tooltip: 'حذف',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.topic_outlined,
                    size: 18,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الموضوع: ${homework.lessonTopic}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Cairo',
                            color: UnifiedDesignSystem.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          homework.homeworkText,
                          style: const TextStyle(
                            fontSize: 14,
                            color: UnifiedDesignSystem.textSecondary,
                            fontFamily: 'Cairo',
                            height: 1.5,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.book_outlined,
                              size: 16,
                              color: UnifiedDesignSystem.textHint,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'الصفحة: ${homework.pageNumber}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: UnifiedDesignSystem.textHint,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Footer
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: UnifiedDesignSystem.textHint,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    homework.teacherName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: UnifiedDesignSystem.textSecondary,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: UnifiedDesignSystem.textHint,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    Helpers.formatDate(homework.date),
                    style: const TextStyle(
                      fontSize: 13,
                      color: UnifiedDesignSystem.textSecondary,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),

              // Upload time for Principal only
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  final user = authProvider.currentUser;
                  if (user?.role == UserRole.principal) {
                    return Column(
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: UnifiedDesignSystem.primaryColor
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.upload_outlined,
                                size: 14,
                                color: UnifiedDesignSystem.primaryColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'رُفع: ${homework.formattedUploadTime}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: UnifiedDesignSystem.primaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FiltersSheet extends StatefulWidget {
  final EducationLevel? currentLevel;
  final int? currentGrade;
  final String? currentSection;
  final DateTime? currentDate;
  final Function(EducationLevel?, int?, String?, DateTime?) onApply;

  const _FiltersSheet({
    required this.currentLevel,
    required this.currentGrade,
    required this.currentSection,
    required this.currentDate,
    required this.onApply,
  });

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSection;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.currentLevel;
    _selectedGrade = widget.currentGrade;
    _selectedSection = widget.currentSection;
    _selectedDate = widget.currentDate;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.filter_list,
                  color: UnifiedDesignSystem.primaryColor),
              const SizedBox(width: 12),
              const Text('تصفية الواجبات',
                  style: UnifiedDesignSystem.headingMedium),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Education Level
          const Text('المرحلة التعليمية', style: UnifiedDesignSystem.bodyLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<EducationLevel>(
            initialValue: _selectedLevel,
            decoration: const InputDecoration(
              hintText: 'جميع المراحل',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('جميع المراحل'),
              ),
              ...EducationLevel.values.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(Helpers.getEducationLevelArabic(level)),
                );
              }),
            ],
            onChanged: (value) {
              setState(() {
                _selectedLevel = value;
                _selectedGrade = null;
              });
            },
          ),
          const SizedBox(height: 16),

          // Grade
          const Text('الصف', style: UnifiedDesignSystem.bodyLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: _selectedGrade,
            decoration: const InputDecoration(
              hintText: 'جميع الصفوف',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('جميع الصفوف'),
              ),
              if (_selectedLevel != null)
                ...Helpers.getGradesForLevel(_selectedLevel!).map((grade) {
                  return DropdownMenuItem(
                    value: grade,
                    child: Text('الصف $grade'),
                  );
                }),
            ],
            onChanged: (value) {
              setState(() {
                _selectedGrade = value;
              });
            },
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedLevel = null;
                      _selectedGrade = null;
                      _selectedSection = null;
                      _selectedDate = null;
                    });
                  },
                  child: const Text('مسح الكل'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(
                      _selectedLevel,
                      _selectedGrade,
                      _selectedSection,
                      _selectedDate,
                    );
                  },
                  child: const Text('تطبيق'),
                ),
              ),
            ],
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
