import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/firebase_service.dart';
import 'services/preferences_service.dart';
import 'services/cache_service.dart';
import 'providers/auth_provider.dart';
import 'providers/homework_provider.dart';
import 'providers/weekly_plan_provider.dart';
import 'providers/teacher_setup_provider.dart';
import 'providers/subject_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/user_management_provider.dart';
import 'providers/sections_provider.dart';
import 'providers/subjects_management_provider.dart';
import 'providers/admin_monitoring_provider.dart';
import 'providers/parent_communication_provider.dart';
import 'providers/student_observation_report_provider.dart';
import 'providers/parent_observation_request_provider.dart';
import 'providers/teacher_subject_assignment_provider.dart';
import 'screens/splash/auth_check_screen.dart';
import 'screens/public/parent_observation_request_screen.dart'; // Added import
import 'utils/app_theme_modern.dart';
import 'utils/responsive_helper.dart';
import 'services/app_initialization_service.dart';
import 'services/local_notification_service.dart';
import 'services/app_update_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // إضافة معالج للأخطاء
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  await FirebaseService.initialize();

  // Initialize Preferences
  await PreferencesService.instance.initialize();

  // Initialize Cache Service
  CacheService.instance.startPeriodicCleanup();

  // Initialize Local Notifications Service (for mobile only)
  if (!kIsWeb) {
    await LocalNotificationService.instance.initialize();
  }

  // Initialize App (preload templates for web)
  await AppInitializationService.initialize();

  // Initialize App Update Service (for mobile only)
  if (!kIsWeb) {
    await AppUpdateService.instance.initialize();
  }

  runApp(const SchoolManagementApp());
}

class SchoolManagementApp extends StatelessWidget {
  const SchoolManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeworkProvider()),
        ChangeNotifierProvider(create: (_) => WeeklyPlanProvider()),
        ChangeNotifierProvider(create: (_) => SubjectProvider()),
        ChangeNotifierProvider(create: (_) => ParentCommunicationProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => UserManagementProvider()),
        ChangeNotifierProvider(create: (_) => TeacherSetupProvider()),
        ChangeNotifierProvider(create: (_) => SectionsProvider()),
        ChangeNotifierProvider(create: (_) => SubjectsManagementProvider()),
        ChangeNotifierProvider(create: (_) => AdminMonitoringProvider()),
        ChangeNotifierProvider(
            create: (_) => StudentObservationReportProvider()),
        ChangeNotifierProvider(
            create: (_) => ParentObservationRequestProvider()),
        ChangeNotifierProvider(
            create: (_) => TeacherSubjectAssignmentProvider()),
      ],
      child: MaterialApp(
        title: 'منصة إدارة الواجبات والخطط الاسبوعية',
        debugShowCheckedModeBanner: false,

        // Localization
        locale: const Locale('ar', 'SA'),
        supportedLocales: const [
          Locale('ar', 'SA'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // Theme - الثيم الحديث المحسن
        theme: ModernAppTheme.lightTheme.copyWith(
          textTheme: ModernAppTheme.lightTheme.textTheme.apply(
            fontFamilyFallback: ['Arial', 'sans-serif'],
          ),
        ),
        darkTheme: ModernAppTheme.darkTheme.copyWith(
          textTheme: ModernAppTheme.darkTheme.textTheme.apply(
            fontFamilyFallback: ['Arial', 'sans-serif'],
          ),
        ),
        themeMode: ThemeMode.light,

        // Home - إذا كانت الزيارة من دومين الـ feedback الخاص بالولي، اعرض شاشة طلب الملاحظة فقط
        // هذا يسمح بإنشاء دومين مثل feedback.northelite0.com يعرض الصفحة العامة فقط
        // استخدام Uri.base.host بدل استيراد dart:html لتجنب مشاكل التوافق على المنصات الأخرى
        home: _buildHomeForHost(),

        // Added routes
        routes: {
          '/parent-request': (context) =>
              const ParentObservationRequestScreen(),
        },
      ),
    );
  }

  /// Determine the appropriate home widget depending on the current host.
  /// If accessed from the public parent-request domain (on web), return
  /// `ParentObservationRequestScreen` so the domain shows only that screen.
  Widget _buildHomeForHost() {
    try {
      final host = Uri.base.host.toLowerCase();
      final isPublicParentHost = kIsWeb &&
          (host == 'feedback.northelite0.com' ||
              host == 'www.feedback.northelite0.com');

      if (isPublicParentHost) {
        return const ParentObservationRequestScreen();
      }
    } catch (_) {
      // ignore any parsing issues and fall back to normal home
    }

    return const ResponsiveWrapper(child: AuthCheckScreen());
  }
}
