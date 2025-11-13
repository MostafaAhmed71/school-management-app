import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import 'notification_settings_screen.dart';
import 'theme_settings_screen.dart';
import 'hostinger_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // App Settings Section
            _buildSection(
              title: 'إعدادات التطبيق',
              children: [
                _buildSettingsTile(
                  icon: Icons.notifications,
                  title: 'الإشعارات',
                  subtitle: 'إدارة إعدادات الإشعارات',
                  onTap: () => _navigateToNotificationSettings(context),
                ),
                _buildSettingsTile(
                  icon: Icons.palette,
                  title: 'المظهر',
                  subtitle: 'تخصيص مظهر التطبيق',
                  onTap: () => _navigateToThemeSettings(context),
                ),
                _buildSettingsTile(
                  icon: Icons.language,
                  title: 'اللغة',
                  subtitle: 'العربية',
                  onTap: () => _showLanguageDialog(context),
                ),
                _buildSettingsTile(
                  icon: Icons.download,
                  title: 'إعدادات التصدير',
                  subtitle: 'تخصيص خيارات التصدير',
                  onTap: () => _showExportSettings(context),
                ),
                _buildSettingsTile(
                  icon: Icons.cloud_upload,
                  title: 'إعدادات Hostinger',
                  subtitle: 'إعداد رفع الملفات إلى Hostinger',
                  onTap: () => _navigateToHostingerSettings(context),
                ),
              ],
            ),

            // Data & Privacy Section
            _buildSection(
              title: 'البيانات والخصوصية',
              children: [
                _buildSettingsTile(
                  icon: Icons.backup,
                  title: 'النسخ الاحتياطي',
                  subtitle: 'إدارة النسخ الاحتياطي للبيانات',
                  onTap: () => _showBackupOptions(context),
                ),
                _buildSettingsTile(
                  icon: Icons.sync,
                  title: 'المزامنة',
                  subtitle: 'مزامنة البيانات مع الخادم',
                  onTap: () => _showSyncOptions(context),
                ),
                _buildSettingsTile(
                  icon: Icons.security,
                  title: 'الأمان',
                  subtitle: 'إعدادات الأمان والخصوصية',
                  onTap: () => _showSecuritySettings(context),
                ),
              ],
            ),

            // Support Section
            _buildSection(
              title: 'الدعم والمساعدة',
              children: [
                _buildSettingsTile(
                  icon: Icons.help,
                  title: 'المساعدة',
                  subtitle: 'دليل الاستخدام والأسئلة الشائعة',
                  onTap: () => _showHelp(context),
                ),
                _buildSettingsTile(
                  icon: Icons.feedback,
                  title: 'إرسال ملاحظات',
                  subtitle: 'شاركنا رأيك لتحسين التطبيق',
                  onTap: () => _sendFeedback(context),
                ),
                _buildSettingsTile(
                  icon: Icons.bug_report,
                  title: 'الإبلاغ عن مشكلة',
                  subtitle: 'أبلغ عن الأخطاء والمشاكل',
                  onTap: () => _reportBug(context),
                ),
              ],
            ),

            // About Section
            _buildSection(
              title: 'حول التطبيق',
              children: [
                _buildSettingsTile(
                  icon: Icons.info,
                  title: 'معلومات التطبيق',
                  subtitle: 'الإصدار والمطور',
                  onTap: () => _showAboutDialog(context),
                ),
                _buildSettingsTile(
                  icon: Icons.description,
                  title: 'شروط الاستخدام',
                  subtitle: 'اقرأ شروط وأحكام الاستخدام',
                  onTap: () => _showTermsOfService(context),
                ),
                _buildSettingsTile(
                  icon: Icons.privacy_tip,
                  title: 'سياسة الخصوصية',
                  subtitle: 'كيف نحمي بياناتك',
                  onTap: () => _showPrivacyPolicy(context),
                ),
              ],
            ),

            // Danger Zone (Admin only)
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                final user = authProvider.currentUser;
                if (user?.role == UserRole.principal) {
                  // Using principal instead of admin
                  return _buildSection(
                    title: 'منطقة الخطر',
                    children: [
                      _buildSettingsTile(
                        icon: Icons.delete_forever,
                        title: 'مسح جميع البيانات',
                        subtitle: 'حذف جميع البيانات نهائياً',
                        onTap: () => _showDeleteAllDataDialog(context),
                        isDestructive: true,
                      ),
                      _buildSettingsTile(
                        icon: Icons.restore,
                        title: 'إعادة تعيين التطبيق',
                        subtitle: 'إعادة التطبيق لحالته الأولى',
                        onTap: () => _showResetAppDialog(context),
                        isDestructive: true,
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            const SizedBox(height: 32),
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

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? Colors.red : AppTheme.primaryColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? Colors.red : null,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: isDestructive ? Colors.red : Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }

  void _navigateToNotificationSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NotificationSettingsScreen(),
      ),
    );
  }

  void _navigateToThemeSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ThemeSettingsScreen(),
      ),
    );
  }

  void _navigateToHostingerSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const HostingerSettingsScreen(),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختيار اللغة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.check, color: AppTheme.primaryColor),
              title: const Text('العربية'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('English'),
              subtitle: const Text('قيد التطوير'),
              enabled: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  void _showExportSettings(BuildContext context) {
    Helpers.showSnackBar(context, 'إعدادات التصدير (قيد التطوير)');
  }

  void _showBackupOptions(BuildContext context) {
    Helpers.showSnackBar(context, 'خيارات النسخ الاحتياطي (قيد التطوير)');
  }

  void _showSyncOptions(BuildContext context) {
    Helpers.showSnackBar(context, 'خيارات المزامنة (قيد التطوير)');
  }

  void _showSecuritySettings(BuildContext context) {
    Helpers.showSnackBar(context, 'إعدادات الأمان (قيد التطوير)');
  }

  void _showHelp(BuildContext context) {
    Helpers.showSnackBar(context, 'المساعدة (قيد التطوير)');
  }

  void _sendFeedback(BuildContext context) {
    Helpers.showSnackBar(context, 'إرسال الملاحظات (قيد التطوير)');
  }

  void _reportBug(BuildContext context) {
    Helpers.showSnackBar(context, 'الإبلاغ عن مشكلة (قيد التطوير)');
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'إدارة الواجبات والخطة الأسبوعية',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.school,
        size: 48,
        color: AppTheme.primaryColor,
      ),
      children: [
        const Text('تطبيق لإدارة الواجبات والخطط الأسبوعية للمدارس'),
        const SizedBox(height: 16),
        const Text('تم التطوير بواسطة فريق التطوير'),
      ],
    );
  }

  void _showTermsOfService(BuildContext context) {
    Helpers.showSnackBar(context, 'شروط الاستخدام (قيد التطوير)');
  }

  void _showPrivacyPolicy(BuildContext context) {
    Helpers.showSnackBar(context, 'سياسة الخصوصية (قيد التطوير)');
  }

  Future<void> _showDeleteAllDataDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحذير!'),
        content: const Text(
          'هذا الإجراء سيحذف جميع البيانات نهائياً ولا يمكن التراجع عنه.\n\nهل أنت متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف جميع البيانات'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Helpers.showSnackBar(context, 'حذف البيانات (قيد التطوير)');
    }
  }

  Future<void> _showResetAppDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين التطبيق'),
        content: const Text(
          'سيتم إعادة التطبيق لحالته الأولى وحذف جميع الإعدادات.\n\nهل تريد المتابعة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('إعادة تعيين'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Helpers.showSnackBar(context, 'إعادة تعيين التطبيق (قيد التطوير)');
    }
  }
}
