import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../onboarding/modern_onboarding_screen.dart';
import '../dashboard/teacher_dashboard.dart';
import '../dashboard/deputy_dashboard.dart';
import '../dashboard/principal_dashboard.dart';
import '../teacher_setup/teacher_basic_setup_screen.dart';
import '../../providers/teacher_setup_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/auth_persistence_helper.dart';
import '../../utils/app_logger.dart';
import '../../services/app_update_service.dart';
import '../../widgets/app_update_dialog.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    // التحقق من التحديثات أولاً (للموبايل فقط)
    if (!kIsWeb) {
      await _checkForAppUpdate();
    }

    // If running on web and the URL fragment/path points to the public
    // parent request page, skip auth and navigate directly to it. This
    // allows parents to open the form without going through onboarding/login.
    try {
      final uri = Uri.base;
      final fragment = uri.fragment; // for hash-based routing
      final path = uri.path; // for path-based routing

      if (kIsWeb) {
        if (fragment.startsWith('/parent-request') ||
            path == '/parent-request' ||
            (uri.queryParameters.containsKey('parent-request'))) {
          // Use named route registered in main.dart
          if (mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/parent-request');
              }
            });
            return;
          }
        }
      }
    } catch (e) {
      // ignore errors here and continue with normal auth flow
    }

    try {
      // إضافة تأخير قصير لإظهار شاشة التحميل
      await Future.delayed(const Duration(milliseconds: 1500));

      // التحقق من حالة المصادقة باستخدام AuthPersistenceHelper المحسن
      final authResult = await AuthPersistenceHelper.checkPersistedAuth();

      AppLogger.debug(
          '🔍 AuthCheckScreen: نتيجة فحص المصادقة - ${authResult.toString()}');

      if (authResult.isAuthenticated && authResult.user != null) {
        // المستخدم مسجل دخول، التوجه إلى لوحة التحكم
        AppLogger.debug(
            '✅ AuthCheckScreen: المستخدم مسجل دخول - ${authResult.user!.name}');
        _navigateToDashboard(authResult.user!);
        return;
      }

      // التحقق من الطريقة القديمة كبديل
      if (!mounted) return;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.checkAuthState();

      if (!mounted) return;
      final user = authProvider.currentUser;
      if (user != null) {
        AppLogger.debug(
            '✅ AuthCheckScreen: تم العثور على مستخدم عبر AuthProvider - ${user.name}');
        _navigateToDashboard(user);
        return;
      }

      // لا يوجد مستخدم مسجل دخول، التوجه إلى شاشة الترحيب
      AppLogger.debug(
          'ℹ️ AuthCheckScreen: لا يوجد مستخدم مسجل دخول، التوجه إلى شاشة الترحيب');
      _navigateToOnboarding();
    } catch (e) {
      AppLogger.error('AuthCheckScreen: خطأ في التحقق من حالة المصادقة - $e');
      _navigateToOnboarding();
    }
  }

  void _navigateToDashboard(UserModel user) async {
    // تهيئة listener الإشعارات للمستخدم
    try {
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      await notificationProvider.initializeNotificationsListener(user.id);
      AppLogger.info('✅ تم تهيئة listener الإشعارات للمستخدم: ${user.id}');
    } catch (e) {
      AppLogger.error('خطأ في تهيئة listener الإشعارات: $e');
    }

    Widget dashboard;

    if (user.role == UserRole.teacher) {
      // للمعلمين: التحقق من إكمال الإعداد
      try {
        final setupProvider =
            Provider.of<TeacherSetupProvider>(context, listen: false);
        await setupProvider.loadTeacherSetup(user.id);

        if (!setupProvider.hasSetup || !setupProvider.isSetupComplete) {
          // المعلم لم يكمل الإعداد
          dashboard = const TeacherBasicSetupScreen();
        } else {
          dashboard = const TeacherDashboard();
        }
      } catch (e) {
        // في حالة الخطأ، افترض أن المعلم يحتاج للإعداد
        dashboard = const TeacherBasicSetupScreen();
      }
    } else {
      // للأدوار الأخرى
      switch (user.role) {
        case UserRole.deputy:
          dashboard = const DeputyDashboard();
          break;
        case UserRole.principal:
          dashboard = const PrincipalDashboard();
          break;
        case UserRole.teacher:
          dashboard = const TeacherDashboard(); // لن يصل هنا
          break;
      }
    }

    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => dashboard),
          );
        }
      });
    }
  }

  void _navigateToOnboarding() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
              builder: (context) => const ModernOnboardingScreen()),
        );
      }
    });
  }

  /// التحقق من وجود تحديثات للتطبيق
  Future<void> _checkForAppUpdate() async {
    try {
      final updateResult = await AppUpdateService.instance.checkForUpdate();

      if (updateResult.hasUpdate && mounted) {
        // عرض حوار التحديث بعد تأخير قصير
        await Future.delayed(const Duration(milliseconds: 500));

        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: !updateResult.isMandatory,
            builder: (context) => AppUpdateDialog(updateResult: updateResult),
          );
        }
      }
    } catch (e) {
      AppLogger.error('خطأ في التحقق من التحديثات: $e');
      // لا نوقف التطبيق في حالة الخطأ
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF124586),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // شعار التطبيق
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school,
                size: 60,
                color: Color(0xFF124586),
              ),
            ),
            const SizedBox(height: 30),

            // اسم التطبيق
            const Text(
              'منصة إدارة الواجبات والخطط الأسبوعية',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                // fontFamily: 'Cairo', // تم تعطيل خط Cairo مؤقتاً
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 10),

            const Text(
              'متوسطة وثانوية نخبة الشمال الأهلية',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontFamily: 'Cairo',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // مؤشر التحميل
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
            const SizedBox(height: 20),

            const Text(
              'جاري التحقق من حالة تسجيل الدخول...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
