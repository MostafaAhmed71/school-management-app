import 'package:flutter/material.dart';
import '../models/homework_model.dart';
import '../models/aggregated_homework_model.dart';
import '../services/professional_homework_export_service.dart';
import '../utils/unified_design_system.dart';
import '../utils/helpers.dart';

/// Dialog شامل لعرض تفاصيل الواجب مع إمكانية التصدير
class HomeworkDetailDialog extends StatelessWidget {
  final HomeworkModel homework;

  const HomeworkDetailDialog({
    super.key,
    required this.homework,
  });

  /// عرض dialog تفاصيل الواجب
  static void show(BuildContext context, HomeworkModel homework) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => HomeworkDetailDialog(homework: homework),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 500,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header مع معلومات المادة
            _buildHeader(context),

            // محتوى التفاصيل
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoSection(),
                    const SizedBox(height: 20),
                    _buildHomeworkContent(),
                    const SizedBox(height: 20),
                    _buildMetadataSection(),
                  ],
                ),
              ),
            ),

            // Action buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  /// Header مع معلومات المادة والمعلم
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            UnifiedDesignSystem.primaryColor,
            UnifiedDesignSystem.primaryColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      homework.subject,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      homework.teacherName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// قسم المعلومات الأساسية
  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            'المرحلة التعليمية',
            homework.educationLevelArabic,
            Icons.school,
          ),
          const Divider(height: 20),
          _buildInfoRow(
            'الصف والشعبة',
            '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)} - ${homework.sectionsText}',
            Icons.class_,
          ),
          const Divider(height: 20),
          _buildInfoRow(
            'موضوع الدرس',
            homework.lessonTopic,
            Icons.topic,
          ),
          const Divider(height: 20),
          _buildInfoRow(
            'رقم الصفحة',
            homework.pageNumber?.toString() ?? 'غير محدد',
            Icons.bookmark,
          ),
          const Divider(height: 20),
          _buildInfoRow(
            'التاريخ',
            homework.formattedDate,
            Icons.calendar_today,
          ),
        ],
      ),
    );
  }

  /// صف معلومة واحدة
  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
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
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// قسم محتوى الواجب
  Widget _buildHomeworkContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: UnifiedDesignSystem.primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.assignment_outlined,
                color: UnifiedDesignSystem.primaryColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'محتوى الواجب',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: UnifiedDesignSystem.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              homework.homeworkText,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// قسم البيانات الإضافية
  Widget _buildMetadataSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.orange,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'معلومات إضافية',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMetadataRow('تاريخ الرفع', homework.formattedUploadTime),
          _buildMetadataRow('وقت الرفع التفصيلي', homework.detailedUploadTime),
          _buildMetadataRow('معرف الواجب', homework.id ?? 'غير محدد'),
        ],
      ),
    );
  }

  /// صف بيانات إضافية
  Widget _buildMetadataRow(String label, String value) {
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
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.orange,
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

  /// أزرار الإجراءات
  Widget _buildActionButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
              label: const Text('إغلاق'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _exportHomework(context),
              icon: const Icon(Icons.download),
              label: const Text('تصدير احترافي'),
              style: ElevatedButton.styleFrom(
                backgroundColor: UnifiedDesignSystem.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// تصدير الواجب بالتنسيق الاحترافي
  Future<void> _exportHomework(BuildContext context) async {
    try {
      // إظهار loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري تصدير الواجب...'),
            ],
          ),
        ),
      );

      // تحويل الواجب الواحد إلى AggregatedHomework للتصدير الاحترافي
      final aggregated = AggregatedHomework(
        classKey:
            '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)}_${homework.sectionsText}',
        educationLevel: homework.educationLevel,
        grade: homework.grade,
        section: homework.sectionsText,
        aggregationDate: homework.date,
        homeworks: [homework],
      );

      // تصدير باستخدام الخدمة الاحترافية
      await ProfessionalHomeworkExportService.exportHomeworksProfessionally(
          aggregated);

      // إغلاق loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // إظهار رسالة نجاح
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text('تم تصدير واجب ${homework.subject} بنجاح'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // إغلاق dialog التفاصيل
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // إغلاق loading dialog في حالة الخطأ
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // إظهار رسالة خطأ
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Text('خطأ في تصدير الواجب: $e'),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }
}
