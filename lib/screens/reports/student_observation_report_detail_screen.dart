import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/student_observation_report_provider.dart';
import '../../models/student_observation_report_model.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../services/student_observation_export_service.dart';
import '../../screens/settings/hostinger_settings_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/foundation.dart' show kIsWeb;

class StudentObservationReportDetailScreen extends StatefulWidget {
  final String reportId;

  const StudentObservationReportDetailScreen({
    super.key,
    required this.reportId,
  });

  @override
  State<StudentObservationReportDetailScreen> createState() =>
      _StudentObservationReportDetailScreenState();
}

class _StudentObservationReportDetailScreenState
    extends State<StudentObservationReportDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() {
    final provider =
        Provider.of<StudentObservationReportProvider>(context, listen: false);
    provider.loadReport(widget.reportId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'تفاصيل التقرير',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Consumer<StudentObservationReportProvider>(
            builder: (context, provider, child) {
              final report = provider.selectedReport;
              if (report != null) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // زر التصدير (عندما تكون هناك ملاحظات مكتملة)
                    if (report.hasCompletedObservations)
                      IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () => _exportReport(report),
                        tooltip: 'تصدير التقرير',
                      ),
                    // زر إرسال عبر واتساب مع صورة التقرير
                    if (report.parentPhone != null &&
                        report.parentPhone!.isNotEmpty &&
                        report.hasCompletedObservations)
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () async {
                          // عرض مؤشر التحميل
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          try {
                            // تصدير ورفع التقرير (على الويب) أو حفظه (على Android/iOS)
                            final result = await StudentObservationExportService
                                .exportAndUploadStudentObservationReportProfessionally(
                                    report);

                            if (kIsWeb) {
                              // على الويب: استخدام رابط الصورة
                              if (result.isEmpty || !result.startsWith('http')) {
                                throw Exception('رابط الصورة غير صحيح: $result');
                              }

                              // إنشاء رسالة مع رابط الصورة
                              final requestedByName =
                                  report.requestedByName.isNotEmpty
                                      ? report.requestedByName
                                      : 'ولي الأمر';
                              final message = 'مرحباً $requestedByName،\n\n'
                                  'تم إكمال تقرير ملاحظات الطالب: ${report.studentName}\n\n'
                                  '📄 يمكنك الاطلاع على التقرير من خلال الرابط التالي:\n'
                                  '$result\n\n'
                                  'شكراً لكم';

                              // فتح الواتساب مع الرسالة
                              await openWhatsApp(report.parentPhone!, message);

                              // عرض رسالة نجاح
                              if (mounted) {
                                Helpers.showSnackBar(
                                  context,
                                  'تم فتح الواتساب. يرجى إرسال الرسالة.',
                                );
                              }
                            } else {
                              // على Android/iOS: استخدام share_plus لمشاركة الملف مباشرة
                              final requestedByName =
                                  report.requestedByName.isNotEmpty
                                      ? report.requestedByName
                                      : 'ولي الأمر';
                              final message = 'مرحباً $requestedByName،\n\n'
                                  'تم إكمال تقرير ملاحظات الطالب: ${report.studentName}\n\n'
                                  'شكراً لكم';

                              // مشاركة الملف عبر share_plus (يمكن اختيار الواتساب من القائمة)
                              await Share.shareXFiles(
                                [XFile(result)],
                                text: message,
                                subject: 'تقرير ملاحظات الطالب: ${report.studentName}',
                              );

                              // إخفاء مؤشر التحميل
                              if (mounted) Navigator.of(context).pop();

                              if (mounted) {
                                Helpers.showSnackBar(
                                  context,
                                  'تم فتح قائمة المشاركة. يمكنك اختيار الواتساب لإرسال التقرير.',
                                );
                              }
                            }
                          } catch (e) {
                            if (mounted) {
                              Navigator.of(context).pop(); // إغلاق مؤشر التحميل
                              final errorMessage = e.toString();
                              // التحقق من أن الخطأ متعلق بإعدادات Hostinger
                              if (errorMessage
                                      .contains('لم يتم تحديد رابط الرفع') ||
                                  errorMessage.contains('upload link')) {
                                _showHostingerSettingsDialog(context);
                              } else {
                                Helpers.showErrorSnackBar(context,
                                    'فشل في رفع التقرير أو فتح الواتساب: $e');
                              }
                            }
                          } finally {
                            if (mounted) Navigator.of(context).pop();
                          }
                        },
                        tooltip: 'إرسال التقرير عبر واتساب',
                      ),
                    // زر الحذف
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _showDeleteConfirmationDialog(report),
                      tooltip: 'حذف التقرير',
                    ),
                    // زر المشاركة (جهاز محمول)
                    if (!kIsWeb && report.hasCompletedObservations)
                      IconButton(
                        icon: const Icon(Icons.share),
                        onPressed: () => _shareReport(report),
                        tooltip: 'مشاركة (مرفق PDF)',
                      ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<StudentObservationReportProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final report = provider.selectedReport;
          if (report == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'التقرير غير موجود',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildReportHeader(report),
                const SizedBox(height: 20),
                _buildReportInfo(report),
                const SizedBox(height: 20),
                _buildObservationsList(report),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportHeader(StudentObservationReportModel report) {
    final statusColor = report.isFullyCompleted ? Colors.green : Colors.orange;
    final statusIcon = report.isFullyCompleted
        ? Icons.assignment_turned_in
        : Icons.pending_actions;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 32,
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
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'تقرير ملاحظات الطالب',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    report.statusArabic,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            if (!report.isFullyCompleted) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.hourglass_empty,
                      color: Colors.orange[700],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'التقدم: ${report.completedObservationsCount}/${report.totalObservationsCount}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: report.completionPercentage,
                        backgroundColor: Colors.orange[200],
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.orange[600]!),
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

  Widget _buildReportInfo(StudentObservationReportModel report) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: UnifiedDesignSystem.primaryColor,
                  size: 24,
                ),
                SizedBox(width: 8),
                Text(
                  'معلومات التقرير',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.person, 'طلب من', report.requestedByName),
            const SizedBox(height: 12),
            // Show parent info and source if available
            if (report.parentName != null && report.parentName!.isNotEmpty)
              _buildInfoRow(Icons.person, 'اسم ولي الأمر', report.parentName!),
            if (report.parentPhone != null && report.parentPhone!.isNotEmpty)
              const SizedBox(height: 12),
            if (report.parentPhone != null && report.parentPhone!.isNotEmpty)
              _buildInfoRow(
                  Icons.phone, 'واتساب ولي الأمر', report.parentPhone!),
            const SizedBox(height: 12),
            // Source indicator: if parent info exists, mark source as parent
            _buildInfoRow(
              Icons.source,
              'مصدر الطلب',
              (report.parentName != null && report.parentName!.isNotEmpty)
                  ? 'ولي الأمر'
                  : 'المدير',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.calendar_today, 'تاريخ الإنشاء',
                report.formattedCreatedDate),
            const SizedBox(height: 12),
            _buildInfoRow(
                Icons.subject, 'عدد المواد', '${report.subjects.length}'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.people, 'عدد المعلمين',
                '${report.totalObservationsCount}'),
            if (report.completedAt != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.check_circle,
                'تاريخ الإكمال',
                '${report.completedAt!.day}/${report.completedAt!.month}/${report.completedAt!.year}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildObservationsList(StudentObservationReportModel report) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.assignment,
                  color: UnifiedDesignSystem.primaryColor,
                  size: 24,
                ),
                SizedBox(width: 8),
                Text(
                  'ملاحظات المعلمين',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...report.teacherObservations.map(
              (observation) => _buildObservationCard(observation),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObservationCard(TeacherObservation observation) {
    final isCompleted = observation.isCompleted;
    final statusColor = isCompleted ? Colors.green : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCompleted ? Icons.check_circle : Icons.pending,
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  observation.teacherName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCompleted ? 'مكتمل' : 'معلق',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // زر حذف المعلم من التقرير
              Consumer<StudentObservationReportProvider>(
                builder: (context, provider, child) {
                  return IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _showDeleteTeacherConfirmationDialog(
                      observation,
                      provider,
                    ),
                    tooltip: 'حذف المعلم من التقرير',
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'المادة: ${observation.subject}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isCompleted) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الملاحظات:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    observation.observations!,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (observation.submittedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'تاريخ الإرسال: ${observation.submittedAt!.day}/${observation.submittedAt!.month}/${observation.submittedAt!.year}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'في انتظار إضافة الملاحظات',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _exportReport(StudentObservationReportModel report) async {
    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        // تصدير التقرير
        await StudentObservationExportService
            .exportStudentObservationReportProfessionally(report);

        // إخفاء مؤشر التحميل
        if (mounted) Navigator.of(context).pop();

        if (mounted) {
          Helpers.showSnackBar(context, 'تم تصدير التقرير بنجاح');
        }
      } catch (e) {
        // إخفاء مؤشر التحميل
        if (mounted) Navigator.of(context).pop();

        if (mounted) {
          Helpers.showSnackBar(context, 'فشل في تصدير التقرير: $e');
        }
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) {
        Navigator.of(context).pop();
        Helpers.showSnackBar(context, 'حدث خطأ أثناء التصدير: $e');
      }
    }
  }

  Future<void> _shareReport(StudentObservationReportModel report) async {
    if (kIsWeb) return; // not supported on web here

    try {
      // show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Build a simple PDF document
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          build: (pw.Context ctx) {
            return [
              pw.Header(
                  level: 0,
                  child: pw.Text('تقرير ملاحظات الطالب',
                      style: const pw.TextStyle(fontSize: 18))),
              pw.Text('اسم الطالب: ${report.studentName}'),
              pw.Text('تاريخ الإنشاء: ${report.formattedCreatedDate}'),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ['المعلم', 'المادة', 'الملاحظات', 'تاريخ الإرسال'],
                data: report.teacherObservations.map((obs) {
                  final date = obs.submittedAt != null
                      ? '${obs.submittedAt!.day}/${obs.submittedAt!.month}/${obs.submittedAt!.year}'
                      : '-';
                  return [
                    obs.teacherName,
                    obs.subject,
                    obs.observations ?? '-',
                    date
                  ];
                }).toList(),
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/report_${report.id}.pdf');
      await file.writeAsBytes(bytes);

      // share file (opens system share sheet where WhatsApp can be chosen)
      await Share.shareXFiles([XFile(file.path)],
          text: 'تقرير ملاحظة ${report.studentName}');
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'فشل في مشاركة التقرير: $e');
      }
    } finally {
      if (mounted) Navigator.of(context).pop(); // hide loading
    }
  }

  /// عرض مربع حوار تأكيد الحذف
  void _showDeleteConfirmationDialog(StudentObservationReportModel report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('تأكيد الحذف'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('هل أنت متأكد من حذف هذا التقرير؟'),
            const SizedBox(height: 8),
            Text(
              'الطالب: ${report.studentName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'تاريخ الإنشاء: ${report.formattedCreatedDate}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تحذير: لا يمكن التراجع عن هذا الإجراء',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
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
              _deleteReport(report);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  /// عرض مربع حوار تأكيد حذف المعلم من التقرير
  void _showDeleteTeacherConfirmationDialog(
    TeacherObservation observation,
    StudentObservationReportProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('تأكيد حذف المعلم'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('هل أنت متأكد من حذف هذا المعلم من التقرير؟'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: Colors.blue[700], size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'المعلم: ${observation.teacherName}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.subject, color: Colors.blue[700], size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'المادة: ${observation.subject}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سيتم حذف جميع ملاحظات هذا المعلم من التقرير',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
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
              _deleteTeacherFromReport(observation, provider);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  /// عرض حوار إعدادات Hostinger
  void _showHostingerSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.settings, color: Colors.orange),
            SizedBox(width: 8),
            Text('إعدادات Hostinger مطلوبة'),
          ],
        ),
        content: const Text(
          'لم يتم تحديد رابط الرفع في إعدادات Hostinger.\n\n'
          'يرجى إعداد رابط الرفع والرابط الأساسي للموقع في شاشة الإعدادات.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const HostingerSettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings),
            label: const Text('فتح الإعدادات'),
            style: ElevatedButton.styleFrom(
              backgroundColor: UnifiedDesignSystem.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// حذف المعلم من التقرير
  void _deleteTeacherFromReport(
    TeacherObservation observation,
    StudentObservationReportProvider provider,
  ) async {
    try {
      final report = provider.selectedReport;
      if (report == null) return;

      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري حذف المعلم...'),
            ],
          ),
        ),
      );

      // حذف المعلم من التقرير
      final success = await provider.removeTeacherFromReport(
        reportId: report.id,
        teacherId: observation.teacherId,
      );

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        if (success) {
          Helpers.showSnackBar(
            context,
            'تم حذف المعلم من التقرير بنجاح',
          );
        } else {
          Helpers.showErrorSnackBar(
            context,
            'فشل في حذف المعلم من التقرير',
          );
        }
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) {
        Navigator.of(context).pop();
        Helpers.showErrorSnackBar(
          context,
          'حدث خطأ أثناء حذف المعلم: $e',
        );
      }
    }
  }

  /// حذف التقرير
  void _deleteReport(StudentObservationReportModel report) async {
    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري حذف التقرير...'),
            ],
          ),
        ),
      );

      // حذف التقرير
      final provider = Provider.of<StudentObservationReportProvider>(
        context,
        listen: false,
      );
      final success = await provider.deleteReport(report.id);

      // إخفاء مؤشر التحميل
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        if (success) {
          Helpers.showSnackBar(context, 'تم حذف التقرير بنجاح');
          // العودة إلى الشاشة السابقة
          Navigator.of(context).pop();
        } else {
          Helpers.showErrorSnackBar(context, 'فشل في حذف التقرير');
        }
      }
    } catch (e) {
      // إخفاء مؤشر التحميل
      if (mounted) {
        Navigator.of(context).pop();
        Helpers.showErrorSnackBar(context, 'حدث خطأ أثناء حذف التقرير: $e');
      }
    }
  }
}
