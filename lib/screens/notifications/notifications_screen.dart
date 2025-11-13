import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import 'notification_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _showUnreadOnly = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final notificationProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    await notificationProvider.loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'الإشعارات',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          // Enhanced filter toggle with animation
          AnimatedContainer(
            duration: UnifiedDesignSystem.durationNormal,
            decoration: BoxDecoration(
              color: _showUnreadOnly
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusS),
            ),
            child: IconButton(
              onPressed: _toggleUnreadFilter,
              icon: Icon(_showUnreadOnly
                  ? Icons.mark_email_read_rounded
                  : Icons.mark_email_unread_rounded),
              tooltip: _showUnreadOnly ? 'عرض الكل' : 'غير المقروءة فقط',
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'mark_all_read':
                  _markAllAsRead();
                  break;
                case 'delete_all':
                  _deleteAllNotifications();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mark_all_read',
                child: Row(
                  children: [
                    Icon(Icons.done_all),
                    SizedBox(width: 8),
                    Text('تعيين الكل كمقروء'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete_all',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: Colors.red),
                    SizedBox(width: 8),
                    Text('حذف الكل', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Selector<NotificationProvider,
          ({bool isLoading, List<NotificationModel> notifications})>(
        selector: (context, provider) => (
          isLoading: provider.isLoading,
          notifications: provider.notifications,
        ),
        builder: (context, data, child) {
          if (data.isLoading) {
            return UnifiedDesignSystem.buildLoadingIndicator(
              message: 'جاري تحميل الإشعارات...',
            );
          }

          var notifications = data.notifications;

          if (_showUnreadOnly) {
            notifications = notifications.where((n) => !n.isRead).toList();
          }

          if (notifications.isEmpty) {
            return UnifiedDesignSystem.buildEmptyStateEnhanced(
              icon: _showUnreadOnly
                  ? Icons.mark_email_read
                  : Icons.notifications_none,
              title: _showUnreadOnly
                  ? 'لا توجد إشعارات غير مقروءة'
                  : 'لا توجد إشعارات',
              message: _showUnreadOnly
                  ? 'جميع إشعاراتك مقروءة'
                  : 'لا توجد إشعارات جديدة',
              action: _showUnreadOnly
                  ? TextButton(
                      onPressed: _toggleUnreadFilter,
                      child: const Text('عرض جميع الإشعارات'),
                    )
                  : null,
            );
          }

          return RefreshIndicator(
            onRefresh: _loadNotifications,
            child: ListView.builder(
              padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationCard(
                  notification: notification,
                  onTap: () => _viewNotification(notification),
                  onMarkAsRead: () => _markAsRead(notification),
                  onDelete: () => _deleteNotification(notification),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _toggleUnreadFilter() {
    setState(() {
      _showUnreadOnly = !_showUnreadOnly;
    });
  }

  Future<void> _markAllAsRead() async {
    try {
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      await notificationProvider.markAllAsRead();

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم تعيين جميع الإشعارات كمقروءة');
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث الإشعارات: $e');
      }
    }
  }

  Future<void> _deleteAllNotifications() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف جميع الإشعارات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف الكل'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final notificationProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        await notificationProvider.deleteAllNotifications();

        if (mounted) {
          Helpers.showSuccessSnackBar(context, 'تم حذف جميع الإشعارات');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف الإشعارات: $e');
        }
      }
    }
  }

  void _viewNotification(NotificationModel notification) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            NotificationDetailScreen(notification: notification),
      ),
    );
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    if (!notification.isRead) {
      try {
        final notificationProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        await notificationProvider.markAsRead(notification.id);
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في تحديث الإشعار: $e');
        }
      }
    }
  }

  Future<void> _deleteNotification(NotificationModel notification) async {
    try {
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      await notificationProvider.deleteNotification(notification.id);

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم حذف الإشعار');
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في حذف الإشعار: $e');
      }
    }
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: notification.isRead ? 1 : 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: notification.isRead
            ? BorderSide.none
            : const BorderSide(
                color: UnifiedDesignSystem.primaryColor, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    _getNotificationIcon(notification.type),
                    color: _getNotificationColor(notification.type),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      notification.title,
                      style: TextStyle(
                        fontWeight: notification.isRead
                            ? FontWeight.normal
                            : FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (!notification.isRead)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: UnifiedDesignSystem.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'mark_read':
                          onMarkAsRead();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      if (!notification.isRead)
                        const PopupMenuItem(
                          value: 'mark_read',
                          child: Row(
                            children: [
                              Icon(Icons.mark_email_read),
                              SizedBox(width: 8),
                              Text('تعيين كمقروء'),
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
              const SizedBox(height: 8),

              // Content
              Text(
                notification.body,
                style: TextStyle(
                  color: notification.isRead ? Colors.grey[600] : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Footer
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    Helpers.formatDateTime(notification.createdAt),
                    style: UnifiedDesignSystem.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
      case NotificationType.observationRequest:
        // legacy / alternate name - show same icon as studentObservationRequest
        return Icons.assignment_ind;
      case NotificationType.studentObservationCompleted:
        return Icons.assignment_turned_in;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.homework:
        return UnifiedDesignSystem.primaryColor;
      case NotificationType.weeklyPlan:
        return UnifiedDesignSystem.warningColor;
      case NotificationType.system:
        return Colors.blue;
      case NotificationType.reminder:
        return UnifiedDesignSystem.infoColor;
      case NotificationType.studentObservationRequest:
        return Colors.orange;
      case NotificationType.observationRequest:
        // legacy / alternate name - use same color as studentObservationRequest
        return Colors.orange;
      case NotificationType.studentObservationCompleted:
        return UnifiedDesignSystem.successColor;
    }
  }
}
