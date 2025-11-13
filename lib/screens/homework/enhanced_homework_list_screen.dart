import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/homework_model.dart';
import '../../models/user_model.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../widgets/export_options.dart';
import '../../widgets/homework_detail_dialog.dart';

class EnhancedHomeworkListScreen extends StatefulWidget {
  const EnhancedHomeworkListScreen({super.key});

  @override
  State<EnhancedHomeworkListScreen> createState() =>
      _EnhancedHomeworkListScreenState();
}

class _EnhancedHomeworkListScreenState
    extends State<EnhancedHomeworkListScreen> {
  EducationLevel? _selectedLevel;
  int? _selectedGrade;
  String? _selectedSection;
  DateTime? _selectedDate;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadHomeworks();
  }

  void _loadHomeworks() {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null) {
      switch (user.role) {
        case UserRole.teacher:
          // Teachers see only their own homeworks
          homeworkProvider.loadTeacherHomeworks(user.id);
          break;
        case UserRole.deputy:
          // Deputies see homeworks for their education level only
          if (user.educationLevel != null) {
            homeworkProvider.loadHomeworksByEducationLevel(
              user.educationLevel!,
              currentUser: user,
            );
          }
          break;
        case UserRole.principal:
          // Principals see all homeworks
          homeworkProvider.loadAllHomeworks(currentUser: user);
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'إدارة الواجبات',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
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
          // شريط البحث والتصفية المبسط
          _buildSimpleFilterBar(),

          // قائمة الواجبات
          Expanded(
            child: _buildHomeworksList(),
          ),
        ],
      ),
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;

          // فقط المعلمون يمكنهم إضافة واجبات
          if (user?.role != UserRole.teacher) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton.extended(
            heroTag: "enhanced_homework_fab",
            onPressed: () {
              Navigator.pushNamed(context, '/create_homework');
            },
            backgroundColor: UnifiedDesignSystem.primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('إضافة واجب'),
          );
        },
      ),
    );
  }

  Widget _buildSimpleFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // شريط البحث
          TextField(
            decoration: InputDecoration(
              hintText: 'البحث في الواجبات...',
              prefixIcon: const Icon(Icons.search, color: Colors.black),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.black),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 12),

          // مرشحات مبسطة في صف واحد
          Row(
            children: [
              // المرحلة التعليمية
              Expanded(
                flex: 2,
                child: _buildCompactDropdown<EducationLevel>(
                  value: _selectedLevel,
                  hint: 'المرحلة',
                  items: EducationLevel.values.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(Helpers.getEducationLevelArabic(level)),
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
              const SizedBox(width: 8),

              // الصف
              if (_selectedLevel != null) ...[
                Expanded(
                  child: _buildCompactDropdown<int>(
                    value: _selectedGrade,
                    hint: 'الصف',
                    items: _getGradesForLevel(_selectedLevel!).map((grade) {
                      return DropdownMenuItem(
                        value: grade,
                        child: Text(
                            Helpers.getGradeArabic(grade, _selectedLevel!)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedGrade = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // الفصل
              Expanded(
                child: _buildCompactDropdown<String>(
                  value: _selectedSection,
                  hint: 'الفصل',
                  items: ['أ', 'ب', 'ج', 'د', 'هـ'].map((section) {
                    return DropdownMenuItem(
                      value: section,
                      child: Text(section),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSection = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),

              // زر مسح المرشحات
              IconButton(
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear_all),
                tooltip: 'مسح المرشحات',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.grey[100],
                  foregroundColor: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(
            hint,
            style: UnifiedDesignSystem.bodyMedium.copyWith(
              color: Colors.grey[600],
            ),
          ),
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          style: UnifiedDesignSystem.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildHomeworksList() {
    return Selector<
        HomeworkProvider,
        ({
          bool isLoading,
          String? errorMessage,
          List<HomeworkModel> homeworks
        })>(
      selector: (context, provider) => (
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        homeworks: provider.homeworks,
      ),
      builder: (context, data, child) {
        if (data.isLoading) {
          return UnifiedDesignSystem.buildLoadingIndicator(
            message: 'جاري تحميل الواجبات...',
          );
        }

        if (data.errorMessage != null) {
          return UnifiedDesignSystem.buildErrorState(
            message: data.errorMessage!,
            onRetry: _loadHomeworks,
          );
        }

        final filteredHomeworks = _getFilteredHomeworks();

        if (filteredHomeworks.isEmpty) {
          return UnifiedDesignSystem.buildEmptyStateEnhanced(
            icon: Icons.assignment,
            title: 'لا توجد واجبات',
            message: 'لا توجد واجبات تطابق المرشحات المحددة',
            iconColor: Colors.grey[400],
          );
        }

        // تجميع الواجبات حسب الفصل
        final groupedHomeworks = _groupHomeworksByClass(filteredHomeworks);

        return ListView.builder(
          padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
          itemCount: groupedHomeworks.length,
          itemBuilder: (context, index) {
            final entry = groupedHomeworks.entries.elementAt(index);
            final classKey = entry.key;
            final homeworks = entry.value;

            return _buildClassCard(classKey, homeworks);
          },
        );
      },
    );
  }

  Widget _buildClassCard(String classKey, List<HomeworkModel> homeworks) {
    final parts = classKey.split('_');
    final displayName =
        parts.length >= 3 ? '${parts[0]} ${parts[1]} (${parts[2]})' : classKey;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        title: Text(
          displayName,
          style: UnifiedDesignSystem.headingSmall,
        ),
        subtitle: Text(
          '${homeworks.length} واجب',
          style: UnifiedDesignSystem.bodyMedium,
        ),
        leading: CircleAvatar(
          backgroundColor: UnifiedDesignSystem.primaryColor,
          child: Text(
            '${homeworks.length}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        children:
            homeworks.map((homework) => _buildHomeworkTile(homework)).toList(),
      ),
    );
  }

  Widget _buildHomeworkTile(HomeworkModel homework) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.currentUser;
        final isPrincipal = user?.role == UserRole.principal;

        return ListTile(
          title: Text(homework.subject),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('📖 ${homework.lessonTopic}'),
              Text(homework.pageNumber != null
                  ? '📄 صفحة ${homework.pageNumber}'
                  : '📄 بدون صفحة'),
              Text('👨‍🏫 ${homework.teacherName}'),
              Text('📅 ${Helpers.formatDate(homework.date)}'),
              if (isPrincipal) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.upload_outlined,
                      size: 14,
                      color: UnifiedDesignSystem.primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'رُفع: ${homework.formattedUploadTime}',
                      style: const TextStyle(
                        color: UnifiedDesignSystem.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${homework.detailedUploadTime})',
                      style: TextStyle(
                        color: UnifiedDesignSystem.primaryColor
                            .withValues(alpha: 0.7),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          trailing: Chip(
            label: Text(homework.sectionsText),
            backgroundColor:
                UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
          ),
          onTap: () {
            // Debug: Check if tap is detected
            print('Enhanced homework tile tapped: ${homework.subject}');
            // Use WidgetsBinding to ensure dialog is shown after build cycle
            WidgetsBinding.instance.addPostFrameCallback((_) {
              try {
                HomeworkDetailDialog.show(context, homework);
              } catch (e) {
                print('Error showing dialog: $e');
                // Fallback: show simple dialog
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('تفاصيل الواجب'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('المادة: ${homework.subject}'),
                        Text('المعلم: ${homework.teacherName}'),
                        Text('الموضوع: ${homework.lessonTopic}'),
                        Text(homework.pageNumber != null
                            ? 'الصفحة: ${homework.pageNumber}'
                            : 'الصفحة: غير محدد'),
                        Text(
                            'التاريخ: ${homework.date.toString().split(' ')[0]}'),
                        const SizedBox(height: 10),
                        const Text('الواجب:'),
                        Text(homework.homeworkText),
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
        );
      },
    );
  }

  List<HomeworkModel> _getFilteredHomeworks() {
    final homeworkProvider =
        Provider.of<HomeworkProvider>(context, listen: false);
    var homeworks = homeworkProvider.homeworks;

    // تطبيق المرشحات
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

    if (_selectedDate != null) {
      homeworks = homeworks
          .where((hw) =>
              hw.date.year == _selectedDate!.year &&
              hw.date.month == _selectedDate!.month &&
              hw.date.day == _selectedDate!.day)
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

  Map<String, List<HomeworkModel>> _groupHomeworksByClass(
      List<HomeworkModel> homeworks) {
    final Map<String, List<HomeworkModel>> grouped = {};

    for (final homework in homeworks) {
      for (final section in homework.sections) {
        final key =
            '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)}_$section';
        grouped.putIfAbsent(key, () => []).add(homework);
      }
    }

    return grouped;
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
      _selectedDate = null;
      _searchQuery = '';
    });
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const ExportOptions(),
    );
  }
}
