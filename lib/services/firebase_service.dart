import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import '../utils/app_logger.dart';

class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();

  FirebaseService._();

  // Firebase instances
  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  // Collections
  CollectionReference get usersCollection => firestore.collection('users');
  CollectionReference get homeworksCollection =>
      firestore.collection('homeworks');
  CollectionReference get weeklyPlansCollection =>
      firestore.collection('weekly_plans');
  CollectionReference get subjectsCollection =>
      firestore.collection('subjects');

  // Initialize Firebase
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Configure Firestore settings with web-specific considerations
      try {
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
      } catch (e) {
        // Fallback for web environments that might not support all settings
        AppLogger.warning('تحذير في إعدادات Firestore: $e');
        try {
          FirebaseFirestore.instance.settings = const Settings(
            persistenceEnabled: false,
          );
        } catch (e2) {
          AppLogger.warning('استخدام الإعدادات الافتراضية: $e2');
        }
      }

      AppLogger.firebase('تم تهيئة Firebase بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في تهيئة Firebase: $e', error: e);
      rethrow;
    }
  }

  // Get current user ID
  String? get currentUserId => auth.currentUser?.uid;

  // Check if user is authenticated
  bool get isAuthenticated => auth.currentUser != null;

  // Auth state stream
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // Sign out
  Future<void> signOut() async {
    await auth.signOut();
  }
}

// Firebase collections constants
class FirebaseCollections {
  static const String users = 'users';
  static const String homeworks = 'homeworks';
  static const String weeklyPlans = 'weekly_plans';
  static const String subjects = 'subjects';
}

// Firebase field constants
class FirebaseFields {
  // User fields
  static const String userId = 'userId';
  static const String name = 'name';
  static const String email = 'email';
  static const String role = 'role';
  static const String educationLevel = 'educationLevel';
  static const String subjects = 'subjects';
  static const String isActive = 'isActive';

  // Homework fields
  static const String teacherId = 'teacherId';
  static const String teacherName = 'teacherName';
  static const String grade = 'grade';
  static const String sections = 'sections';
  static const String subject = 'subject';
  static const String lessonTopic = 'lessonTopic';
  static const String pageNumber = 'pageNumber';
  static const String homeworkText = 'homeworkText';
  static const String date = 'date';

  // Weekly plan fields
  static const String section = 'section';
  static const String weekNumber = 'weekNumber';
  static const String entries = 'entries';

  // Common fields
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
}
