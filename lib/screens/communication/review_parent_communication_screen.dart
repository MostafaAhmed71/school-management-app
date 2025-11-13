import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/parent_communication_model.dart';
import '../../providers/parent_communication_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../services/unified_parent_communication_export_service.dart';
import 'communication_report_view_screen.dart';

/// شاشة مراجعة واعتماد تقارير التواصل مع أولياء الأمور
class ReviewParentCommunicationScreen extends StatefulWidget {
  const ReviewParentCommunicationScreen({super.key});

  @override
  State<ReviewParentCommunicationScreen> createState() =>
      _ReviewParentCommunicationScreenState();
}

class _ReviewParentCommunicationScreenState
    extends State<ReviewParentCommunicationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _rejectionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // جلب التقارير عند تحميل الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<ParentCommunicationProvider>(context, listen: false);
      provider.loadPendingCommunications();
      provider.loadAllCommunications();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _rejectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'مراجعة تقارير التواصل',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(
              icon: Icon(Icons.pending_actions),
              text: 'المعلقة للمراجعة',
            ),
            Tab(
              icon: Icon(Icons.list_alt),
              text: 'جميع التقارير',
            ),
          ],
        ),
      ),
      body: Consumer<ParentCommunicationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage!,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.clearError();
                      provider.loadPendingCommunications();
                      provider.loadAllCommunications();
                    },
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPendingTab(provider),
              _buildAllTab(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPendingTab(ParentCommunicationProvider provider) {
    final pendingCommunications = provider.pendingCommunications;

    if (pendingCommunications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.green,
            ),
            SizedBox(height: 16),
            Text(
              'لا توجد تقارير معلقة للمراجعة',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'جميع التقارير تم مراجعتها',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pendingCommunications.length,
      itemBuilder: (context, index) {
        final communication = pendingCommunications[index];
        return _buildCommunicationCard(communication, provider,
            isPending: true);
      },
    );
  }

  Widget _buildAllTab(ParentCommunicationProvider provider) {
    final allCommunications = provider.allCommunications;

    if (allCommunications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'لا توجد تقارير',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: allCommunications.length,
      itemBuilder: (context, index) {
        final communication = allCommunications[index];
        return _buildCommunicationCard(communication, provider,
            isPending: false);
      },
    );
  }

  Widget _buildCommunicationCard(
    ParentCommunicationModel communication,
    ParentCommunicationProvider provider, {
    required bool isPending,
  }) {
    return Card(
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
            // Header with status
            Row(
              children: [
                Expanded(
                  child: Text(
                    communication.studentName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: communication.statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: communication.statusColor,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    communication.statusArabic,
                    style: TextStyle(
                      color: communication.statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Communication details
            _buildDetailRow('المعلم', communication.teacherName),
            _buildDetailRow('الصف', communication.classGrade),
            _buildDetailRow('التاريخ',
                '${communication.communicationDate.day}/${communication.communicationDate.month}/${communication.communicationDate.year}'),
            _buildDetailRow('السبب', communication.reasonArabic),
            _buildDetailRow('الطريقة', communication.methodArabic),
            _buildDetailRow('المبادر', communication.initiatorArabic),

            const SizedBox(height: 12),

            // Goal and notes
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الهدف من التواصل:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(communication.communicationGoal),
                  const SizedBox(height: 8),
                  const Text(
                    'الملاحظة:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(communication.notes),
                ],
              ),
            ),

            // Action buttons for all reports (المدير يمكنه تصدير أي تقرير)
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewReport(communication),
                    icon: const Icon(Icons.visibility),
                    label: const Text('عرض التفاصيل'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _exportReport(communication),
                    icon: const Icon(Icons.download),
                    label: const Text('تصدير'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Action buttons for pending communications
            if (isPending &&
                communication.status == CommunicationStatus.submitted) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () => _rejectCommunication(communication, provider),
                      icon: const Icon(Icons.close),
                      label: const Text('رفض'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () =>
                              _approveCommunication(communication, provider),
                      icon: const Icon(Icons.check),
                      label: const Text('اعتماد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // Show rejection reason if rejected
            if (communication.status == CommunicationStatus.rejected &&
                communication.rejectionReason != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'سبب الرفض:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      communication.rejectionReason!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],

            // Show approval info if approved
            if (communication.status == CommunicationStatus.approved &&
                communication.approvedByName != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[300]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'معتمد من: ${communication.approvedByName}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveCommunication(
    ParentCommunicationModel communication,
    ParentCommunicationProvider provider,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) {
      _showErrorSnackBar('خطأ في المصادقة');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الاعتماد'),
        content: Text(
            'هل أنت متأكد من اعتماد تقرير التواصل للطالب "${communication.studentName}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('اعتماد'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await provider.approveCommunication(
        communication.id,
        user.id,
        user.name.isNotEmpty
            ? user.name
            : (user.email.isNotEmpty ? user.email : 'المدير'),
      );

      if (success) {
        _showSuccessSnackBar('تم اعتماد التقرير بنجاح');
      } else {
        _showErrorSnackBar(provider.errorMessage ?? 'فشل في اعتماد التقرير');
      }
    }
  }

  Future<void> _rejectCommunication(
    ParentCommunicationModel communication,
    ParentCommunicationProvider provider,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('رفض التقرير'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                'سبب رفض تقرير التواصل للطالب "${communication.studentName}":'),
            const SizedBox(height: 16),
            TextField(
              controller: _rejectionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'اكتب سبب الرفض...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _rejectionController.clear();
              Navigator.pop(context);
            },
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = _rejectionController.text.trim();
              if (reason.isNotEmpty) {
                Navigator.pop(context, reason);
                _rejectionController.clear();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('رفض'),
          ),
        ],
      ),
    );

    if (reason != null && reason.isNotEmpty) {
      final success = await provider.rejectCommunication(
        communication.id,
        reason,
      );

      if (success) {
        _showSuccessSnackBar('تم رفض التقرير');
      } else {
        _showErrorSnackBar(provider.errorMessage ?? 'فشل في رفض التقرير');
      }
    }
  }

  void _viewReport(ParentCommunicationModel communication) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommunicationReportViewScreen(
          communication: communication,
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// تصدير تقرير التواصل (للمدير - يمكن تصدير أي تقرير)
  Future<void> _exportReport(ParentCommunicationModel communication) async {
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
          .exportParentCommunicationReport(communication);

      if (!success) {
        throw Exception('فشل في تصدير التقرير');
      }

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      // إظهار رسالة نجاح
      if (mounted) {
        _showSuccessSnackBar('تم تصدير التقرير بنجاح');
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      // إظهار رسالة خطأ
      if (mounted) {
        _showErrorSnackBar('خطأ في تصدير التقرير: $e');
      }
    }
  }
}
