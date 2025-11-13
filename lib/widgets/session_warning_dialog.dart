import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/auth_persistence_helper.dart';

/// حوار تحذيري لانتهاء صلاحية الجلسة
class SessionWarningDialog extends StatelessWidget {
  final int daysRemaining;
  final VoidCallback? onExtendSession;
  final VoidCallback? onLogout;

  const SessionWarningDialog({
    super.key,
    required this.daysRemaining,
    this.onExtendSession,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange,
            size: 28,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'تحذير انتهاء الجلسة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ستنتهي صلاحية جلسة تسجيل الدخول خلال $daysRemaining أيام.',
            style: AppTheme.bodyStyle.copyWith(
              fontSize: 16,
              height: 1.5,
            ),
          ),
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
                Icon(
                  Icons.info_outline,
                  color: Colors.orange,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'سيتم تسجيل خروجك تلقائياً عند انتهاء الصلاحية',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.orange,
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
          onPressed: () {
            Navigator.of(context).pop();
            onLogout?.call();
          },
          child: const Text(
            'تسجيل الخروج الآن',
            style: TextStyle(color: Colors.red),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.of(context).pop();
            await AuthPersistenceHelper.extendSession();
            onExtendSession?.call();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('تمديد الجلسة'),
        ),
      ],
    );
  }

  /// عرض الحوار إذا كانت الجلسة قريبة من الانتهاء
  static Future<void> showIfNeeded(BuildContext context) async {
    final isNearExpiry = await AuthPersistenceHelper.isSessionNearExpiry();

    if (!isNearExpiry) return;

    final savedData = await AuthPersistenceHelper.getSavedLoginData();
    if (savedData == null || !savedData.rememberMe) return;

    final daysRemaining = 30 - (savedData.daysSinceLastLogin ?? 0);

    if (daysRemaining <= 5 && daysRemaining > 0) {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => SessionWarningDialog(
            daysRemaining: daysRemaining,
            onExtendSession: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم تمديد الجلسة بنجاح'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            onLogout: () {
              // سيتم التعامل مع تسجيل الخروج في الشاشة الرئيسية
            },
          ),
        );
      }
    }
  }
}

/// ويدجت لعرض حالة الجلسة في الشريط العلوي
class SessionStatusWidget extends StatelessWidget {
  final SavedLoginData? savedData;

  const SessionStatusWidget({
    super.key,
    this.savedData,
  });

  @override
  Widget build(BuildContext context) {
    if (savedData == null || !savedData!.rememberMe) {
      return const SizedBox.shrink();
    }

    final daysRemaining = 30 - (savedData!.daysSinceLastLogin ?? 0);

    if (daysRemaining <= 5 && daysRemaining > 0) {
      return Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.orange.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.schedule,
              color: Colors.orange,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              'الجلسة تنتهي خلال $daysRemaining أيام',
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// ويدجت لعرض معلومات آخر تسجيل دخول
class LastLoginInfoWidget extends StatelessWidget {
  final DateTime? lastLogin;

  const LastLoginInfoWidget({
    super.key,
    this.lastLogin,
  });

  @override
  Widget build(BuildContext context) {
    if (lastLogin == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final difference = now.difference(lastLogin!);

    String timeText;
    if (difference.inDays > 0) {
      timeText = 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      timeText = 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      timeText = 'منذ ${difference.inMinutes} دقيقة';
    } else {
      timeText = 'الآن';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time,
            size: 14,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Text(
            'آخر دخول: $timeText',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
