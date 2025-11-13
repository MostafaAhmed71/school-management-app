import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استعادة كلمة المرور'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset,
                        size: 50,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _emailSent ? 'تم إرسال الرابط!' : 'نسيت كلمة المرور؟',
                      style: AppTheme.headingStyle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _emailSent
                          ? 'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني'
                          : 'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة تعيين كلمة المرور',
                      style: AppTheme.bodyStyle.copyWith(
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              if (!_emailSent) ...[
                // Email Field
                const Text(
                  'البريد الإلكتروني',
                  style: AppTheme.subHeadingStyle,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    hintText: 'أدخل بريدك الإلكتروني',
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
                const SizedBox(height: 32),

                // Send Reset Link Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendResetLink,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('إرسال رابط الاستعادة'),
                  ),
                ),
              ] else ...[
                // Success State
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.mark_email_read,
                        size: 48,
                        color: Colors.green[600],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'تحقق من بريدك الإلكتروني',
                        style: AppTheme.subHeadingStyle.copyWith(
                          color: Colors.green[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'تم إرسال رابط إعادة تعيين كلمة المرور إلى:\n${_emailController.text}',
                        textAlign: TextAlign.center,
                        style: AppTheme.bodyStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Resend Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _resendResetLink,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('إعادة إرسال الرابط'),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Back to Login
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('العودة لتسجيل الدخول'),
                ),
              ),

              const SizedBox(height: 32),

              // Help Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.help_outline,
                          color: Colors.blue[700],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'نصائح مهمة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• تحقق من مجلد الرسائل غير المرغوب فيها (Spam)\n'
                      '• قد يستغرق وصول الرسالة بضع دقائق\n'
                      '• الرابط صالح لمدة 24 ساعة فقط\n'
                      '• تأكد من إدخال البريد الإلكتروني الصحيح',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Contact Support
              Center(
                child: Column(
                  children: [
                    const Text(
                      'لا تزال تواجه مشكلة؟',
                      style: TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: _contactSupport,
                      child: const Text('تواصل مع الدعم الفني'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success =
          await authProvider.resetPassword(_emailController.text.trim());

      if (!success) {
        throw Exception(authProvider.errorMessage ?? 'فشل في إرسال الرابط');
      }

      if (mounted) {
        setState(() {
          _emailSent = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Helpers.showErrorSnackBar(context, 'خطأ في إرسال رابط الاستعادة: $e');
      }
    }
  }

  Future<void> _resendResetLink() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success =
          await authProvider.resetPassword(_emailController.text.trim());

      if (!success) {
        throw Exception(authProvider.errorMessage ?? 'فشل في إرسال الرابط');
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Helpers.showSuccessSnackBar(context, 'تم إعادة إرسال الرابط بنجاح');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Helpers.showErrorSnackBar(context, 'خطأ في إعادة إرسال الرابط: $e');
      }
    }
  }

  void _contactSupport() {
    // TODO: Implement contact support functionality
    Helpers.showSnackBar(context, 'التواصل مع الدعم الفني (قيد التطوير)');
  }
}
