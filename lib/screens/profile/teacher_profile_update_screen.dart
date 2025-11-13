import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/unified_design_system.dart';
import '../../utils/helpers.dart';
import '../dashboard/teacher_dashboard.dart';

class TeacherProfileUpdateScreen extends StatefulWidget {
  const TeacherProfileUpdateScreen({super.key});

  @override
  State<TeacherProfileUpdateScreen> createState() =>
      _TeacherProfileUpdateScreenState();
}

class _TeacherProfileUpdateScreenState
    extends State<TeacherProfileUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user?.phoneNumber != null) {
      _phoneController.text = user!.phoneNumber!;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnifiedDesignSystem.backgroundColor,
      appBar: AppBar(
        title: const Text('تحديث البيانات الشخصية'),
        backgroundColor: UnifiedDesignSystem.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false, // Prevent back button
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome message
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color:
                      UnifiedDesignSystem.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        UnifiedDesignSystem.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 48,
                      color: UnifiedDesignSystem.primaryColor,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'مرحباً بك!',
                      style: UnifiedDesignSystem.headingLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'يرجى إكمال بياناتك الشخصية لتحسين تجربة استخدام النظام',
                      style: UnifiedDesignSystem.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Current user info
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  final user = authProvider.currentUser;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'بياناتك الحالية',
                            style: UnifiedDesignSystem.headingMedium,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 20),
                              const SizedBox(width: 8),
                              Text('الاسم: ${user?.name ?? "غير محدد"}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.email, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                  'البريد الإلكتروني: ${user?.email ?? "غير محدد"}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Phone number field
              const Text(
                'رقم الجوال',
                style: UnifiedDesignSystem.headingSmall,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  hintText: 'أدخل رقم الجوال (مثال: 05xxxxxxxx)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال رقم الجوال';
                  }
                  // Saudi phone number validation
                  final phoneRegex = RegExp(r'^(05|9665)[0-9]{8}$');
                  if (!phoneRegex.hasMatch(
                      value.replaceAll(' ', '').replaceAll('-', ''))) {
                    return 'يرجى إدخال رقم جوال صحيح (05xxxxxxxx)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'سيتم استخدام رقم الجوال للتواصل معك من قبل الإدارة وأولياء الأمور',
                style: UnifiedDesignSystem.bodySmall.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateProfile,
                  style: UnifiedDesignSystem.primaryButtonStyle,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('حفظ البيانات'),
                ),
              ),
              const SizedBox(height: 16),

              // Skip button (optional)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _isLoading ? null : _skipForNow,
                  child: const Text(
                    'تخطي الآن (يمكن تحديث البيانات لاحقاً)',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;

      if (user == null) {
        throw Exception('المستخدم غير موجود');
      }

      // Update user profile with phone number
      final updatedUser = user.copyWith(
        phoneNumber: _phoneController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await authProvider.updateUserProfile(updatedUser);

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم تحديث البيانات بنجاح');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const TeacherDashboard(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث البيانات: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _skipForNow() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const TeacherDashboard(),
      ),
    );
  }
}
