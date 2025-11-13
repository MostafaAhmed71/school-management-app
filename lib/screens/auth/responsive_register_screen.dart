import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';
import '../../utils/responsive_breakpoints.dart';
import '../../models/user_model.dart';
import '../../widgets/responsive/responsive_builder.dart';
import '../dashboard/teacher_dashboard.dart';
import '../dashboard/deputy_dashboard.dart';
import '../dashboard/principal_dashboard.dart';
import 'modern_login_screen.dart';

class ResponsiveRegisterScreen extends StatefulWidget {
  const ResponsiveRegisterScreen({super.key});

  @override
  State<ResponsiveRegisterScreen> createState() =>
      _ResponsiveRegisterScreenState();
}

class _ResponsiveRegisterScreenState extends State<ResponsiveRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptTerms) {
      Helpers.showErrorSnackBar(context, 'يجب الموافقة على الشروط والأحكام');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.registerUser(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackBar(context, 'تم إنشاء الحساب بنجاح');
      _navigateToDashboard(authProvider);
    } else {
      Helpers.showErrorSnackBar(
        context,
        authProvider.errorMessage ?? 'خطأ في إنشاء الحساب',
      );
    }
  }

  void _navigateToDashboard(AuthProvider authProvider) {
    final user = authProvider.currentUser;
    if (user == null) return;

    Widget dashboard;
    switch (user.role) {
      case UserRole.teacher:
        dashboard = const TeacherDashboard();
        break;
      case UserRole.deputy:
        dashboard = const DeputyDashboard();
        break;
      case UserRole.principal:
        dashboard = const PrincipalDashboard();
        break;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => dashboard),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveBuilder(
        builder: (context, deviceInfo) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryDarkColor,
                ],
              ),
            ),
            child: SafeArea(
              child: ResponsiveLayout(
                centerContent: true,
                maxWidth: deviceInfo.type == DeviceType.mobile ? null : 600,
                child: SingleChildScrollView(
                  child: ResponsiveCard(
                    child: _buildRegisterForm(context, deviceInfo),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRegisterForm(BuildContext context, DeviceInfo deviceInfo) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
          _buildNameField(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildEmailField(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildPasswordField(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildConfirmPasswordField(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildTermsCheckbox(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
          _buildRegisterButton(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
          _buildLoginLink(context, deviceInfo),
          _buildErrorMessage(context, deviceInfo),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DeviceInfo deviceInfo) {
    final logoSize = deviceInfo.type == DeviceType.mobile ? 60.0 : 80.0;

    return Column(
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(
                deviceInfo.type == DeviceType.mobile ? 12 : 16),
          ),
          child: Icon(
            Icons.person_add,
            size: logoSize * 0.5,
            color: Colors.white,
          ),
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
        const ResponsiveText.title(
          'إنشاء حساب جديد',
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 0.5),
        ResponsiveText.small(
          'أدخل بياناتك لإنشاء حساب جديد',
          color: Colors.grey[600],
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildNameField(BuildContext context, DeviceInfo deviceInfo) {
    return TextFormField(
      controller: _nameController,
      style: TextStyle(
        fontSize:
            ResponsiveBreakpoints.getFontSize(context, FontSizeType.medium),
      ),
      decoration: InputDecoration(
        labelText: 'الاسم الكامل',
        prefixIcon: const Icon(Icons.person_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              deviceInfo.type == DeviceType.mobile ? 8 : 12),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إدخال الاسم الكامل';
        }
        if (value.trim().length < 2) {
          return 'الاسم يجب أن يكون أكثر من حرفين';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField(BuildContext context, DeviceInfo deviceInfo) {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontSize:
            ResponsiveBreakpoints.getFontSize(context, FontSizeType.medium),
      ),
      decoration: InputDecoration(
        labelText: 'البريد الإلكتروني',
        prefixIcon: const Icon(Icons.email_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              deviceInfo.type == DeviceType.mobile ? 8 : 12),
        ),
      ),
      validator: Helpers.validateEmail,
    );
  }

  Widget _buildPasswordField(BuildContext context, DeviceInfo deviceInfo) {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: TextStyle(
        fontSize:
            ResponsiveBreakpoints.getFontSize(context, FontSizeType.medium),
      ),
      decoration: InputDecoration(
        labelText: 'كلمة المرور',
        prefixIcon: const Icon(Icons.lock_outlined),
        suffixIcon: IconButton(
          icon:
              Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              deviceInfo.type == DeviceType.mobile ? 8 : 12),
        ),
      ),
      validator: Helpers.validatePassword,
    );
  }

  Widget _buildConfirmPasswordField(
      BuildContext context, DeviceInfo deviceInfo) {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      style: TextStyle(
        fontSize:
            ResponsiveBreakpoints.getFontSize(context, FontSizeType.medium),
      ),
      decoration: InputDecoration(
        labelText: 'تأكيد كلمة المرور',
        prefixIcon: const Icon(Icons.lock_outlined),
        suffixIcon: IconButton(
          icon: Icon(_obscureConfirmPassword
              ? Icons.visibility
              : Icons.visibility_off),
          onPressed: () => setState(
              () => _obscureConfirmPassword = !_obscureConfirmPassword),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              deviceInfo.type == DeviceType.mobile ? 8 : 12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى تأكيد كلمة المرور';
        }
        if (value != _passwordController.text) {
          return 'كلمة المرور غير متطابقة';
        }
        return null;
      },
    );
  }

  Widget _buildTermsCheckbox(BuildContext context, DeviceInfo deviceInfo) {
    return Row(
      children: [
        Checkbox(
          value: _acceptTerms,
          onChanged: (value) => setState(() => _acceptTerms = value ?? false),
        ),
        const Expanded(
          child: ResponsiveText.small(
            'أوافق على الشروط والأحكام وسياسة الخصوصية',
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton(BuildContext context, DeviceInfo deviceInfo) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return ResponsiveButton(
          text: 'إنشاء الحساب',
          onPressed: authProvider.isLoading ? null : _handleRegister,
          isExpanded: true,
          icon: authProvider.isLoading ? null : Icons.person_add,
        );
      },
    );
  }

  Widget _buildLoginLink(BuildContext context, DeviceInfo deviceInfo) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const ResponsiveText.small('لديك حساب بالفعل؟ '),
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => const ModernLoginScreen()),
            );
          },
          child: const ResponsiveText.small(
            'تسجيل الدخول',
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage(BuildContext context, DeviceInfo deviceInfo) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.errorMessage == null) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          margin:
              EdgeInsets.only(top: ResponsiveBreakpoints.getSpacing(context)),
          padding: EdgeInsets.all(ResponsiveBreakpoints.getSpacing(context)),
          decoration: BoxDecoration(
            color: AppTheme.errorColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.errorColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: AppTheme.errorColor,
                size: ResponsiveBreakpoints.getFontSize(
                    context, FontSizeType.medium),
              ),
              SizedBox(width: ResponsiveBreakpoints.getSpacing(context) * 0.5),
              Expanded(
                child: ResponsiveText.small(
                  authProvider.errorMessage!,
                  color: AppTheme.errorColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
