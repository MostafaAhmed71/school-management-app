import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/aggregated_homework_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/homework_aggregation_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/homework_detail_dialog.dart';

/// شاشة عرض الواجبات المجمعة حسب الفصل
class AggregatedHomeworkListScreen extends StatefulWidget {
  const AggregatedHomeworkListScreen({super.key});

  @override
  State<AggregatedHomeworkListScreen> createState() =>
      _AggregatedHomeworkListScreenState();
}

class _AggregatedHomeworkListScreenState
    extends State<AggregatedHomeworkListScreen> {
  final HomeworkAggregationService _homeworkService =
      HomeworkAggregationService.instance;
  List<AggregatedHomework> _aggregatedHomeworks = [];
  bool _isLoading = false;
  String _searchQuery = '';
  DateTime _selectedDate = DateTime.now();
  EducationLevel? _selectedLevel;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadAggregatedHomeworks();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAggregatedHomeworks() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser!;
      List<AggregatedHomework> homeworks;
      if (user.role == UserRole.deputy) {
        // الوكيل يرى مرحلته فقط
        homeworks = await _homeworkService.aggregateHomeworksByLevel(
          educationLevel: user.educationLevel!,
          date: _selectedDate,
        );
      } else if (user.role == UserRole.principal) {
        // المدير يرى المرحلة المختارة أو جميع المراحل
        if (_selectedLevel != null) {
          homeworks = await _homeworkService.aggregateHomeworksByLevel(
            educationLevel: _selectedLevel!,
            date: _selectedDate,
          );
        } else {
          homeworks = await _homeworkService.aggregateAllHomeworks(
            date: _selectedDate,
          );
        }
      } else {
        // المعلم لا يحتاج لهذه الشاشة
        homeworks = [];
      }
      if (mounted) {
        setState(() {
          _aggregatedHomeworks = homeworks;
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل الواجبات: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<AggregatedHomework> get _filteredHomeworks {
    return _homeworkService.searchAggregatedHomeworks(
        _aggregatedHomeworks, _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('واجبات الفصول'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showDatePicker,
            icon: const Icon(Icons.calendar_today),
            tooltip: 'اختيار التاريخ',
          ),
          if (user.role == UserRole.principal)
            IconButton(
              onPressed: _showLevelFilter,
              icon: const Icon(Icons.filter_list),
              tooltip: 'تصفية المرحلة',
            ),
        ],
      ),
      body: Column(
        children: [
          // عرض التاريخ المختار
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withValues(alpha: 0.8)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'واجبات يوم: ${Helpers.formatDate(_selectedDate)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_selectedDate.day != DateTime.now().day ||
                    _selectedDate.month != DateTime.now().month ||
                    _selectedDate.year != DateTime.now().year)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedDate = DateTime.now();
                      });
                      _loadAggregatedHomeworks();
                    },
                    icon:
                        const Icon(Icons.today, color: Colors.white, size: 16),
                    label: const Text(
                      'اليوم',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                    ),
                  ),
              ],
            ),
          ),
          // شريط البحث المحسن
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'البحث في الواجبات...',
                prefixIcon:
                    const Icon(Icons.search, color: AppTheme.primaryColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // معلومات التاريخ والمرحلة المحسنة
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.date_range, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'التاريخ: ${Helpers.formatDate(_selectedDate)}',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_selectedLevel != null) ...[
                  const SizedBox(width: 16),
                  const Icon(Icons.school, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'المرحلة: ${Helpers.getEducationLevelArabic(_selectedLevel!)}',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 8),

          // قائمة الواجبات المجمعة
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredHomeworks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.assignment_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'لا توجد واجبات للتاريخ المحدد',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'حاول تغيير التاريخ أو المرحلة الدراسية',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAggregatedHomeworks,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredHomeworks.length,
                          itemBuilder: (context, index) {
                            final aggregated = _filteredHomeworks[index];
                            return _AggregatedHomeworkCard(
                              aggregatedHomework: aggregated,
                              onTap: () => _viewHomeworkDetails(aggregated),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadAggregatedHomeworks,
        backgroundColor: AppTheme.primaryColor,
        tooltip: 'تحديث الواجبات',
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  void _showDatePicker() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
      _loadAggregatedHomeworks();
    }
  }

  void _showLevelFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'اختيار المرحلة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('جميع المراحل'),
              leading: Radio<EducationLevel?>(
                value: null,
                groupValue: _selectedLevel,
                activeColor: AppTheme.primaryColor,
                onChanged: (value) {
                  setState(() => _selectedLevel = value);
                  Navigator.pop(context);
                  _loadAggregatedHomeworks();
                },
              ),
            ),
            ...EducationLevel.values.map((level) => ListTile(
                  title: Text(Helpers.getEducationLevelArabic(level)),
                  leading: Radio<EducationLevel?>(
                    value: level,
                    groupValue: _selectedLevel,
                    activeColor: AppTheme.primaryColor,
                    onChanged: (value) {
                      setState(() => _selectedLevel = value);
                      Navigator.pop(context);
                      _loadAggregatedHomeworks();
                    },
                  ),
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _viewHomeworkDetails(AggregatedHomework aggregated) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            _HomeworkDetailsScreen(aggregatedHomework: aggregated),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.ease;
          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }
}

