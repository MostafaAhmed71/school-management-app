import 'package:flutter/material.dart';
import '../../models/parent_communication_model.dart';
import '../../services/unified_parent_communication_export_service.dart';
import '../../utils/app_theme.dart';

/// شاشة عرض تقرير التواصل مع إمكانية التصدير
class CommunicationReportViewScreen extends StatefulWidget {
  final ParentCommunicationModel communication;

  const CommunicationReportViewScreen({
    super.key,
    required this.communication,
  });

  @override
  State<CommunicationReportViewScreen> createState() =>
      _CommunicationReportViewScreenState();
}

class _CommunicationReportViewScreenState
    extends State<CommunicationReportViewScreen> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عرض التقرير'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _isExporting ? null : _exportAsScreenshot,
            tooltip: 'تصدير كصورة',
          ),
          IconButton(
            icon: const Icon(Icons.text_snippet),
            onPressed: _isExporting ? null : _exportWithTemplate,
            tooltip: 'تصدير كملف نصي',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: RepaintBoundary(
          key: _repaintBoundaryKey,
          child: _buildReportContent(),
        ),
      ),
      floatingActionButton: _isExporting
          ? const CircularProgressIndicator()
          : FloatingActionButton.extended(
              onPressed: _exportWithTemplate,
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.download, color: Colors.white),
              label: const Text('تصدير التقرير',
                  style: TextStyle(color: Colors.white)),
            ),
    );
  }

  Widget _buildReportContent() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس التقرير
          _buildReportHeader(),
          const SizedBox(height: 24),

          // معلومات الطالب
          _buildStudentInfo(),
          const SizedBox(height: 20),

          // تفاصيل التواصل
          _buildCommunicationDetails(),
          const SizedBox(height: 20),

          // الهدف والملاحظات
          _buildGoalAndNotes(),
          const SizedBox(height: 20),

          // حالة التقرير
          _buildReportStatus(),
          const SizedBox(height: 20),

          // معلومات إضافية
          _buildAdditionalInfo(),
        ],
      ),
    );
  }

  Widget _buildReportHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Column(
            children: [
              Text(
                'متوسطة وثانوية نخبة الشمال برفحاء',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'تقرير التواصل مع ولي الأمر',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudentInfo() {
    return _buildSection(
      title: 'معلومات الطالب',
      icon: Icons.person,
      children: [
        _buildInfoRow('اسم الطالب', widget.communication.studentName),
        _buildInfoRow('الصف/الفصل', widget.communication.classGrade),
        _buildInfoRow('الفصل الدراسي', widget.communication.semester),
      ],
    );
  }

  Widget _buildCommunicationDetails() {
    return _buildSection(
      title: 'تفاصيل التواصل',
      icon: Icons.chat,
      children: [
        _buildInfoRow('تاريخ التواصل',
            _formatDate(widget.communication.communicationDate)),
        _buildInfoRow('سبب التواصل', widget.communication.reasonArabic),
        if (widget.communication.customReason != null)
          _buildInfoRow('السبب المخصص', widget.communication.customReason!),
        _buildInfoRow('طريقة التواصل', widget.communication.methodArabic),
        if (widget.communication.customMethod != null)
          _buildInfoRow('الطريقة المخصصة', widget.communication.customMethod!),
        _buildInfoRow('من قام بالتواصل', widget.communication.initiatorArabic),
        if (widget.communication.customInitiator != null)
          _buildInfoRow(
              'المبادر المخصص', widget.communication.customInitiator!),
      ],
    );
  }

  Widget _buildGoalAndNotes() {
    return Column(
      children: [
        _buildSection(
          title: 'الهدف من التواصل',
          icon: Icons.flag,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                widget.communication.communicationGoal,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          title: 'الملاحظات',
          icon: Icons.note,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                widget.communication.notes,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReportStatus() {
    return _buildSection(
      title: 'حالة التقرير',
      icon: Icons.info,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: widget.communication.statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: widget.communication.statusColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.circle,
                color: widget.communication.statusColor,
                size: 12,
              ),
              const SizedBox(width: 8),
              Text(
                widget.communication.statusArabic,
                style: TextStyle(
                  color: widget.communication.statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfo() {
    return _buildSection(
      title: 'معلومات إضافية',
      icon: Icons.info_outline,
      children: [
        _buildInfoRow('اسم المعلم', widget.communication.teacherName),
        if (widget.communication.otherPersonName != null)
          _buildInfoRow('اسم آخر', widget.communication.otherPersonName!),
        _buildInfoRow(
            'تاريخ الإنشاء', _formatDate(widget.communication.createdAt)),
        _buildInfoRow('آخر تحديث', _formatDate(widget.communication.updatedAt)),
        if (widget.communication.approvedByName != null)
          _buildInfoRow('معتمد من', widget.communication.approvedByName!),
        if (widget.communication.approvedAt != null)
          _buildInfoRow(
              'تاريخ الاعتماد', _formatDate(widget.communication.approvedAt!)),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.primaryColor, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _exportAsScreenshot() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final success = await UnifiedParentCommunicationExportService
          .exportParentCommunicationReport(
        widget.communication,
        repaintBoundaryKey: _repaintBoundaryKey,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تصدير التقرير بنجاح'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        _showErrorSnackBar('فشل في تصدير التقرير');
      }
    } catch (e) {
      _showErrorSnackBar('حدث خطأ أثناء التصدير: $e');
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  Future<void> _exportWithTemplate() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final success = await UnifiedParentCommunicationExportService
          .exportParentCommunicationReport(
        widget.communication,
        repaintBoundaryKey: _repaintBoundaryKey,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تصدير التقرير كملف نصي بنجاح'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        _showErrorSnackBar('فشل في تصدير التقرير كملف نصي');
      }
    } catch (e) {
      _showErrorSnackBar('حدث خطأ أثناء التصدير: $e');
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
