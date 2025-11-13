import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_management_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import 'create_user_screen.dart';
import 'edit_user_screen.dart';
import 'user_detail_screen.dart';
import 'bulk_update_phone_numbers_screen.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  UserRole? _filterRole;
  EducationLevel? _filterLevel;
  bool? _filterActive;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers({bool forceRefresh = false}) async {
    final userProvider =
        Provider.of<UserManagementProvider>(context, listen: false);
    await userProvider.loadUsers(forceRefresh: forceRefresh);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userProvider = Provider.of<UserManagementProvider>(context);
    final currentUser = authProvider.currentUser!;

    // Only principals can access this screen
    if (currentUser.role != UserRole.principal) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('غير مصرح'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('ليس لديك صلاحية للوصول لهذه الصفحة'),
        ),
      );
    }

    List<UserModel> filteredUsers = userProvider.users;

    // Apply filters
    filteredUsers = userProvider.filterUsers(
      users: filteredUsers,
      role: _filterRole,
      educationLevel: _filterLevel,
      isActive: _filterActive,
      searchQuery: _searchQuery,
    );

    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: Text(
          'إدارة المستخدمين',
          style: UnifiedDesignSystem.appBarTheme.titleTextStyle,
        ),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _loadUsers(forceRefresh: true),
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث من السيرفر',
          ),
          IconButton(
            onPressed: _showFilters,
            icon: const Icon(Icons.filter_list),
            tooltip: 'تصفية',
          ),
          IconButton(
            onPressed: _showUserStats,
            icon: const Icon(Icons.analytics),
            tooltip: 'الإحصائيات',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'المزيد',
            onSelected: (value) {
              if (value == 'bulk_update_phones') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BulkUpdatePhoneNumbersScreen(),
                  ),
                ).then((_) => _loadUsers());
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'bulk_update_phones',
                child: Row(
                  children: [
                    Icon(Icons.phone_android, size: 20),
                    SizedBox(width: 8),
                    Text('تحديث أرقام الجوالات'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'البحث في المستخدمين...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Filter Chips
          if (_filterRole != null ||
              _filterLevel != null ||
              _filterActive != null)
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (_filterRole != null)
                    _buildFilterChip(
                      label: Helpers.getUserRoleArabic(_filterRole!),
                      onDeleted: () => setState(() => _filterRole = null),
                    ),
                  if (_filterLevel != null)
                    _buildFilterChip(
                      label: Helpers.getEducationLevelArabic(_filterLevel!),
                      onDeleted: () => setState(() => _filterLevel = null),
                    ),
                  if (_filterActive != null)
                    _buildFilterChip(
                      label: _filterActive! ? 'نشط' : 'غير نشط',
                      onDeleted: () => setState(() => _filterActive = null),
                    ),
                ],
              ),
            ),

          // Users List - محسن
          Expanded(
            child: Selector<UserManagementProvider,
                ({bool isLoading, List<UserModel> users})>(
              selector: (context, provider) => (
                isLoading: provider.isLoading,
                users: provider.users,
              ),
              builder: (context, data, child) {
                if (data.isLoading) {
                  return UnifiedDesignSystem.buildLoadingIndicator(
                    message: 'جاري تحميل المستخدمين...',
                  );
                }

                if (filteredUsers.isEmpty) {
                  return UnifiedDesignSystem.buildEmptyStateEnhanced(
                    icon: Icons.people_outline,
                    title: 'لا يوجد مستخدمين',
                    message: 'لا يوجد مستخدمين يطابقون المرشحات المحددة',
                    iconColor: Colors.grey[400],
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadUsers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return _UserCard(
                        user: user,
                        onTap: () => _viewUserDetails(user),
                        onEdit: () => _editUser(user),
                        onToggleActive: () => _toggleUserActive(user),
                        onDelete: () => _deleteUser(user),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "users_fab",
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (context) => const CreateUserScreen(),
            ),
          );

          // إعادة تحميل قائمة المستخدمين إذا تم إنشاء مستخدم جديد
          if (result == true) {
            _loadUsers();
          }
        },
        backgroundColor: UnifiedDesignSystem.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required VoidCallback onDeleted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        deleteIcon: const Icon(Icons.close, size: 18),
        onDeleted: onDeleted,
        backgroundColor:
            UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
        deleteIconColor: UnifiedDesignSystem.primaryColor,
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _FiltersSheet(
        currentRole: _filterRole,
        currentLevel: _filterLevel,
        currentActive: _filterActive,
        onApply: (role, level, active) {
          setState(() {
            _filterRole = role;
            _filterLevel = level;
            _filterActive = active;
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showUserStats() {
    final userProvider =
        Provider.of<UserManagementProvider>(context, listen: false);
    final stats = userProvider.getUserStatistics();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إحصائيات المستخدمين'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatRow('إجمالي المستخدمين', '${stats['total']}'),
            _buildStatRow('المعلمين', '${stats['teachers']}'),
            _buildStatRow('وكلاء المراحل', '${stats['deputies']}'),
            _buildStatRow('المديرين', '${stats['principals']}'),
            _buildStatRow('النشطين', '${stats['active']}'),
            _buildStatRow('غير النشطين', '${stats['inactive']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: UnifiedDesignSystem.primaryColor,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  void _viewUserDetails(UserModel user) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UserDetailScreen(user: user),
      ),
    );
  }

  void _editUser(UserModel user) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditUserScreen(user: user),
      ),
    );
  }

  Future<void> _toggleUserActive(UserModel user) async {
    try {
      final userProvider =
          Provider.of<UserManagementProvider>(context, listen: false);
      await userProvider.toggleUserActive(user.id);

      if (mounted) {
        Helpers.showSuccessSnackBar(
          context,
          user.isActive ? 'تم إلغاء تفعيل المستخدم' : 'تم تفعيل المستخدم',
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث حالة المستخدم: $e');
      }
    }
  }

  Future<void> _deleteUser(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف المستخدم "${user.name}"؟\n\nهذا الإجراء لا يمكن التراجع عنه.'),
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
        final userProvider =
            Provider.of<UserManagementProvider>(context, listen: false);
        await userProvider.deleteUser(user.id);

        if (mounted) {
          Helpers.showSuccessSnackBar(context, 'تم حذف المستخدم بنجاح');
        }
      } catch (e) {
        if (mounted) {
          Helpers.showErrorSnackBar(context, 'خطأ في حذف المستخدم: $e');
        }
      }
    }
  }
}

// User Card Widget
class _UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _UserCard({
    required this.user,
    required this.onTap,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getRoleColor(user.role),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                user.name,
                                style: UnifiedDesignSystem.headingMedium,
                              ),
                            ),
                            if (!user.isActive)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'غير نشط',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red[700],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          user.email,
                          style: UnifiedDesignSystem.bodyLarge.copyWith(
                            color: UnifiedDesignSystem.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getRoleColor(user.role)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                    UnifiedDesignSystem.radiusM),
                              ),
                              child: Text(
                                Helpers.getUserRoleArabic(user.role),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _getRoleColor(user.role),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (user.educationLevel != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  Helpers.getEducationLevelArabic(
                                      user.educationLevel!),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'view':
                          onTap();
                          break;
                        case 'edit':
                          onEdit();
                          break;
                        case 'toggle_active':
                          onToggleActive();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility),
                            SizedBox(width: 8),
                            Text('عرض التفاصيل'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('تعديل'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'toggle_active',
                        child: Row(
                          children: [
                            Icon(
                              user.isActive ? Icons.block : Icons.check_circle,
                              color: user.isActive ? Colors.red : Colors.green,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              user.isActive ? 'إلغاء التفعيل' : 'تفعيل',
                              style: TextStyle(
                                color:
                                    user.isActive ? Colors.red : Colors.green,
                              ),
                            ),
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
            ],
          ),
        ),
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.principal:
        return Colors.red;
      case UserRole.deputy:
        return Colors.orange;
      case UserRole.teacher:
        return UnifiedDesignSystem.primaryColor;
    }
  }
}

