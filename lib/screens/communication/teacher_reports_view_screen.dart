import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/parent_communication_model.dart';
import '../../providers/parent_communication_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../services/unified_parent_communication_export_service.dart';
import 'communication_report_view_screen.dart';

/// شاشة عرض التقارير للمعلم
class TeacherReportsViewScreen extends StatefulWidget {
  const TeacherReportsViewScreen({super.key});

  @override
  State<TeacherReportsViewScreen> createState() =>
      _TeacherReportsViewScreenState();
}

class _TeacherReportsViewScreenState extends State<TeacherReportsViewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedSemester = 'الكل';

  final List<String> _semesterOptions = ['الكل', 'الأول', 'الثاني', 'الثالث'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReports();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadReports() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user != null) {
      Provider.of<ParentCommunicationProvider>(context, listen: false)
          .loadTeacherCommunications(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'تقاريري',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Cairo',
          ),
          tabs: const [
            Tab(text: 'الكل', icon: Icon(Icons.list_alt_outlined)),
            Tab(text: 'مسودات', icon: Icon(Icons.drafts_outlined)),
            Tab(text: 'مرسلة', icon: Icon(Icons.send_outlined)),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildModernSearchAndFilters(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildReportsList('الكل'),
                _buildReportsList('مسودة'),
                _buildReportsList('مرسل'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Modern Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'البحث باسم الطالب...',
              hintStyle: TextStyle(
                fontFamily: 'Cairo',
                color: Colors.grey[500],
              ),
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
          const SizedBox(height: 12),

          // Modern Filters
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: UnifiedDesignSystem.backgroundColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSemester,
                    decoration: const InputDecoration(
                      labelText: 'الفصل الدراسي',
                      labelStyle: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                    items: _semesterOptions.map((semester) {
                      return DropdownMenuItem(
                        value: semester,
                        child: Text(
                          semester,
                          style: const TextStyle(fontFamily: 'Cairo'),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSemester = value!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _selectedSemester = 'الكل';
                  });
                },
                icon: const Icon(Icons.clear, size: 18),
                label: const Text(
                  'مسح',
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: UnifiedDesignSystem.textSecondary,
                  side: const BorderSide(
                    color: UnifiedDesignSystem.dividerColor,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportsList(String statusFilter) {
    return Consumer<ParentCommunicationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  'حدث خطأ: ${provider.errorMessage}',
                  style: TextStyle(color: Colors.red.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadReports,
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        final allReports = provider.teacherCommunications;
        final filteredReports = _filterReports(allReports, statusFilter);

        if (filteredReports.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inbox_outlined,
                    size: 48,
                    color: UnifiedDesignSystem.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  statusFilter == 'الكل'
                      ? 'لا توجد تقارير'
                      : 'لا توجد تقارير $statusFilter',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: UnifiedDesignSystem.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ابدأ بإنشاء تقرير جديد',
                  style: TextStyle(
                    fontSize: 14,
                    color: UnifiedDesignSystem.textSecondary,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadReports(),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: filteredReports.length,
            itemBuilder: (context, index) {
              final report = filteredReports[index];
              return _buildReportCard(report);
            },
          ),
        );
      },
    );
  }

  List<ParentCommunicationModel> _filterReports(
    List<ParentCommunicationModel> reports,
    String statusFilter,
  ) {
    return reports.where((report) {
      // فلترة حسب الحالة
      final bool statusMatch =
          statusFilter == 'الكل' || report.statusArabic == statusFilter;

      // فلترة حسب البحث
      final bool searchMatch = _searchQuery.isEmpty ||
          report.studentName.toLowerCase().contains(_searchQuery.toLowerCase());

      // فلترة حسب الفصل الدراسي
      final bool semesterMatch =
          _selectedSemester == 'الكل' || report.semester == _selectedSemester;

      return statusMatch && searchMatch && semesterMatch;
    }).toList();
  }

  Widget _buildReportCard(ParentCommunicationModel report) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _viewReport(report),
        borderRadius: BorderRadius.circular(16),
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
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: report.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      report.status == CommunicationStatus.approved
                          ? Icons.check_circle_outline
                          : report.status == CommunicationStatus.draft
                              ? Icons.drafts_outlined
                              : Icons.send_outlined,
                      color: report.statusColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.studentName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            color: UnifiedDesignSystem.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          report.classGrade,
                          style: const TextStyle(
                            fontSize: 14,
                            color: UnifiedDesignSystem.textSecondary,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: report.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: report.statusColor,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      report.statusArabic,
                      style: TextStyle(
                        color: report.statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Details
              _buildModernDetailRow(
                Icons.calendar_today_outlined,
                'التاريخ',
                _formatDate(report.communicationDate),
              ),
              const SizedBox(height: 12),
              _buildModernDetailRow(
                Icons.info_outline,
                'السبب',
                report.reasonArabic,
              ),
              const SizedBox(height: 12),
              _buildModernDetailRow(
                Icons.phone_outlined,
                'الطريقة',
                report.methodArabic,
              ),

              const SizedBox(height: 16),

              // Goal Preview
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color:
                      UnifiedDesignSystem.primaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.flag_outlined,
                          size: 18,
                          color: UnifiedDesignSystem.primaryColor,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'الهدف من التواصل:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: UnifiedDesignSystem.primaryColor,
                            fontSize: 14,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      report.communicationGoal.length > 100
                          ? '${report.communicationGoal.substring(0, 100)}...'
                          : report.communicationGoal,
                      style: const TextStyle(
                        fontSize: 14,
                        color: UnifiedDesignSystem.textSecondary,
                        fontFamily: 'Cairo',
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _viewReport(report),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text(
                        'عرض التفاصيل',
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: UnifiedDesignSystem.primaryColor,
                        side: const BorderSide(
                          color: UnifiedDesignSystem.primaryColor,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Export button for approved reports
                  if (report.status == CommunicationStatus.approved)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _exportReport(report),
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: const Text(
                          'تصدير',
                          style: TextStyle(fontFamily: 'Cairo'),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UnifiedDesignSystem.successColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  // Edit button for drafts
                  if (report.status == CommunicationStatus.draft)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _editReport(report),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text(
                          'تعديل',
                          style: TextStyle(fontFamily: 'Cairo'),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UnifiedDesignSystem.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: UnifiedDesignSystem.textHint,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: UnifiedDesignSystem.textSecondary,
              fontSize: 14,
              fontFamily: 'Cairo',
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: UnifiedDesignSystem.textPrimary,
              fontSize: 14,
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _viewReport(ParentCommunicationModel report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommunicationReportViewScreen(
          communication: report,
        ),
      ),
    );
  }

  void _editReport(ParentCommunicationModel report) {
    // TODO: إضافة شاشة تعديل التقرير
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ميزة التعديل قيد التطوير'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  /// تصدير تقرير التواصل (للمعلم - فقط التقارير المعتمدة)
  Future<void> _exportReport(ParentCommunicationModel report) async {
    // التحقق من أن التقرير معتمد
    if (report.status != CommunicationStatus.approved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يمكن تصدير التقارير المعتمدة فقط'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // إظهار مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // تصدير التقرير
      final success = await UnifiedParentCommunicationExportService
          .exportParentCommunicationReport(report);

      if (!success) {
        throw Exception('فشل في تصدير التقرير');
      }

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      // إظهار رسالة نجاح
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تصدير التقرير بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      // إظهار رسالة خطأ
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تصدير التقرير: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
