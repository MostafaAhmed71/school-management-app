import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/user_management_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class EditUserScreen extends StatefulWidget {
  final UserModel user;

  const EditUserScreen({
    super.key,
    required this.user,
  });

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  late UserRole _selectedRole;
  EducationLevel? _selectedLevel;
  List<String> _selectedSubjects = [];
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name;
    _emailController.text = widget.user.email;
    _phoneController.text = widget.user.phoneNumber ?? '';
    _selectedRole = widget.user.role;
    _selectedLevel = widget.user.educationLevel;
    _selectedSubjects = List.from(widget.user.subjects);
    _isActive = widget.user.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل المستخدم'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _resetPassword,
            icon: const Icon(Icons.lock_reset),
            tooltip: 'إعادة تعيين كلمة المرور',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Info Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.primaryColor,
                      child: Text(
                        widget.user.name.isNotEmpty
                            ? widget.user.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.name,
                            style: AppTheme.subHeadingStyle,
                          ),
                          Text(
                            'تم الإنشاء: ${Helpers.formatDate(widget.user.createdAt)}',
                            style: AppTheme.captionStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Basic Information
              const Text(
                'المعلومات الأساسية',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 16),

              // Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال الاسم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email Field
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال البريد الإلكتروني';
                  }
                  if (!Helpers.isValidEmail(value.trim())) {
                    return 'يرجى إدخال بريد إلكتروني صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone Number Field
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'رقم الجوال',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                  hintText: '05xxxxxxxx',
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    // التحقق من أن الرقم يبدأ بـ 05 ويتكون من 10 أرقام
                    final phoneRegex = RegExp(r'^05\d{8}$');
                    if (!phoneRegex.hasMatch(value.trim())) {
                      return 'يرجى إدخال رقم جوال صحيح (05xxxxxxxx)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Role Information
              const Text(
                'معلومات الدور الوظيفي',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 16),

              // Role Selection
              DropdownButtonFormField<UserRole>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'الدور الوظيفي',
                  prefixIcon: Icon(Icons.work),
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
                    _selectedRole = value!;
                    // Reset education level when role changes
                    if (_selectedRole == UserRole.principal) {
                      _selectedLevel = null;
                      _selectedSubjects.clear();
                    }
                  });
                },
              ),
              const SizedBox(height: 16),

              // Education Level (for teachers and deputies)
              if (_selectedRole != UserRole.principal) ...[
                DropdownButtonFormField<EducationLevel>(
                  initialValue: _selectedLevel,
                  decoration: const InputDecoration(
                    labelText: 'المرحلة التعليمية',
                    prefixIcon: Icon(Icons.school),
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
                      // Clear subjects when level changes
                      _selectedSubjects.clear();
                    });
                  },
                  validator: (value) {
                    if (_selectedRole != UserRole.principal && value == null) {
                      return 'يرجى اختيار المرحلة التعليمية';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Subjects (for teachers only)
              if (_selectedRole == UserRole.teacher) ...[
                const Text(
                  'المواد الدراسية',
                  style: AppTheme.subHeadingStyle,
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'اختر المواد التي يدرسها المعلم:',
                        style: AppTheme.bodyStyle,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _getSubjectsForLevel().map((subject) {
                          final isSelected =
                              _selectedSubjects.contains(subject);
                          return FilterChip(
                            label: Text(subject),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedSubjects.add(subject);
                                } else {
                                  _selectedSubjects.remove(subject);
                                }
                              });
                            },
                            selectedColor:
                                AppTheme.primaryColor.withOpacity(0.2),
                            checkmarkColor: AppTheme.primaryColor,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Active Status
              SwitchListTile(
                title: const Text('حساب نشط'),
                subtitle: Text(
                  _isActive
                      ? 'الحساب نشط ويمكن للمستخدم تسجيل الدخول'
                      : 'الحساب غير نشط ولا يمكن للمستخدم تسجيل الدخول',
                ),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                activeThumbColor: AppTheme.primaryColor,
              ),
              const SizedBox(height: 32),

              // Update Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateUser,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('حفظ التغييرات'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _getSubjectsForLevel() {
    if (_selectedLevel == null) return [];

    // الحصول على المواد من SubjectsManagementProvider
    final subjectProvider =
        Provider.of<SubjectsManagementProvider>(context, listen: false);

    return subjectProvider.subjects
        .where((s) => s.educationLevel == _selectedLevel && s.isActive)
        .map((s) => s.name)
        .toSet()
        .toList()
      ..sort();
  }

  Future<void> _updateUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRole == UserRole.teacher && _selectedSubjects.isEmpty) {
      Helpers.showErrorSnackBar(
          context, 'يرجى اختيار مادة واحدة على الأقل للمعلم');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedUser = widget.user.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        role: _selectedRole,
        educationLevel: _selectedLevel,
        subjects: _selectedSubjects,
        isActive: _isActive,
        updatedAt: DateTime.now(),
      );

      final userProvider =
          Provider.of<UserManagementProvider>(context, listen: false);
      await userProvider.updateUser(updatedUser);

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم تحديث المستخدم بنجاح');
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث المستخدم: $e');
      }
    }
  }

  Future<void> _resetPassword() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين كلمة المرور'),
        content: Text(
            'هل تريد إرسال رابط إعادة تعيين كلمة المرور إلى:\n${widget.user.email}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // TODO: Implement password reset functionality
        Helpers.showSuccessSnackBar(
          context,
          'تم إرسال رابط إعادة تعيين كلمة المرور (قيد التطوير)',
        );
      } catch (e) {
        Helpers.showErrorSnackBar(
            context, 'خطأ في إرسال رابط إعادة التعيين: $e');
      }
    }
  }
}
