import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class NotificationDetailScreen extends StatefulWidget {
  final NotificationModel notification;

  const NotificationDetailScreen({
    super.key,
    required this.notification,
  });

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  @override
  void initState() {
    super.initState();
    _markAsReadIfNeeded();
  }

  Future<void> _markAsReadIfNeeded() async {
    if (!widget.notification.isRead) {
      try {
        final notificationProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        await notificationProvider.markAsRead(widget.notification.id);
      } catch (e) {
        // Handle error silently
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الإشعار'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _deleteNotification();
                  break;
                case 'share':
                  _shareNotification();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 8),
                    Text('مشاركة'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('حذف', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _getNotificationColor(widget.notification.type)
                        .withOpacity(0.1),
                    Colors.white,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getNotificationColor(widget.notification.type),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getNotificationIcon(widget.notification.type),
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.notification.typeArabic,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    widget.notification.title,
                    style: AppTheme.headingStyle,
                  ),
                  const SizedBox(height: 8),

                  // Time
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Helpers.formatDateTime(widget.notification.createdAt),
                        style: AppTheme.captionStyle,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        widget.notification.relativeTime,
                        style: AppTheme.captionStyle.copyWith(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Content Section
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'محتوى الإشعار',
                    style: AppTheme.subHeadingStyle,
                  ),
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Text(
                      widget.notification.body,
                      style: AppTheme.bodyStyle.copyWith(
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                  ),

                  // Additional Data Section
                  if (widget.notification.data != null &&
                      widget.notification.data!.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    const Text(
                      'معلومات إضافية',
                      style: AppTheme.subHeadingStyle,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children:
                            widget.notification.data!.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${entry.key}: ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.value.toString(),
                                    style: AppTheme.bodyStyle,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  // Action Buttons
                  const SizedBox(height: 32),
                  _buildActionButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Primary Action (based on notification type)
        if (_getPrimaryAction() != null)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _handlePrimaryAction,
              icon: Icon(_getPrimaryActionIcon()),
              label: Text(_getPrimaryAction()!),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

        const SizedBox(height: 12),

        // Secondary Actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _shareNotification,
                icon: const Icon(Icons.share),
                label: const Text('مشاركة'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _deleteNotification,
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text('حذف', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String? _getPrimaryAction() {
    switch (widget.notification.type) {
      case NotificationType.homework:
        return 'عرض الواجب';
      case NotificationType.weeklyPlan:
        return 'عرض الخطة';
      case NotificationType.system:
        return null;
      case NotificationType.reminder:
        return 'عرض التفاصيل';
      case NotificationType.studentObservationRequest:
        return 'عرض التقرير';
      case NotificationType.studentObservationCompleted:
        return 'عرض التقرير';
      case NotificationType.observationRequest:
        return 'عرض الطلب';
    }
  }

  IconData _getPrimaryActionIcon() {
    switch (widget.notification.type) {
      case NotificationType.homework:
        return Icons.assignment;
      case NotificationType.weeklyPlan:
        return Icons.calendar_view_week;
      case NotificationType.system:
        return Icons.info;
      case NotificationType.reminder:
        return Icons.alarm;
      case NotificationType.studentObservationRequest:
        return Icons.assignment_ind;
      case NotificationType.studentObservationCompleted:
        return Icons.assignment_turned_in;
      case NotificationType.observationRequest:
        return Icons.person_search;
    }
  }

  void _handlePrimaryAction() {
    // TODO: Navigate to relevant screen based on notification type
    Helpers.showSnackBar(context, 'التنقل للشاشة المناسبة (قيد التطوير)');
  }

  void _shareNotification() {
    // TODO: Implement sharing functionality
    Helpers.showSnackBar(context, 'مشاركة الإشعار (قيد التطوير)');
  }

  Future<void> _deleteNotification() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا الإشعار؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final notificationProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        await notificationProvider.deleteNotification(widget.notification.id);

        if (mounted) {
          Navigator.of(context).pop();
          Helpers.showSuccessSnackBar(context, 'تم حذف الإشعار');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف الإشعار: $e');
        }
      }
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.homework:
        return Icons.assignment;
      case NotificationType.weeklyPlan:
        return Icons.calendar_view_week;
      case NotificationType.system:
        return Icons.info;
      case NotificationType.reminder:
        return Icons.alarm;
      case NotificationType.studentObservationRequest:
        return Icons.assignment_ind;
      case NotificationType.studentObservationCompleted:
        return Icons.assignment_turned_in;
      case NotificationType.observationRequest:
        return Icons.person_search;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.homework:
        return AppTheme.primaryColor;
      case NotificationType.weeklyPlan:
        return AppTheme.warningColor;
      case NotificationType.system:
        return Colors.blue;
      case NotificationType.reminder:
        return AppTheme.accentColor;
      case NotificationType.studentObservationRequest:
        return Colors.orange;
      case NotificationType.studentObservationCompleted:
        return Colors.green;
      case NotificationType.observationRequest:
        return Colors.deepOrange;
    }
  }
}
