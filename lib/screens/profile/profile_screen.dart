import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'الملف الشخصي',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _navigateToEditProfile(context),
            icon: const Icon(Icons.edit),
            tooltip: 'تعديل الملف الشخصي',
          ),
        ],
      ),
      body: Selector<AuthProvider, UserModel?>(
        selector: (context, provider) => provider.currentUser,
        builder: (context, user, child) {
          if (user == null) {
            return UnifiedDesignSystem.buildEmptyStateEnhanced(
              icon: Icons.person_outline,
              title: 'لم يتم العثور على بيانات',
              message: 'لا يمكن تحميل بيانات المستخدم',
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header Section - محسن
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(UnifiedDesignSystem.paddingXL),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                        Colors.white,
                      ],
                    ),
                    boxShadow: UnifiedDesignSystem.shadowSmall,
                  ),
                  child: Column(
                    children: [
                      // Profile Avatar - محسن
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: UnifiedDesignSystem.shadowMedium,
                        ),
                        child: CircleAvatar(
                          radius: UnifiedDesignSystem.iconSizeXXL / 2,
                          backgroundColor: UnifiedDesignSystem.primaryColor,
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'U',
                            style: UnifiedDesignSystem.headingLarge.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: UnifiedDesignSystem.paddingL),

                      // Name
                      Text(
                        user.name,
                        style: UnifiedDesignSystem.headingLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: UnifiedDesignSystem.paddingM),

                      // Role Badge - محسن
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: UnifiedDesignSystem.paddingL,
                          vertical: UnifiedDesignSystem.paddingM,
                        ),
                        decoration: BoxDecoration(
                          color: _getRoleColor(user.role),
                          borderRadius: BorderRadius.circular(
                              UnifiedDesignSystem.radiusXL),
                          boxShadow: UnifiedDesignSystem.shadowSmall,
                        ),
                        child: Text(
                          _getRoleText(user.role),
                          style: UnifiedDesignSystem.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Profile Information
                Padding(
                  padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'المعلومات الشخصية',
                        style: UnifiedDesignSystem.headingMedium,
                      ),
                      const SizedBox(height: 16),

                      // Information Cards
                      _buildInfoCard(
                        icon: Icons.email,
                        title: 'البريد الإلكتروني',
                        value: user.email,
                      ),
                      const SizedBox(height: 12),

                      _buildInfoCard(
                        icon: Icons.phone,
                        title: 'رقم الهاتف',
                        value: user.phoneNumber ?? 'غير محدد',
                      ),
                      const SizedBox(height: 12),

                      if (user.role !=
                          UserRole.teacher) // No admin role in current model
                        _buildInfoCard(
                          icon: Icons.school,
                          title: 'المرحلة التعليمية',
                          value: user.educationLevel != null
                              ? Helpers.getEducationLevelArabic(
                                  user.educationLevel!)
                              : 'غير محدد',
                        ),
                      const SizedBox(height: 12),

                      _buildInfoCard(
                        icon: Icons.calendar_today,
                        title: 'تاريخ التسجيل',
                        value: Helpers.formatDate(user.createdAt),
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons
                      const Text(
                        'الإعدادات',
                        style: UnifiedDesignSystem.headingMedium,
                      ),
                      const SizedBox(height: 16),

                      _buildActionTile(
                        icon: Icons.edit,
                        title: 'تعديل الملف الشخصي',
                        subtitle: 'تحديث المعلومات الشخصية',
                        onTap: () => _navigateToEditProfile(context),
                      ),

                      _buildActionTile(
                        icon: Icons.lock,
                        title: 'تغيير كلمة المرور',
                        subtitle: 'تحديث كلمة المرور',
                        onTap: () => _navigateToChangePassword(context),
                      ),

                      _buildActionTile(
                        icon: Icons.settings,
                        title: 'الإعدادات',
                        subtitle: 'إعدادات التطبيق والإشعارات',
                        onTap: () => _navigateToSettings(context),
                      ),

                      _buildActionTile(
                        icon: Icons.logout,
                        title: 'تسجيل الخروج',
                        subtitle: 'الخروج من التطبيق',
                        onTap: () => _handleLogout(context),
                        isDestructive: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              color: UnifiedDesignSystem.primaryColor,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: UnifiedDesignSystem.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: UnifiedDesignSystem.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? Colors.red : UnifiedDesignSystem.primaryColor,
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

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.deputy:
        return Colors.orange;
      case UserRole.teacher:
        return UnifiedDesignSystem.primaryColor;
      case UserRole.principal:
        return Colors.red;
    }
  }

  String _getRoleText(UserRole role) {
    switch (role) {
      case UserRole.deputy:
        return 'وكيل المرحلة';
      case UserRole.teacher:
        return 'معلم';
      case UserRole.principal:
        return 'مدير المدرسة';
    }
  }

  void _navigateToEditProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const EditProfileScreen(),
      ),
    );
  }

  void _navigateToChangePassword(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ChangePasswordScreen(),
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.signOut();

        if (context.mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/login',
            (route) => false,
          );
        }
      } catch (e) {
        if (context.mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في تسجيل الخروج: $e');
        }
      }
    }
  }
}
