import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/teacher_setup_model.dart';
import '../../models/lesson_topics_model.dart';
import '../../models/subject_model.dart';
import '../../models/user_model.dart';
import '../../providers/teacher_setup_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/performance_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../utils/responsive_helper.dart';
import '../../utils/unified_design_system.dart';

class MySubjectsScreen extends StatefulWidget {
  const MySubjectsScreen({super.key});

  @override
  State<MySubjectsScreen> createState() => _MySubjectsScreenState();
}

class _MySubjectsScreenState extends State<MySubjectsScreen> {
  final Map<String, bool> _expandedSections = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      // تنظيف التخزين المؤقت المنتهي الصلاحية
      PerformanceService.instance.cleanExpiredCache();
    });
  }

  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      await context.read<TeacherSetupProvider>().loadTeacherSetup(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.book_outlined, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'موادي ومواضيع الدروس',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                UnifiedDesignSystem.primaryColor,
                UnifiedDesignSystem.primaryColor.withValues(alpha: 0.85),
              ],
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _showAddDialog,
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text(
                'إضافة جديد',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: UnifiedDesignSystem.primaryColor,
                elevation: 2,
                shadowColor: Colors.black.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<TeacherSetupProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!provider.hasSetup) {
            return _buildNoSetupWidget();
          }

          return _buildSubjectsTree(provider);
        },
      ),
    );
  }

  Widget _buildNoSetupWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'لم يتم إعداد الملف التعليمي بعد',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'يرجى إكمال إعداد الملف التعليمي أولاً',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectsTree(TeacherSetupProvider provider) {
    final setup = provider.teacherSetup!;
    final lessonTopics = provider.lessonTopics;

    // حساب الإحصائيات
    final totalSubjects = lessonTopics.length;
    final totalTopics = lessonTopics.fold<int>(
      0,
      (sum, lt) => sum + lt.topics.length,
    );
    final totalClasses = setup.allClasses.length;

    return ResponsiveContainer(
      child: ListView(
        padding: ResponsiveHelper.getScreenPadding(context),
        children: [
          // بطاقة الإحصائيات المحسنة للهواتف
          _buildResponsiveStatsCard(totalClasses, totalSubjects, totalTopics),

          SizedBox(
            height: ResponsiveHelper.getFontSize(context, FontSizeType.medium),
          ),

          // عرض البيانات في شكل شجري محسن
          ...setup.educationLevels.map((level) {
            return _buildEducationLevelSection(level, setup, lessonTopics);
          }),
        ],
      ),
    );
  }

  Widget _buildResponsiveStatsCard(
    int totalClasses,
    int totalSubjects,
    int totalTopics,
  ) {
    final deviceType = ResponsiveHelper.getDeviceType(context);

    return Container(
      padding: EdgeInsets.all(deviceType == DeviceType.mobile ? 20 : 24),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            UnifiedDesignSystem.primaryColor,
            UnifiedDesignSystem.primaryColor.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: deviceType == DeviceType.mobile
          ? _buildMobileStatsLayout(totalClasses, totalSubjects, totalTopics)
          : _buildDesktopStatsLayout(totalClasses, totalSubjects, totalTopics),
    );
  }

  Widget _buildMobileStatsLayout(
    int totalClasses,
    int totalSubjects,
    int totalTopics,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.class_,
                title: 'الفصول',
                value: '$totalClasses',
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.book,
                title: 'المواد',
                value: '$totalSubjects',
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          icon: Icons.topic,
          title: 'المواضيع',
          value: '$totalTopics',
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildDesktopStatsLayout(
    int totalClasses,
    int totalSubjects,
    int totalTopics,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.class_,
            title: 'الفصول',
            value: '$totalClasses',
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.book,
            title: 'المواد',
            value: '$totalSubjects',
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.topic,
            title: 'المواضيع',
            value: '$totalTopics',
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: color.withValues(alpha: 0.95),
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEducationLevelSection(
    EducationLevel level,
    TeacherSetupModel setup,
    List<LessonTopicsModel> lessonTopics,
  ) {
    final levelKey = 'level_${level.toString()}';
    final isExpanded = _expandedSections[levelKey] ?? true;
    final levelName = Helpers.getEducationLevelArabic(level);
    final grades = setup.getGradesForLevel(level);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: UnifiedDesignSystem.dividerColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // رأس المرحلة
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  UnifiedDesignSystem.primaryColor.withValues(alpha: 0.15),
                  UnifiedDesignSystem.primaryColor.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        UnifiedDesignSystem.primaryColor,
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        levelName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: UnifiedDesignSystem.primaryColor,
                              fontFamily: 'Cairo',
                              fontSize: 18,
                            ),
                      ),
                      Text(
                        '${grades.length} صف',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add, size: 20),
                      onPressed: () => _showAddGradeDialog(level),
                      tooltip: 'إضافة صف',
                    ),
                    IconButton(
                      icon: Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      onPressed: () {
                        setState(() {
                          _expandedSections[levelKey] = !isExpanded;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // محتوى المرحلة
          if (isExpanded) ...[
            const Divider(height: 1),
            ...grades.map((grade) {
              return _buildGradeSection(level, grade, setup, lessonTopics);
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildGradeSection(
    EducationLevel level,
    int grade,
    TeacherSetupModel setup,
    List<LessonTopicsModel> lessonTopics,
  ) {
    final gradeKey = 'grade_${level.toString()}_$grade';
    final isExpanded = _expandedSections[gradeKey] ?? false;

    return Column(
      children: [
        // رأس الصف - تصميم محسّن
        InkWell(
          onTap: () {
            setState(() {
              _expandedSections[gradeKey] = !isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.class_outlined,
                    color: AppTheme.secondaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Helpers.getGradeArabic(grade, level),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      Text(
                        '${setup.getSectionsForGrade(level, grade).length} فصل',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  color: UnifiedDesignSystem.primaryColor,
                  onPressed: () => _showAddSectionDialog(level, grade),
                  tooltip: 'إضافة فصل',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
                Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
        ),

        // محتوى الصف
        if (isExpanded) ...[
          ...setup.getSectionsForGrade(level, grade).map((section) {
            return _buildSectionContent(
              level,
              grade,
              section,
              setup,
              lessonTopics,
            );
          }),
        ],
      ],
    );
  }

  Widget _buildSectionContent(
    EducationLevel level,
    int grade,
    String section,
    TeacherSetupModel setup,
    List<LessonTopicsModel> lessonTopics,
  ) {
    final sectionKey = 'section_${level.toString()}_${grade}_$section';
    final isExpanded = _expandedSections[sectionKey] ?? false;

    // الحصول على مواضيع الدروس لهذا الفصل
    final sectionTopics = lessonTopics
        .where(
          (lt) =>
              lt.educationLevel == level &&
              lt.grade == grade &&
              lt.section == section,
        )
        .toList();

    return Column(
      children: [
        // رأس الفصل - تصميم محسّن
        InkWell(
          onTap: () {
            setState(() {
              _expandedSections[sectionKey] = !isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.group_outlined,
                    color: Colors.orange,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'فصل $section',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                          color: Colors.orange,
                        ),
                      ),
                      Text(
                        '${sectionTopics.length} مادة',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  color: UnifiedDesignSystem.primaryColor,
                  onPressed: () => _showAddSubjectDialog(level, grade, section),
                  tooltip: 'إضافة مادة',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
                Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
        ),

        // محتوى الفصل (المواد)
        if (isExpanded) ...[
          ...sectionTopics.map((lessonTopic) {
            return _buildSubjectContent(lessonTopic);
          }),
          if (sectionTopics.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 64, bottom: 8),
              child: Text(
                'لا توجد مواد',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildSubjectContent(LessonTopicsModel lessonTopic) {
    final subjectKey = 'subject_${lessonTopic.id}';
    final isExpanded = _expandedSections[subjectKey] ?? false;

    return Container(
      margin: const EdgeInsets.only(left: 32, right: 16, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // رأس المادة - تصميم محسّن
          InkWell(
            onTap: () {
              setState(() {
                _expandedSections[subjectKey] = !isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.book_outlined,
                      color: UnifiedDesignSystem.primaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lessonTopic.subject,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            color: UnifiedDesignSystem.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${lessonTopic.topics.length} موضوع',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        color: UnifiedDesignSystem.primaryColor,
                        onPressed: () => _showEditSubjectDialog(lessonTopic),
                        tooltip: 'تعديل المادة',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        color: Colors.red,
                        onPressed: () => _showDeleteSubjectConfirmation(lessonTopic),
                        tooltip: 'حذف المادة',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // مواضيع الدروس - تصميم محسّن بدون حاويات معقدة
          if (isExpanded) ...[
            Divider(height: 1, color: Colors.grey[200]),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'مواضيع الدروس',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Cairo',
                          color: UnifiedDesignSystem.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        color: UnifiedDesignSystem.primaryColor,
                        onPressed: () => _showAddTopicDialog(lessonTopic),
                        tooltip: 'إضافة موضوع',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (lessonTopic.topics.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'لا توجد مواضيع دروس',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    )
                  else
                    ...lessonTopic.topics.asMap().entries.map((entry) {
                      final index = entry.key;
                      final topic = entry.value;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: UnifiedDesignSystem.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                topic,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Cairo',
                                  color: UnifiedDesignSystem.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              color: UnifiedDesignSystem.primaryColor,
                              onPressed: () =>
                                  _showEditTopicDialog(lessonTopic, index, topic),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 16),
                              color: Colors.red,
                              onPressed: () =>
                                  _deleteTopicFromSubject(lessonTopic, index),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // الحوارات والوظائف
  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة جديد'),
        content: const Text('ماذا تريد أن تضيف؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showAddEducationLevelDialog();
            },
            child: const Text('مرحلة تعليمية'),
          ),
        ],
      ),
    );
  }

  void _showAddEducationLevelDialog() {
    EducationLevel? selectedLevel;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('إضافة مرحلة تعليمية'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('اختر المرحلة التعليمية:'),
              const SizedBox(height: 16),
              DropdownButtonFormField<EducationLevel>(
                initialValue: selectedLevel,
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
                onChanged: (value) {
                  setState(() {
                    selectedLevel = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: selectedLevel != null
                  ? () {
                      Navigator.of(context).pop();
                      _addEducationLevel(selectedLevel!);
                    }
                  : null,
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddGradeDialog(EducationLevel level) {
    int? selectedGrade;
    final provider = context.read<TeacherSetupProvider>();
    final setup = provider.teacherSetup!;
    final existingGrades = setup.getGradesForLevel(level);
    final availableGrades = Helpers.getGradesForLevel(
      level,
    ).where((grade) => !existingGrades.contains(grade)).toList();

    if (availableGrades.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('جميع الصفوف متوفرة لهذه المرحلة'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('إضافة صف - ${Helpers.getEducationLevelArabic(level)}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('اختر الصف:'),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: selectedGrade,
                decoration: const InputDecoration(
                  labelText: 'الصف',
                  border: OutlineInputBorder(),
                ),
                items: availableGrades.map((grade) {
                  return DropdownMenuItem(
                    value: grade,
                    child: Text(Helpers.getGradeArabic(grade, level)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedGrade = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: selectedGrade != null
                  ? () {
                      Navigator.of(context).pop();
                      _addGrade(level, selectedGrade!);
                    }
                  : null,
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSectionDialog(EducationLevel level, int grade) {
    String? selectedSection;
    final provider = context.read<TeacherSetupProvider>();
    final setup = provider.teacherSetup!;
    final currentSections = setup.getSectionsForGrade(level, grade);
    final availableSections = [
      'أ',
      'ب',
      'ج',
      'د',
      'هـ',
      'و',
    ].where((section) => !currentSections.contains(section)).toList();

    if (availableSections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('جميع الفصول متوفرة'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            'إضافة فصل - ${Helpers.getEducationLevelArabic(level)} - ${Helpers.getGradeArabic(grade, level)}',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('اختر الفصل:'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedSection,
                decoration: const InputDecoration(
                  labelText: 'الفصل',
                  border: OutlineInputBorder(),
                ),
                items: availableSections.map((section) {
                  return DropdownMenuItem(
                    value: section,
                    child: Text('فصل $section'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedSection = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: selectedSection != null
                  ? () {
                      Navigator.of(context).pop();
                      _addSection(level, grade, selectedSection!);
                    }
                  : null,
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSubjectDialog(EducationLevel level, int grade, String section) {
    _showSubjectSelectionDialog(level, grade, section);
  }

  void _showSubjectSelectionDialog(
    EducationLevel level,
    int grade,
    String section,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'إضافة مادة - ${Helpers.getEducationLevelArabic(level)} - ${Helpers.getGradeArabic(grade, level)} - فصل $section',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('اختر طريقة إضافة المادة:'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showAvailableSubjectsDialog(level, grade, section);
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('من المواد المتاحة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showManualSubjectDialog(level, grade, section);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('إدخال يدوي'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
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

  void _showAvailableSubjectsDialog(
    EducationLevel level,
    int grade,
    String section,
  ) {
    showDialog(
      context: context,
      builder: (context) => FutureBuilder<List<SubjectModel>>(
        future: _loadAvailableSubjects(level, grade),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AlertDialog(
              title: Text('تحميل المواد...'),
              content: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return AlertDialog(
              title: const Text('خطأ'),
              content: Text('خطأ في تحميل المواد: ${snapshot.error}'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إغلاق'),
                ),
              ],
            );
          }

          final availableSubjects = snapshot.data ?? [];

          if (availableSubjects.isEmpty) {
            return AlertDialog(
              title: const Text('لا توجد مواد'),
              content: const Text('لا توجد مواد متاحة لهذه المرحلة والصف'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إغلاق'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showManualSubjectDialog(level, grade, section);
                  },
                  child: const Text('إدخال يدوي'),
                ),
              ],
            );
          }

          return AlertDialog(
            title: Text(
              'اختر المادة - ${Helpers.getEducationLevelArabic(level)} - ${Helpers.getGradeArabic(grade, level)}',
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: availableSubjects.length,
                itemBuilder: (context, index) {
                  final subject = availableSubjects[index];
                  return ListTile(
                    leading: const Icon(Icons.book),
                    title: Text(subject.name),
                    subtitle: Text(
                      '${subject.educationLevelArabic} - الصفوف: ${subject.grades.join(', ')}',
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      _showTopicsInputDialog(
                        level,
                        grade,
                        section,
                        subject.name,
                      );
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _showManualSubjectDialog(level, grade, section);
                },
                child: const Text('إدخال يدوي'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showManualSubjectDialog(
    EducationLevel level,
    int grade,
    String section,
  ) {
    final subjectController = TextEditingController();
    final topicsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'إدخال مادة يدوياً - ${Helpers.getEducationLevelArabic(level)} - ${Helpers.getGradeArabic(grade, level)} - فصل $section',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'اسم المادة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: topicsController,
                decoration: const InputDecoration(
                  labelText: 'مواضيع الدروس (مفصولة بفاصلة)',
                  border: OutlineInputBorder(),
                  hintText: 'مثال: الدرس الأول, الدرس الثاني, الدرس الثالث',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (subjectController.text.isNotEmpty) {
                Navigator.of(context).pop();
                _addSubject(
                  level,
                  grade,
                  section,
                  subjectController.text.trim(),
                  topicsController.text.trim(),
                );
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showTopicsInputDialog(
    EducationLevel level,
    int grade,
    String section,
    String subjectName,
  ) {
    final topicsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إضافة مواضيع الدروس - $subjectName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المادة: $subjectName'),
            Text(
              '${Helpers.getEducationLevelArabic(level)} - ${Helpers.getGradeArabic(grade, level)} - فصل $section',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: topicsController,
              decoration: const InputDecoration(
                labelText: 'مواضيع الدروس (مفصولة بفاصلة)',
                border: OutlineInputBorder(),
                hintText: 'مثال: الدرس الأول, الدرس الثاني, الدرس الثالث',
              ),
              maxLines: 4,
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
              _addSubject(
                level,
                grade,
                section,
                subjectName,
                topicsController.text.trim(),
              );
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  Future<List<SubjectModel>> _loadAvailableSubjects(
    EducationLevel level,
    int grade,
  ) async {
    try {
      // استخدام الخدمة المحسنة
      final performanceService = PerformanceService.instance;
      final allSubjects = await performanceService.loadSubjectsOptimized();

      // تصفية المواد حسب المرحلة والصف
      return allSubjects.where((subject) {
        return subject.educationLevel == level &&
            subject.grades.contains(grade) &&
            subject.isActive;
      }).toList();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل المواد: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return [];
    }
  }

  // دوال الإضافة
  Future<void> _addEducationLevel(EducationLevel level) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final setup = provider.teacherSetup!;

      if (setup.educationLevels.contains(level)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('هذه المرحلة موجودة بالفعل'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final updatedSetup = setup.copyWith(
        educationLevels: [...setup.educationLevels, level],
      );

      await provider.saveTeacherSetup(updatedSetup);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة المرحلة التعليمية بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إضافة المرحلة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addGrade(EducationLevel level, int grade) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final setup = provider.teacherSetup!;

      final currentGrades = setup.gradesByLevel[level] ?? [];
      final updatedGradesByLevel = Map<EducationLevel, List<int>>.from(
        setup.gradesByLevel,
      );
      updatedGradesByLevel[level] = [...currentGrades, grade];

      final updatedSetup = setup.copyWith(gradesByLevel: updatedGradesByLevel);

      await provider.saveTeacherSetup(updatedSetup);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة الصف بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إضافة الصف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addSection(
    EducationLevel level,
    int grade,
    String section,
  ) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final setup = provider.teacherSetup!;

      // إضافة الفصل للصف المحدد
      final currentSections = setup.getSectionsForGrade(level, grade);
      final updatedSections = [...currentSections, section];
      final updatedSetup = setup.setSectionsForGrade(
        level,
        grade,
        updatedSections,
      );

      await provider.saveTeacherSetup(updatedSetup);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة الفصل بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إضافة الفصل: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addSubject(
    EducationLevel level,
    int grade,
    String section,
    String subjectName,
    String topicsText,
  ) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final performanceService = PerformanceService.instance;

      // تحويل النص إلى قائمة مواضيع
      final topics = topicsText.isNotEmpty
          ? topicsText
                .split(',')
                .map((t) => t.trim())
                .where((t) => t.isNotEmpty)
                .toList()
          : <String>[];

      final lessonTopic = LessonTopicsModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        teacherId: context.read<AuthProvider>().currentUser!.id,
        teacherName: context.read<AuthProvider>().currentUser!.name,
        educationLevel: level,
        grade: grade,
        section: section,
        subject: subjectName,
        topics: topics,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // استخدام الحفظ المحسن
      final success = await performanceService.saveDataOptimized(
        collection: 'lesson_topics',
        docId: lessonTopic.id,
        data: lessonTopic.toFirestore(),
        cacheKey: 'topics_${lessonTopic.teacherId}',
      );

      if (success) {
        // تحديث البيانات المحلية
        await provider.saveLessonTopics(lessonTopic);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إضافة المادة ومواضيع الدروس بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('فشل في حفظ البيانات');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إضافة المادة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showEditSubjectDialog(LessonTopicsModel lessonTopic) {
    final subjectController = TextEditingController(text: lessonTopic.subject);
    final topicsController = TextEditingController(
      text: lessonTopic.topics.join(', '),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل المادة ومواضيع الدروس'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'اسم المادة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: topicsController,
                decoration: const InputDecoration(
                  labelText: 'مواضيع الدروس (مفصولة بفاصلة)',
                  border: OutlineInputBorder(),
                  hintText: 'مثال: الدرس الأول, الدرس الثاني, الدرس الثالث',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (subjectController.text.isNotEmpty) {
                Navigator.of(context).pop();
                _updateSubject(
                  lessonTopic,
                  subjectController.text.trim(),
                  topicsController.text.trim(),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateSubject(
    LessonTopicsModel lessonTopic,
    String newSubjectName,
    String newTopicsText,
  ) async {
    try {
      final provider = context.read<TeacherSetupProvider>();

      // تحويل النص إلى قائمة مواضيع
      final newTopics = newTopicsText.isNotEmpty
          ? newTopicsText
                .split(',')
                .map((t) => t.trim())
                .where((t) => t.isNotEmpty)
                .toList()
          : <String>[];

      final updatedLessonTopic = lessonTopic.copyWith(
        subject: newSubjectName,
        topics: newTopics,
        updatedAt: DateTime.now(),
      );

      await provider.saveLessonTopics(updatedLessonTopic);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث المادة ومواضيع الدروس بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحديث المادة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteSubjectConfirmation(LessonTopicsModel lessonTopic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف مادة "${lessonTopic.subject}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteSubject(lessonTopic);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showAddTopicDialog(LessonTopicsModel lessonTopic) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة موضوع درس'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'موضوع الدرس',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.of(context).pop();
                _addTopicToSubject(lessonTopic, controller.text.trim());
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showEditTopicDialog(
    LessonTopicsModel lessonTopic,
    int index,
    String currentTopic,
  ) {
    final controller = TextEditingController(text: currentTopic);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل موضوع الدرس'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'موضوع الدرس',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.of(context).pop();
                _updateTopicInSubject(
                  lessonTopic,
                  index,
                  controller.text.trim(),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSubject(LessonTopicsModel lessonTopic) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      await provider.deleteLessonTopics(lessonTopic.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف المادة بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في حذف المادة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _addTopicToSubject(
    LessonTopicsModel lessonTopic,
    String topic,
  ) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final updatedLessonTopic = lessonTopic.addTopic(topic);
      await provider.saveLessonTopics(updatedLessonTopic);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إضافة الموضوع بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في إضافة الموضوع: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateTopicInSubject(
    LessonTopicsModel lessonTopic,
    int index,
    String newTopic,
  ) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final updatedLessonTopic = lessonTopic.updateTopic(index, newTopic);
      await provider.saveLessonTopics(updatedLessonTopic);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث الموضوع بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحديث الموضوع: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteTopicFromSubject(
    LessonTopicsModel lessonTopic,
    int index,
  ) async {
    try {
      final provider = context.read<TeacherSetupProvider>();
      final updatedLessonTopic = lessonTopic.removeTopic(
        lessonTopic.topics[index],
      );
      await provider.saveLessonTopics(updatedLessonTopic);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف الموضوع بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في حذف الموضوع: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