// Filters Sheet Widget
class _FiltersSheet extends StatefulWidget {
  final UserRole? currentRole;
  final EducationLevel? currentLevel;
  final bool? currentActive;
  final Function(UserRole?, EducationLevel?, bool?) onApply;

  const _FiltersSheet({
    this.currentRole,
    this.currentLevel,
    this.currentActive,
    required this.onApply,
  });

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  UserRole? _selectedRole;
  EducationLevel? _selectedLevel;
  bool? _selectedActive;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.currentRole;
    _selectedLevel = widget.currentLevel;
    _selectedActive = widget.currentActive;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تصفية المستخدمين',
            style: UnifiedDesignSystem.headingLarge,
          ),
          const SizedBox(height: 24),

          // Role Filter
          const Text(
            'الدور الوظيفي',
            style: UnifiedDesignSystem.headingMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<UserRole>(
            initialValue: _selectedRole,
            decoration: const InputDecoration(
              hintText: 'اختر الدور',
              border: OutlineInputBorder(),
            ),
            items: UserRole.values.map((role) {
              return DropdownMenuItem(
                value: role,
                child: Text(Helpers.getUserRoleArabic(role)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedRole = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Education Level Filter
          const Text(
            'المرحلة التعليمية',
            style: UnifiedDesignSystem.headingMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<EducationLevel>(
            initialValue: _selectedLevel,
            decoration: const InputDecoration(
              hintText: 'اختر المرحلة',
              border: OutlineInputBorder(),
            ),
            items: EducationLevel.values.map((level) {
              return DropdownMenuItem(
                value: level,
                child: Text(Helpers.getEducationLevelArabic(level)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedLevel = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Active Status Filter
          const Text(
            'حالة التفعيل',
            style: UnifiedDesignSystem.headingMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<bool>(
            initialValue: _selectedActive,
            decoration: const InputDecoration(
              hintText: 'اختر الحالة',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: true,
                child: Text('نشط'),
              ),
              DropdownMenuItem(
                value: false,
                child: Text('غير نشط'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedActive = value;
              });
            },
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedRole = null;
                      _selectedLevel = null;
                      _selectedActive = null;
                    });
                  },
                  child: const Text('مسح الكل'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(
                        _selectedRole, _selectedLevel, _selectedActive);
                  },
                  child: const Text('تطبيق'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
