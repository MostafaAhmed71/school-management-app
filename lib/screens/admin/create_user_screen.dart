import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subjects_management_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  UserRole _selectedRole = UserRole.teacher;
  EducationLevel? _selectedLevel;
  final List<String> _selectedSubjects = [];
  bool _isActive = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء مستخدم جديد'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

              // Password Field
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال كلمة المرور';
                  }
                  if (value.length < 6) {
                    return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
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
                subtitle: const Text('هل تريد تفعيل الحساب فور إنشائه؟'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                activeThumbColor: AppTheme.primaryColor,
              ),
              const SizedBox(height: 32),

              // Create Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createUser,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('إنشاء المستخدم'),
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

  Future<void> _createUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRole == UserRole.teacher && _selectedSubjects.isEmpty) {
      Helpers.showErrorSnackBar(
          context, 'يرجى اختيار مادة واحدة على الأقل للمعلم');
      return;
    }

    // تأكيد إنشاء المستخدم
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد إنشاء المستخدم'),
        content: Text('سيتم إنشاء حساب جديد للمستخدم:\n\n'
            'الاسم: ${_nameController.text.trim()}\n'
            'البريد الإلكتروني: ${_emailController.text.trim()}\n'
            'الدور: ${Helpers.getUserRoleArabic(_selectedRole)}\n\n'
            'هل تريد المتابعة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إنشاء المستخدم'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // إنشاء حساب المستخدم في Firebase Authentication و Firestore
      if (!mounted) return;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.createUserAccount(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        name: _nameController.text.trim(),
        role: _selectedRole,
        educationLevel: _selectedLevel,
        subjects: _selectedSubjects,
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
      );

      if (success) {
        if (mounted) {
          Helpers.showSuccessSnackBar(context,
              'تم إنشاء المستخدم بنجاح. سيتمكن من تسجيل الدخول باستخدام البريد الإلكتروني وكلمة المرور المحددة.');

          // إعادة تحميل قائمة المستخدمين وإغلاق الشاشة
          Navigator.of(context).pop(true); // إرجاع true للإشارة إلى النجاح
        }
      } else {
        final errorMessage =
            authProvider.errorMessage ?? 'خطأ في إنشاء المستخدم';
        if (mounted) {
          Helpers.showErrorSnackBar(context, errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في إنشاء المستخدم: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
