import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../utils/responsive_breakpoints.dart';
import '../../models/user_model.dart';
import '../../widgets/responsive/responsive_builder.dart';
import '../dashboard/teacher_dashboard.dart';
import '../dashboard/deputy_dashboard.dart';
import '../dashboard/principal_dashboard.dart';
import 'register_screen.dart';

class ResponsiveLoginScreen extends StatefulWidget {
  const ResponsiveLoginScreen({super.key});

  @override
  State<ResponsiveLoginScreen> createState() => _ResponsiveLoginScreenState();
}

class _ResponsiveLoginScreenState extends State<ResponsiveLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackBar(
        context,
        AppConstants.successMessages['login_success']!,
      );
      _navigateToDashboard(authProvider);
    } else {
      Helpers.showErrorSnackBar(
        context,
        authProvider.errorMessage ??
            AppConstants.errorMessages['login_failed']!,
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

  Future<void> _handleForgotPassword() async {
    if (_emailController.text.trim().isEmpty) {
      Helpers.showErrorSnackBar(context, 'يرجى إدخال البريد الإلكتروني أولاً');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success =
        await authProvider.resetPassword(_emailController.text.trim());

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackBar(
        context,
        AppConstants.successMessages['password_reset_sent']!,
      );
    } else {
      Helpers.showErrorSnackBar(
        context,
        authProvider.errorMessage ?? 'خطأ في إرسال رابط إعادة التعيين',
      );
    }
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
                maxWidth: deviceInfo.type == DeviceType.mobile ? null : 500,
                child: SingleChildScrollView(
                  child: ResponsiveCard(
                    child: _buildLoginForm(context, deviceInfo),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context, DeviceInfo deviceInfo) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
          _buildEmailField(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildPasswordField(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildRememberMeRow(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
          _buildLoginButton(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
          _buildForgotPasswordButton(context, deviceInfo),
          SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 2),
          _buildRegisterLink(context, deviceInfo),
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
            Icons.school,
            size: logoSize * 0.5,
            color: Colors.white,
          ),
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context)),
        const ResponsiveText.title(
          'تسجيل الدخول',
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: ResponsiveBreakpoints.getSpacing(context) * 0.5),
        ResponsiveText.small(
          'أدخل بياناتك للوصول إلى النظام',
          color: Colors.grey[600],
          textAlign: TextAlign.center,
        ),
      ],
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

  Widget _buildRememberMeRow(BuildContext context, DeviceInfo deviceInfo) {
    return Row(
      children: [
        Checkbox(
          value: _rememberMe,
          onChanged: (value) => setState(() => _rememberMe = value ?? false),
        ),
        const ResponsiveText.small('تذكرني'),
      ],
    );
  }

  Widget _buildLoginButton(BuildContext context, DeviceInfo deviceInfo) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return ResponsiveButton(
          text: 'تسجيل الدخول',
          onPressed: authProvider.isLoading ? null : _handleLogin,
          isExpanded: true,
          icon: authProvider.isLoading ? null : Icons.login,
        );
      },
    );
  }

  Widget _buildForgotPasswordButton(
      BuildContext context, DeviceInfo deviceInfo) {
    return TextButton(
      onPressed: _handleForgotPassword,
      child: const ResponsiveText.small(
        'نسيت كلمة المرور؟',
        color: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildRegisterLink(BuildContext context, DeviceInfo deviceInfo) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const ResponsiveText.small('ليس لديك حساب؟ '),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterScreen()),
            );
          },
          child: const ResponsiveText.small(
            'إنشاء حساب جديد',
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
