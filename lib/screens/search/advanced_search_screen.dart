import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/homework_model.dart';
import '../../models/weekly_plan_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/weekly_plan_provider.dart';
import '../../providers/sections_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../utils/helpers.dart';
import '../../utils/unified_design_system.dart';
import '../../widgets/homework_detail_dialog.dart';

class AdvancedSearchScreen extends StatefulWidget {
  const AdvancedSearchScreen({super.key});

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen>
    with TickerProviderStateMixin {
  // Controllers and search state
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  // Search filters
  EducationLevel? _selectedLevel;
  String? _selectedGrade;
  String? _selectedSection;
  String? _selectedSubject;
  DateTime? _startDate;
  DateTime? _endDate;

  // Search results
  List<HomeworkModel> _homeworkResults = [];
  List<WeeklyPlanModel> _planResults = [];
  final List<UserModel> _userResults = [];

  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'البحث المتقدم',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'الواجبات', icon: Icon(Icons.assignment)),
            Tab(text: 'الخطط الأسبوعية', icon: Icon(Icons.calendar_view_week)),
            Tab(text: 'المستخدمون', icon: Icon(Icons.people)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Enhanced Search Interface
          Container(
            margin: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
            padding: const EdgeInsets.all(UnifiedDesignSystem.paddingL),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusL),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Modern Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'ابحث في النصوص والعناوين...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) {
                    // Real-time search can be added here
                  },
                ),
                const SizedBox(height: UnifiedDesignSystem.paddingM),

                // Modern Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildModernFilterChip(
                        label: 'المرحلة',
                        icon: Icons.school_outlined,
                        value: _selectedLevel != null
                            ? Helpers.getEducationLevelArabic(_selectedLevel!)
                            : null,
                        onTap: _showLevelFilter,
                      ),
                      _buildModernFilterChip(
                        label: 'الصف',
                        icon: Icons.grade_outlined,
                        value: _selectedGrade,
                        onTap: _showGradeFilter,
                      ),
                      _buildModernFilterChip(
                        label: 'الفصل',
                        icon: Icons.class_outlined,
                        value: _selectedSection,
                        onTap: _showSectionFilter,
                      ),
                      _buildModernFilterChip(
                        label: 'المادة',
                        icon: Icons.book_outlined,
                        value: _selectedSubject,
                        onTap: _showSubjectFilter,
                      ),
                      _buildModernFilterChip(
                        label: 'التاريخ',
                        icon: Icons.date_range_outlined,
                        value: _startDate != null
                            ? '${Helpers.formatDate(_startDate!)} - ${Helpers.formatDate(_endDate!)}'
                            : null,
                        onTap: _showDateFilter,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: UnifiedDesignSystem.paddingM),

                // Modern Search Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSearching ? null : _performSearch,
                    icon: _isSearching
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.search),
                    label: Text(_isSearching ? 'جاري البحث...' : 'بحث متقدم'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: UnifiedDesignSystem.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Results with improved layout
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildHomeworkResults(),
                _buildPlanResults(),
                _buildUserResults(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // New modern filter chip widget
  Widget _buildModernFilterChip({
    required String label,
    required IconData icon,
    String? value,
    required VoidCallback onTap,
  }) {
    final isSelected = value != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1)
              : UnifiedDesignSystem.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? UnifiedDesignSystem.primaryColor
                : UnifiedDesignSystem.textSecondary.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? UnifiedDesignSystem.primaryColor
                  : UnifiedDesignSystem.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              value ?? label,
              style: UnifiedDesignSystem.bodyMedium.copyWith(
                color: isSelected
                    ? UnifiedDesignSystem.primaryColor
                    : UnifiedDesignSystem.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => _clearFilter(label),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: UnifiedDesignSystem.primaryColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHomeworkResults() {
    if (_homeworkResults.isEmpty && !_isSearching) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('ابدأ البحث للعثور على الواجبات'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _homeworkResults.length,
      itemBuilder: (context, index) {
        final homework = _homeworkResults[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.assignment,
                color: UnifiedDesignSystem.primaryColor),
            title: Text(homework.lessonTopic),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(homework.homeworkText),
                const SizedBox(height: 4),
                Text(
                  '${homework.subject} - ${homework.grade} ${homework.sections.join(", ")}',
                  style: UnifiedDesignSystem.bodySmall,
                ),
              ],
            ),
            trailing: Text(
              Helpers.formatDate(homework.date),
              style: UnifiedDesignSystem.bodySmall,
            ),
            onTap: () {
              // Use WidgetsBinding to ensure dialog is shown after build cycle
              WidgetsBinding.instance.addPostFrameCallback((_) {
                // Show homework details when clicked
                HomeworkDetailDialog.show(context, homework);
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildPlanResults() {
    if (_planResults.isEmpty && !_isSearching) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_view_week, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('ابدأ البحث للعثور على الخطط الأسبوعية'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _planResults.length,
      itemBuilder: (context, index) {
        final plan = _planResults[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.calendar_view_week,
                color: UnifiedDesignSystem.successColor),
            title: Text('خطة الصف ${plan.grade} ${plan.section}'),
            subtitle: Text(
              'الأسبوع رقم: ${plan.weekNumber}',
            ),
            trailing: Text(
              Helpers.formatDate(plan.createdAt),
              style: UnifiedDesignSystem.bodySmall,
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserResults() {
    if (_userResults.isEmpty && !_isSearching) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('ابدأ البحث للعثور على المستخدمين'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _userResults.length,
      itemBuilder: (context, index) {
        final user = _userResults[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: UnifiedDesignSystem.primaryColor,
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(user.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email),
                Text(
                  Helpers.getUserRoleArabic(user.role),
                  style: UnifiedDesignSystem.bodySmall,
                ),
              ],
            ),
            trailing: user.isActive
                ? const Icon(Icons.check_circle, color: Colors.green)
                : const Icon(Icons.cancel, color: Colors.red),
          ),
        );
      },
    );
  }

  // Helper methods
  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _homeworkResults.clear();
      _planResults.clear();
      _userResults.clear();
    });
  }

  void _clearFilter(String filterType) {
    setState(() {
      switch (filterType) {
        case 'المرحلة':
          _selectedLevel = null;
          _selectedGrade = null;
          break;
        case 'الصف':
          _selectedGrade = null;
          break;
        case 'الفصل':
          _selectedSection = null;
          break;
        case 'المادة':
          _selectedSubject = null;
          break;
        case 'التاريخ':
          _startDate = null;
          _endDate = null;
          break;
      }
    });
  }

  Future<void> _performSearch() async {
    setState(() {
      _isSearching = true;
    });

    try {
      // Search homework
      final homeworkProvider =
          Provider.of<HomeworkProvider>(context, listen: false);
      _homeworkResults = homeworkProvider.homeworks.where((homework) {
        return _matchesFilters(homework);
      }).toList();

      // Search plans
      final planProvider =
          Provider.of<WeeklyPlanProvider>(context, listen: false);
      _planResults = planProvider.weeklyPlans.where((plan) {
        return _matchesPlanFilters(plan);
      }).toList();

      // Search users (if needed)
      // Add user search logic here
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, 'خطأ في البحث: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  bool _matchesFilters(HomeworkModel homework) {
    final query = _searchController.text.toLowerCase();

    // Text search
    if (query.isNotEmpty) {
      if (!homework.lessonTopic.toLowerCase().contains(query) &&
          !homework.homeworkText.toLowerCase().contains(query) &&
          !homework.subject.toLowerCase().contains(query)) {
        return false;
      }
    }

    // Level filter
    if (_selectedLevel != null && homework.educationLevel != _selectedLevel) {
      return false;
    }

    // Grade filter
    if (_selectedGrade != null) {
      final gradeNumber = Helpers.getGradeNumber(_selectedGrade!);
      if (homework.grade != gradeNumber) {
        return false;
      }
    }

    // Section filter
    if (_selectedSection != null &&
        !homework.sections.contains(_selectedSection)) {
      return false;
    }

    // Subject filter
    if (_selectedSubject != null && homework.subject != _selectedSubject) {
      return false;
    }

    // Date filter
    if (_startDate != null && _endDate != null) {
      if (homework.date.isBefore(_startDate!) ||
          homework.date.isAfter(_endDate!)) {
        return false;
      }
    }

    return true;
  }

  bool _matchesPlanFilters(WeeklyPlanModel plan) {
    final query = _searchController.text.toLowerCase();

    // Text search
    if (query.isNotEmpty) {
      bool containsText = false;
      for (final entry in plan.entries) {
        if (entry.subject.toLowerCase().contains(query) ||
            entry.lessonTopic.toLowerCase().contains(query)) {
          containsText = true;
          break;
        }
      }
      if (!containsText) return false;
    }

    // Level filter
    if (_selectedLevel != null && plan.educationLevel != _selectedLevel) {
      return false;
    }

    // Grade filter
    if (_selectedGrade != null) {
      final gradeNumber = Helpers.getGradeNumber(_selectedGrade!);
      if (plan.grade != gradeNumber) {
        return false;
      }
    }

    // Section filter
    if (_selectedSection != null && plan.section != _selectedSection) {
      return false;
    }

    return true;
  }

  void _showLevelFilter() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    // تحديد المراحل المتاحة حسب دور المستخدم
    List<EducationLevel> availableLevels;
    if (user?.role == UserRole.deputy && user?.educationLevel != null) {
      // الوكيل يرى مرحلته فقط
      availableLevels = [user!.educationLevel!];
    } else if (user?.role == UserRole.principal) {
      // المدير يرى جميع المراحل
      availableLevels = EducationLevel.values;
    } else {
      // المعلم يرى جميع المراحل (للبحث العام)
      availableLevels = EducationLevel.values;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر المرحلة التعليمية'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: availableLevels.map((level) {
              return ListTile(
                leading: Radio<EducationLevel>(
                  value: level,
                  groupValue: _selectedLevel,
                  onChanged: (value) {
                    setState(() {
                      _selectedLevel = value;
                      _selectedGrade = null; // Reset grade when level changes
                    });
                    Navigator.of(context).pop();
                  },
                ),
                title: Text(Helpers.getEducationLevelArabic(level)),
                onTap: () {
                  setState(() {
                    _selectedLevel = level;
                    _selectedGrade = null; // Reset grade when level changes
                  });
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showGradeFilter() {
    if (_selectedLevel == null) {
      Helpers.showSnackBar(context, 'يرجى اختيار المرحلة التعليمية أولاً');
      return;
    }

    final grades = Helpers.getGradesArabicForLevel(_selectedLevel!);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر الصف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: grades.map((grade) {
              return ListTile(
                leading: Radio<String>(
                  value: grade,
                  groupValue: _selectedGrade,
                  onChanged: (value) {
                    setState(() {
                      _selectedGrade = value;
                    });
                    Navigator.of(context).pop();
                  },
                ),
                title: Text(grade),
                onTap: () {
                  setState(() {
                    _selectedGrade = grade;
                  });
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showSectionFilter() {
    final sectionsProvider =
        Provider.of<SectionsProvider>(context, listen: false);
    final sections = sectionsProvider.getSectionNames();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر الفصل'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: sections.map((section) {
              return ListTile(
                leading: Radio<String>(
                  value: section,
                  groupValue: _selectedSection,
                  onChanged: (value) {
                    setState(() {
                      _selectedSection = value;
                    });
                    Navigator.of(context).pop();
                  },
                ),
                title: Text('فصل $section'),
                onTap: () {
                  setState(() {
                    _selectedSection = section;
                  });
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showSubjectFilter() {
    // الحصول على المواد من SubjectsManagementProvider
    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);

    final subjects = subjectProvider.subjects
        .where((s) => s.isActive)
        .map((s) => s.name)
        .toSet()
        .toList()
      ..sort();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر المادة'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: subjects.map((subject) {
              return ListTile(
                leading: Radio<String>(
                  value: subject,
                  groupValue: _selectedSubject,
                  onChanged: (value) {
                    setState(() {
                      _selectedSubject = value;
                    });
                    Navigator.of(context).pop();
                  },
                ),
                title: Text(subject),
                onTap: () {
                  setState(() {
                    _selectedSubject = subject;
                  });
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showDateFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر نطاق التاريخ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('من تاريخ'),
              subtitle: Text(_startDate != null
                  ? Helpers.formatDate(_startDate!)
                  : 'اختر التاريخ'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    _startDate = date;
                  });
                }
              },
            ),
            ListTile(
              title: const Text('إلى تاريخ'),
              subtitle: Text(_endDate != null
                  ? Helpers.formatDate(_endDate!)
                  : 'اختر التاريخ'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _endDate ?? DateTime.now(),
                  firstDate: _startDate ?? DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    _endDate = date;
                  });
                }
              },
            ),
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
}