/// بطاقة عرض الواجبات المجمعة المحسنة
class _AggregatedHomeworkCard extends StatelessWidget {
  final AggregatedHomework aggregatedHomework;
  final VoidCallback onTap;

  const _AggregatedHomeworkCard({
    required this.aggregatedHomework,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان الفصل
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        const Icon(Icons.class_, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      aggregatedHomework.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: aggregatedHomework.hasHomeworks
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          aggregatedHomework.hasHomeworks
                              ? Icons.assignment_turned_in
                              : Icons.assignment_late,
                          size: 16,
                          color: aggregatedHomework.hasHomeworks
                              ? Colors.green[700]
                              : Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${aggregatedHomework.homeworkCount} واجب',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: aggregatedHomework.hasHomeworks
                                ? Colors.green[700]
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (aggregatedHomework.hasHomeworks) ...[
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // المواد
                Row(
                  children: [
                    const Icon(Icons.subject, color: Colors.grey, size: 16),
                    const SizedBox(width: 6),
                    const Text(
                      'المواد:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: aggregatedHomework.uniqueSubjects
                            .map((subject) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    subject,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue[700],
                                        fontWeight: FontWeight.w500),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // المعلمين
                Row(
                  children: [
                    const Icon(Icons.person, color: Colors.grey, size: 16),
                    const SizedBox(width: 6),
                    const Text(
                      'المعلمين:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        aggregatedHomework.uniqueTeachers.join(', '),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[400]),
                    const SizedBox(width: 8),
                    Text(
                      'لا توجد واجبات لهذا الفصل',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// شاشة تفاصيل الواجبات
class _HomeworkDetailsScreen extends StatelessWidget {
  final AggregatedHomework aggregatedHomework;

  const _HomeworkDetailsScreen({required this.aggregatedHomework});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(aggregatedHomework.displayName),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: aggregatedHomework.hasHomeworks
          ? ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: aggregatedHomework.homeworks.length,
              itemBuilder: (context, index) {
                final homework = aggregatedHomework.homeworks[index];
                return GestureDetector(
                  onTap: () {
                    // Use WidgetsBinding to ensure dialog is shown after build cycle
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      // Show homework details when clicked
                      HomeworkDetailDialog.show(context, homework);
                    });
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // عنوان المادة
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.book,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  homework.subject,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          const Divider(height: 1),
                          const SizedBox(height: 16),

                          // تفاصيل الواجب
                          _buildDetailRow(
                            icon: Icons.topic,
                            title: 'الموضوع',
                            value: homework.lessonTopic,
                          ),

                          const SizedBox(height: 12),

                          _buildDetailRow(
                            icon: Icons.bookmark,
                            title: 'الصفحة',
                            value:
                                homework.pageNumber?.toString() ?? 'غير محدد',
                          ),

                          const SizedBox(height: 12),

                          _buildDetailRow(
                            icon: Icons.description,
                            title: 'الواجب',
                            value: homework.homeworkText,
                          ),

                          const SizedBox(height: 12),

                          _buildDetailRow(
                            icon: Icons.person,
                            title: 'المعلم',
                            value: homework.teacherName,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.assignment_late,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'لا توجد واجبات لهذا الفصل',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 18,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[800],
            ),
          ),
        ),
      ],
    );
  }
}
