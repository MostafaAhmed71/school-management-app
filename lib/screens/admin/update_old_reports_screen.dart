import 'package:flutter/material.dart';
import '../../services/update_old_reports_service.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../../utils/app_logger.dart';

/// شاشة تحديث التقارير القديمة
class UpdateOldReportsScreen extends StatefulWidget {
  const UpdateOldReportsScreen({super.key});

  @override
  State<UpdateOldReportsScreen> createState() => _UpdateOldReportsScreenState();
}

class _UpdateOldReportsScreenState extends State<UpdateOldReportsScreen> {
  final UpdateOldReportsService _updateService = UpdateOldReportsService();
  bool _isUpdating = false;
  String _statusMessage = '';
  bool _updateComplete = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تحديث التقارير القديمة'),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة معلومات
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue[700],
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'معلومات التحديث',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'هذه الأداة ستقوم بتحديث جميع التقارير القديمة لإضافة:',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoItem('أرقام جوالات المعلمين'),
                    _buildInfoItem('معلومات الصف والفصل والمرحلة التعليمية'),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.orange,
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: Colors.orange,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'تحذير: قد تستغرق هذه العملية بعض الوقت حسب عدد التقارير',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // أزرار التحديث
            if (!_updateComplete) ...[
              ElevatedButton.icon(
                onPressed: _isUpdating ? null : _startUpdate,
                icon: _isUpdating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.update),
                label: Text(
                  _isUpdating ? 'جاري التحديث...' : 'تحديث جميع التقارير',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: UnifiedDesignSystem.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _isUpdating ? null : _fixTalalReport,
                icon: const Icon(Icons.edit),
                label: const Text(
                  'تصحيح تقرير طلال منير (أول ثانوي د)',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // رسالة الحالة
            if (_statusMessage.isNotEmpty)
              Expanded(
                child: Card(
                  elevation: 2,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _updateComplete
                                    ? Icons.check_circle
                                    : Icons.hourglass_empty,
                                color: _updateComplete
                                    ? Colors.green
                                    : Colors.blue,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _updateComplete
                                    ? 'اكتمل التحديث'
                                    : 'جاري التحديث',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _statusMessage,
                            style: const TextStyle(
                              fontSize: 14,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // زر العودة بعد الانتهاء
            if (_updateComplete) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('العودة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startUpdate() async {
    setState(() {
      _isUpdating = true;
      _statusMessage = 'بدء عملية التحديث...\n';
      _updateComplete = false;
    });

    try {
      // تشغيل التحديث
      await _updateService.updateAllOldReports();

      setState(() {
        _statusMessage += '\n✅ اكتمل التحديث بنجاح!\n';
        _statusMessage += 'يمكنك الآن العودة والتحقق من التقارير.\n';
        _updateComplete = true;
      });

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم تحديث التقارير بنجاح');
      }
    } catch (e) {
      AppLogger.error('خطأ في تحديث التقارير: $e');

      setState(() {
        _statusMessage += '\n❌ حدث خطأ أثناء التحديث: $e\n';
        _updateComplete = true;
      });

      if (mounted) {
        Helpers.showErrorSnackBar(context, 'فشل في تحديث التقارير');
      }
    } finally {
      setState(() {
        _isUpdating = false;
      });
    }
  }

  Future<void> _fixTalalReport() async {
    setState(() {
      _isUpdating = true;
      _statusMessage = 'جاري تصحيح تقرير طلال منير...\n';
      _updateComplete = false;
    });

    try {
      // تحديث تقرير طلال منير
      final success = await _updateService.updateStudentClassInfo(
        studentName: 'طلال منير',
        educationLevel: 'high', // ثانوي
        grade: 1, // أول
        section: 'د',
      );

      if (success) {
        setState(() {
          _statusMessage += '\n✅ تم تصحيح تقرير طلال منير بنجاح!\n';
          _statusMessage += '  - المرحلة: ثانوي\n';
          _statusMessage += '  - الصف: أول\n';
          _statusMessage += '  - الفصل: د\n';
          _updateComplete = true;
        });

        if (mounted) {
          Helpers.showSuccessSnackBar(context, 'تم تصحيح التقرير بنجاح');
        }
      } else {
        setState(() {
          _statusMessage += '\n❌ فشل في تصحيح التقرير\n';
          _updateComplete = true;
        });

        if (mounted) {
          Helpers.showErrorSnackBar(context, 'فشل في تصحيح التقرير');
        }
      }
    } catch (e) {
      AppLogger.error('خطأ في تصحيح التقرير: $e');

      setState(() {
        _statusMessage += '\n❌ حدث خطأ: $e\n';
        _updateComplete = true;
      });

      if (mounted) {
        Helpers.showErrorSnackBar(context, 'حدث خطأ أثناء التصحيح');
      }
    } finally {
      setState(() {
        _isUpdating = false;
      });
    }
  }
}
