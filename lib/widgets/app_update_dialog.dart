import 'package:flutter/material.dart';
import '../services/app_update_service.dart';
import '../utils/unified_design_system.dart';

/// حوار إشعار التحديث
class AppUpdateDialog extends StatelessWidget {
  final UpdateCheckResult updateResult;

  const AppUpdateDialog({
    super.key,
    required this.updateResult,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // منع الإغلاق إذا كان التحديث إجباري
        return !updateResult.isMandatory;
      },
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: updateResult.isMandatory
                    ? Colors.orange.withValues(alpha: 0.1)
                    : UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                updateResult.isMandatory
                    ? Icons.warning_amber_rounded
                    : Icons.system_update_rounded,
                color: updateResult.isMandatory
                    ? Colors.orange
                    : UnifiedDesignSystem.primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                updateResult.isMandatory
                    ? 'تحديث إجباري'
                    : 'تحديث متاح',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (updateResult.currentVersion != null &&
                  updateResult.newVersion != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text(
                            'الإصدار الحالي',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            updateResult.currentVersion!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_forward, color: Colors.grey),
                      Column(
                        children: [
                          const Text(
                            'الإصدار الجديد',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            updateResult.newVersion!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: UnifiedDesignSystem.primaryColor,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                updateResult.message,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              if (updateResult.isMandatory) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'يجب تحديث التطبيق للمتابعة',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.orange,
                            fontFamily: 'Cairo',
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
        actions: [
          if (!updateResult.isMandatory)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'لاحقاً',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.grey,
                ),
              ),
            ),
          ElevatedButton(
            onPressed: () async {
              if (updateResult.downloadUrl.isNotEmpty) {
                await AppUpdateService.instance
                    .openDownloadUrl(updateResult.downloadUrl);
              }
              // إذا كان التحديث إجباري، لا نغلق الحوار
              if (!updateResult.isMandatory) {
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: updateResult.isMandatory
                  ? Colors.orange
                  : UnifiedDesignSystem.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.download, size: 20),
                SizedBox(width: 8),
                Text(
                  'تحميل التحديث',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

