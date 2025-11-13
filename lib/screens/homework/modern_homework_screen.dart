import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/homework_model.dart';
import '../../models/user_model.dart';
import '../../utils/design_system.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/modern_ui_components.dart';
import '../../widgets/export_options.dart';
import '../../widgets/homework_detail_dialog.dart';

class ModernHomeworkScreen extends StatefulWidget {
  const ModernHomeworkScreen({super.key});

  @override
  State<ModernHomeworkScreen> createState() => _ModernHomeworkScreenState();
}

class _ModernHomeworkScreenState extends State<ModernHomeworkScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSection;

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadHomeworks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadHomeworks() {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    homeworkProvider.loadAllHomeworks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignSystem.background,
      appBar: ModernAppBar(
        title: 'إدارة الواجبات',
        backgroundColor: DesignSystem.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            onPressed: _showExportOptions,
            tooltip: 'تصدير الواجبات',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadHomeworks,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط الإحصائيات
          _buildStatsBar(),

          // شريط التبويب
          _buildTabBar(),

          // المحتوى
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllHomeworksTab(),
                _buildTodayHomeworksTab(),
                _buildAnalyticsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showExportOptions,
        backgroundColor: DesignSystem.tertiary,
        foregroundColor: DesignSystem.onTertiary,
        icon: const Icon(Icons.file_download_rounded),
        label: const Text('تصدير'),
      ),
    );
  }

  Widget _buildStatsBar() {
    return Consumer<HomeworkProvider>(
      builder: (context, homeworkProvider, child) {
        final allHomeworks = homeworkProvider.homeworks;
        final todayHomeworks = allHomeworks
            .where((hw) =>
                hw.date.year == DateTime.now().year &&
                hw.date.month == DateTime.now().month &&
                hw.date.day == DateTime.now().day)
            .toList();

        return Container(
          padding: const EdgeInsets.all(DesignSystem.space16),
          child: Row(
            children: [
              Expanded(
                child: ModernStatCard(
                  title: 'إجمالي الواجبات',
                  value: '${todayHomeworks.length}',
                  icon: Icons.assignment_rounded,
                  color: DesignSystem.primary,
                  onTap: () => _tabController.animateTo(0),
                ),
              ),
              const SizedBox(width: DesignSystem.space12),
              Expanded(
                child: ModernStatCard(
                  title: 'واجبات اليوم',
                  value: '${todayHomeworks.length}',
                  icon: Icons.today_rounded,
                  color: DesignSystem.secondary,
                  onTap: () => _tabController.animateTo(1),
                ),
              ),
              const SizedBox(width: DesignSystem.space12),
              Expanded(
                child: ModernStatCard(
                  title: 'المواد النشطة',
                  value:
                      '${allHomeworks.map((hw) => hw.subject).toSet().length}',
                  icon: Icons.book_rounded,
                  color: DesignSystem.tertiary,
                  onTap: () => _tabController.animateTo(2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignSystem.space16),
      decoration: BoxDecoration(
        color: DesignSystem.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(DesignSystem.radius12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: DesignSystem.primary,
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: DesignSystem.onPrimary,
        unselectedLabelColor: DesignSystem.onSurfaceVariant,
        labelStyle: DesignSystem.labelLarge,
        tabs: const [
          Tab(
            icon: Icon(Icons.list_rounded),
            text: 'جميع الواجبات',
          ),
          Tab(
            icon: Icon(Icons.today_rounded),
            text: 'واجبات اليوم',
          ),
          Tab(
            icon: Icon(Icons.analytics_rounded),
            text: 'التحليلات',
          ),
        ],
      ),
    );
  }

  Widget _buildAllHomeworksTab() {
    return Column(
      children: [
        // شريط البحث والتصفية - with flexible sizing
        Flexible(
          flex: 0, // Don't take up extra space
          child: _buildSearchAndFilterBar(),
        ),

        // قائمة الواجبات - takes remaining space
        Expanded(
          child: _buildHomeworksList(),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilterBar() {
    return ModernCard(
      margin: const EdgeInsets.all(DesignSystem.space16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // شريط البحث
          ModernTextField(
            hint: 'البحث في الواجبات...',
            prefixIcon: Icons.search_rounded,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: DesignSystem.space12),

          // مرشحات - with intrinsic height to prevent overflow
          IntrinsicHeight(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: DropdownButtonFormField<EducationLevel>(
                      initialValue: _selectedLevel,
                      decoration: InputDecoration(
                        labelText: 'المرحلة',
                        filled: true,
                        fillColor:
                            DesignSystem.surfaceVariant.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(DesignSystem.radius12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                      items: EducationLevel.values.map((level) {
                        return DropdownMenuItem(
                          value: level,
                          child: Text(
                            Helpers.getEducationLevelArabic(level),
                            style: const TextStyle(fontSize: 14),
                          ),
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
                  const SizedBox(width: DesignSystem.space12),
                  if (_selectedLevel != null) ...[
                    SizedBox(
                      width: 120,
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedGrade,
                        decoration: InputDecoration(
                          labelText: 'الصف',
                          filled: true,
                          fillColor: DesignSystem.surfaceVariant
                              .withValues(alpha: 0.3),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(DesignSystem.radius12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                        items: _getGradesForLevel(_selectedLevel!).map((grade) {
                          return DropdownMenuItem(
                            value: grade,
                            child: Text(
                              Helpers.getGradeArabic(grade, _selectedLevel!),
                              style: const TextStyle(fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedGrade = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: DesignSystem.space12),
                  ],
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedSection,
                      decoration: InputDecoration(
                        labelText: 'الفصل',
                        filled: true,
                        fillColor:
                            DesignSystem.surfaceVariant.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(DesignSystem.radius12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                      items: AppConstants.defaultSections.map((section) {
                        return DropdownMenuItem(
                          value: section,
                          child: Text(
                            'فصل $section',
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSection = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: DesignSystem.space8), // Reduced spacing

          // أزرار التحكم - Constrained to prevent overflow
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 50),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 40, // Fixed height
                    child: ModernButton(
                      text: 'مسح المرشحات',
                      icon: Icons.clear_rounded,
                      isOutlined: true,
                      onPressed: _clearFilters,
                    ),
                  ),
                ),
                const SizedBox(width: DesignSystem.space12),
                Expanded(
                  flex: 3,
                  child: Consumer<HomeworkProvider>(
                    builder: (context, provider, child) {
                      final filteredCount = _getFilteredHomeworks().length;
                      return Container(
                        height: 40, // Fixed height
                        alignment: Alignment.center,
                        child: Text(
                          'عدد النتائج: $filteredCount',
                          style: DesignSystem.bodyMedium.copyWith(
                            color: DesignSystem.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeworksList() {
    return Consumer<HomeworkProvider>(
      builder: (context, homeworkProvider, child) {
        if (homeworkProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (homeworkProvider.errorMessage != null) {
          return Center(
            child: SingleChildScrollView(
              child: ModernCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: DesignSystem.error,
                    ),
                    const SizedBox(height: DesignSystem.space12),
                    Text(
                      'خطأ في تحميل الواجبات',
                      style: DesignSystem.headlineMedium.copyWith(
                        color: DesignSystem.error,
                      ),
                    ),
                    const SizedBox(height: DesignSystem.space8),
                    Flexible(
                      child: Text(
                        homeworkProvider.errorMessage!,
                        style: DesignSystem.bodyMedium,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: DesignSystem.space12),
                    ModernButton(
                      text: 'إعادة المحاولة',
                      icon: Icons.refresh_rounded,
                      onPressed: _loadHomeworks,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final filteredHomeworks = _getFilteredHomeworks();

        if (filteredHomeworks.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              child: ModernCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      size: 40,
                      color: DesignSystem.onSurfaceVariant,
                    ),
                    const SizedBox(height: DesignSystem.space8),
                    Text(
                      'لا توجد واجبات',
                      style: DesignSystem.titleMedium.copyWith(
                        color: DesignSystem.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: DesignSystem.space4),
                    const Text(
                      'لا توجد واجبات تطابق المرشحات المحددة',
                      style: DesignSystem.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(DesignSystem.space16),
          itemCount: filteredHomeworks.length,
          itemBuilder: (context, index) {
            final homework = filteredHomeworks[index];
            return _buildHomeworkCard(homework);
          },
        );
      },
    );
  }

  Widget _buildHomeworkCard(HomeworkModel homework) {
    return GestureDetector(
      onTap: () {
        print('=== HOMEWORK CARD CLICKED ===');
        print('Subject: ${homework.subject}');
        print('Teacher: ${homework.teacherName}');
        print('Attempting to show dialog...');

        // Use WidgetsBinding to ensure dialog is shown after build cycle
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            // Show comprehensive homework details dialog
            HomeworkDetailDialog.show(context, homework);
            print('✅ Dialog shown successfully');
          } catch (e) {
            print('❌ Error showing dialog: $e');
            // Fallback: show simple dialog for debugging
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('تفاصيل الواجب - ${homework.subject}'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('المعلم: ${homework.teacherName}'),
                    Text('الموضوع: ${homework.lessonTopic}'),
                    Text('الصفحة: ${homework.pageNumber}'),
                    Text('التاريخ: ${homework.formattedDate}'),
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
        });
      },
      child: ModernCard(
        margin: const EdgeInsets.only(bottom: DesignSystem.space12),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(DesignSystem.space8),
                    decoration: BoxDecoration(
                      color: DesignSystem.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(DesignSystem.radius8),
                    ),
                    child: const Icon(
                      Icons.assignment_rounded,
                      color: DesignSystem.primary,
                      size: DesignSystem.iconMedium,
                    ),
                  ),
                  const SizedBox(width: DesignSystem.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          homework.subject,
                          style: DesignSystem.titleLarge.copyWith(
                            color: DesignSystem.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          homework.lessonTopic,
                          style: DesignSystem.bodyMedium.copyWith(
                            color: DesignSystem.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignSystem.space8,
                      vertical: DesignSystem.space4,
                    ),
                    decoration: BoxDecoration(
                      color: DesignSystem.secondaryContainer,
                      borderRadius: BorderRadius.circular(DesignSystem.radius8),
                    ),
                    child: Text(
                      homework.sectionsText,
                      style: DesignSystem.labelLarge.copyWith(
                        color: DesignSystem.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DesignSystem.space12),
              Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.book_rounded,
                        size: 16,
                        color: DesignSystem.onSurfaceVariant,
                      ),
                      const SizedBox(width: DesignSystem.space4),
                      Text(
                        homework.pageNumber != null
                            ? 'صفحة ${homework.pageNumber}'
                            : 'بدون صفحة',
                        style: DesignSystem.bodyMedium.copyWith(
                          color: DesignSystem.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: DesignSystem.space16),
                      const Icon(
                        Icons.person_rounded,
                        size: 16,
                        color: DesignSystem.onSurfaceVariant,
                      ),
                      const SizedBox(width: DesignSystem.space4),
                      Text(
                        homework.teacherName,
                        style: DesignSystem.bodyMedium.copyWith(
                          color: DesignSystem.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: DesignSystem.onSurfaceVariant,
                      ),
                      const SizedBox(width: DesignSystem.space4),
                      Text(
                        Helpers.formatDate(homework.date),
                        style: DesignSystem.bodyMedium.copyWith(
                          color: DesignSystem.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  // Upload time for Principal only - compact version
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      final user = authProvider.currentUser;
                      if (user?.role == UserRole.principal) {
                        return Padding(
                          padding:
                              const EdgeInsets.only(top: DesignSystem.space4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.upload_outlined,
                                size: 12,
                                color:
                                    DesignSystem.primary.withValues(alpha: 0.7),
                              ),
                              const SizedBox(width: DesignSystem.space4),
                              Flexible(
                                child: Text(
                                  'رُفع: ${homework.formattedUploadTime}',
                                  style: DesignSystem.bodySmall.copyWith(
                                    color: DesignSystem.primary
                                        .withValues(alpha: 0.7),
                                    fontSize: 10,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: DesignSystem.space4),
                              Text(
                                '(${homework.detailedUploadTime})',
                                style: DesignSystem.bodySmall.copyWith(
                                  color: DesignSystem.primary
                                      .withValues(alpha: 0.6),
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayHomeworksTab() {
    return Consumer<HomeworkProvider>(
      builder: (context, homeworkProvider, child) {
        final todayHomeworks = homeworkProvider.homeworks
            .where((hw) =>
                hw.date.year == DateTime.now().year &&
                hw.date.month == DateTime.now().month &&
                hw.date.day == DateTime.now().day)
            .toList();

        if (todayHomeworks.isEmpty) {
          return Center(
            child: ModernCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.today_rounded,
                    size: 40,
                    color: DesignSystem.onSurfaceVariant,
                  ),
                  const SizedBox(height: DesignSystem.space4),
                  Text(
                    'لا توجد واجبات اليوم',
                    style: DesignSystem.titleMedium.copyWith(
                      color: DesignSystem.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(DesignSystem.space16),
          itemCount: todayHomeworks.length,
          itemBuilder: (context, index) {
            return _buildHomeworkCard(todayHomeworks[index]);
          },
        );
      },
    );
  }

  Widget _buildAnalyticsTab() {
    return Consumer<HomeworkProvider>(
      builder: (context, homeworkProvider, child) {
        final homeworks = homeworkProvider.homeworks;
        final subjectStats = <String, int>{};

        for (final homework in homeworks) {
          subjectStats[homework.subject] =
              (subjectStats[homework.subject] ?? 0) + 1;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(DesignSystem.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'إحصائيات المواد',
                style: DesignSystem.headlineLarge,
              ),
              const SizedBox(height: DesignSystem.space16),
              ...subjectStats.entries.map((entry) {
                final percentage = homeworks.isNotEmpty
                    ? (entry.value / homeworks.length)
                    : 0.0;
                return ModernCard(
                  margin: const EdgeInsets.only(bottom: DesignSystem.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: DesignSystem.titleLarge,
                          ),
                          Text(
                            '${entry.value} واجب',
                            style: DesignSystem.bodyMedium.copyWith(
                              color: DesignSystem.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignSystem.space8),
                      ModernProgressIndicator(
                        value: percentage,
                        label: '${(percentage * 100).toStringAsFixed(1)}%',
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  List<HomeworkModel> _getFilteredHomeworks() {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    var homeworks = homeworkProvider.homeworks;

    if (_selectedLevel != null) {
      homeworks =
          homeworks.where((hw) => hw.educationLevel == _selectedLevel).toList();
    }

    if (_selectedGrade != null) {
      homeworks = homeworks.where((hw) => hw.grade == _selectedGrade).toList();
    }

    if (_selectedSection != null) {
      homeworks = homeworks
          .where((hw) => hw.sections.contains(_selectedSection))
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      homeworks = homeworks
          .where((hw) =>
              hw.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              hw.lessonTopic
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              hw.teacherName.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return homeworks;
  }

  List<int> _getGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return [1, 2, 3];
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedLevel = null;
      _selectedGrade = null;
      _selectedSection = null;
      _searchQuery = '';
    });
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: DesignSystem.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignSystem.radius24),
          ),
        ),
        child: const ExportOptions(),
      ),
    );
  }
}
