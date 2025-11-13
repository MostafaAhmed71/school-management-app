import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _enableNotifications = true;
  bool _homeworkNotifications = true;
  bool _weeklyPlanNotifications = true;
  bool _reminderNotifications = true;
  bool _systemNotifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  TimeOfDay _quietHoursStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietHoursEnd = const TimeOfDay(hour: 7, minute: 0);
  bool _quietHoursEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات الإشعارات'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // General Notifications
            _buildSection(
              title: 'الإعدادات العامة',
              children: [
                _buildSwitchTile(
                  title: 'تفعيل الإشعارات',
                  subtitle: 'تشغيل/إيقاف جميع الإشعارات',
                  value: _enableNotifications,
                  onChanged: (value) {
                    setState(() {
                      _enableNotifications = value;
                    });
                  },
                ),
                if (_enableNotifications) ...[
                  _buildSwitchTile(
                    title: 'الصوت',
                    subtitle: 'تشغيل صوت الإشعارات',
                    value: _soundEnabled,
                    onChanged: (value) {
                      setState(() {
                        _soundEnabled = value;
                      });
                    },
                  ),
                  _buildSwitchTile(
                    title: 'الاهتزاز',
                    subtitle: 'تفعيل الاهتزاز مع الإشعارات',
                    value: _vibrationEnabled,
                    onChanged: (value) {
                      setState(() {
                        _vibrationEnabled = value;
                      });
                    },
                  ),
                ],
              ],
            ),

            // Content Notifications
            if (_enableNotifications)
              _buildSection(
                title: 'إشعارات المحتوى',
                children: [
                  _buildSwitchTile(
                    title: 'الواجبات الجديدة',
                    subtitle: 'إشعار عند إضافة واجبات جديدة',
                    value: _homeworkNotifications,
                    onChanged: (value) {
                      setState(() {
                        _homeworkNotifications = value;
                      });
                    },
                  ),
                  _buildSwitchTile(
                    title: 'الخطط الأسبوعية',
                    subtitle: 'إشعار عند إضافة خطط أسبوعية جديدة',
                    value: _weeklyPlanNotifications,
                    onChanged: (value) {
                      setState(() {
                        _weeklyPlanNotifications = value;
                      });
                    },
                  ),
                  _buildSwitchTile(
                    title: 'التذكيرات',
                    subtitle: 'تذكيرات المواعيد المهمة',
                    value: _reminderNotifications,
                    onChanged: (value) {
                      setState(() {
                        _reminderNotifications = value;
                      });
                    },
                  ),
                  _buildSwitchTile(
                    title: 'إشعارات النظام',
                    subtitle: 'تحديثات النظام والصيانة',
                    value: _systemNotifications,
                    onChanged: (value) {
                      setState(() {
                        _systemNotifications = value;
                      });
                    },
                  ),
                ],
              ),

            // Quiet Hours
            if (_enableNotifications)
              _buildSection(
                title: 'ساعات الهدوء',
                children: [
                  _buildSwitchTile(
                    title: 'تفعيل ساعات الهدوء',
                    subtitle: 'إيقاف الإشعارات في أوقات محددة',
                    value: _quietHoursEnabled,
                    onChanged: (value) {
                      setState(() {
                        _quietHoursEnabled = value;
                      });
                    },
                  ),
                  if (_quietHoursEnabled) ...[
                    _buildTimeTile(
                      title: 'بداية ساعات الهدوء',
                      time: _quietHoursStart,
                      onTap: () => _selectTime(context, true),
                    ),
                    _buildTimeTile(
                      title: 'نهاية ساعات الهدوء',
                      time: _quietHoursEnd,
                      onTap: () => _selectTime(context, false),
                    ),
                  ],
                ],
              ),

            // Save Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  child: const Text('حفظ الإعدادات'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: AppTheme.subHeadingStyle.copyWith(
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: SwitchListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildTimeTile({
    required String title,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: ListTile(
        leading: const Icon(Icons.access_time, color: AppTheme.primaryColor),
        title: Text(title),
        subtitle: Text(time.format(context)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _quietHoursStart : _quietHoursEnd,
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _quietHoursStart = picked;
        } else {
          _quietHoursEnd = picked;
        }
      });
    }
  }

  void _saveSettings() {
    // TODO: Save notification settings to preferences
    Helpers.showSuccessSnackBar(context, 'تم حفظ إعدادات الإشعارات');
  }
}
