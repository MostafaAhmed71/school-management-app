import 'package:firebase_auth/firebase_auth.dart';
import '../services/preferences_service.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// مساعد لإدارة استمرارية حالة تسجيل الدخول
class AuthPersistenceHelper {
  static final PreferencesService _prefs = PreferencesService.instance;
  static final AuthService _authService = AuthService.instance;

  /// فحص حالة تسجيل الدخول المحفوظة
  static Future<AuthPersistenceResult> checkPersistedAuth() async {
    try {
      // فحص Firebase Auth أولاً
      final firebaseUser = FirebaseAuth.instance.currentUser;

      if (firebaseUser == null) {
        return AuthPersistenceResult(
          isAuthenticated: false,
          reason: 'لا يوجد مستخدم مسجل دخول',
        );
      }

      // فحص بيانات المستخدم في Firestore
      final userModel = await _authService.getUserById(firebaseUser.uid);

      if (userModel == null) {
        return AuthPersistenceResult(
          isAuthenticated: false,
          reason: 'لم يتم العثور على بيانات المستخدم',
        );
      }

      if (!userModel.isActive) {
        return AuthPersistenceResult(
          isAuthenticated: false,
          reason: 'الحساب غير مفعل',
        );
      }

      // فحص إعدادات "تذكرني"
      final rememberMe = await _prefs.getRememberMe();
      final lastLogin = await _prefs.getLastLogin();

      if (!rememberMe) {
        return AuthPersistenceResult(
          isAuthenticated: false,
          reason: 'المستخدم لم يختر "تذكرني"',
        );
      }

      // فحص انتهاء صلاحية الجلسة (30 يوم)
      if (lastLogin != null) {
        final daysSinceLogin = DateTime.now().difference(lastLogin).inDays;
        if (daysSinceLogin > 30) {
          await _clearExpiredSession();
          return AuthPersistenceResult(
            isAuthenticated: false,
            reason: 'انتهت صلاحية الجلسة',
          );
        }
      }

      return AuthPersistenceResult(
        isAuthenticated: true,
        user: userModel,
        reason: 'تم تسجيل الدخول بنجاح',
      );
    } catch (e) {
      return AuthPersistenceResult(
        isAuthenticated: false,
        reason: 'خطأ في فحص حالة تسجيل الدخول: $e',
      );
    }
  }

  /// حفظ حالة تسجيل الدخول
  static Future<void> saveAuthState({
    required String email,
    required bool rememberMe,
  }) async {
    await _prefs.setRememberMe(rememberMe);
    await _prefs.setLastLogin(DateTime.now());

    if (rememberMe) {
      await _prefs.setSavedUserEmail(email);
    }
  }

  /// مسح حالة تسجيل الدخول
  static Future<void> clearAuthState() async {
    await _prefs.clearSavedUserData();
  }

  /// مسح الجلسة المنتهية الصلاحية
  static Future<void> _clearExpiredSession() async {
    await _prefs.clearSavedUserData();
    await FirebaseAuth.instance.signOut();
  }

  /// الحصول على البيانات المحفوظة للتعبئة التلقائية
  static Future<SavedLoginData?> getSavedLoginData() async {
    final rememberMe = await _prefs.getRememberMe();

    if (!rememberMe) return null;

    final email = await _prefs.getSavedUserEmail();
    final lastLogin = await _prefs.getLastLogin();

    if (email == null) return null;

    return SavedLoginData(
      email: email,
      rememberMe: rememberMe,
      lastLogin: lastLogin,
    );
  }

  /// تحديث تاريخ آخر نشاط
  static Future<void> updateLastActivity() async {
    final rememberMe = await _prefs.getRememberMe();
    if (rememberMe) {
      await _prefs.setLastLogin(DateTime.now());
    }
  }

  /// الحصول على حالة المصادقة المحفوظة
  static Future<Map<String, dynamic>?> getAuthState() async {
    try {
      final savedData = await getSavedLoginData();
      if (savedData != null) {
        return {
          'email': savedData.email,
          'rememberMe': savedData.rememberMe,
          'lastLogin': savedData.lastLogin,
        };
      }
      return null;
    } catch (e) {
      print('خطأ في الحصول على حالة المصادقة: $e');
      return null;
    }
  }

  /// فحص ما إذا كانت الجلسة قريبة من الانتهاء
  static Future<bool> isSessionNearExpiry() async {
    final lastLogin = await _prefs.getLastLogin();
    if (lastLogin == null) return false;

    final daysSinceLogin = DateTime.now().difference(lastLogin).inDays;
    return daysSinceLogin > 25; // تحذير قبل 5 أيام من الانتهاء
  }

  /// تمديد الجلسة
  static Future<void> extendSession() async {
    await _prefs.setLastLogin(DateTime.now());
  }
}

/// نتيجة فحص حالة تسجيل الدخول المحفوظة
class AuthPersistenceResult {
  final bool isAuthenticated;
  final UserModel? user;
  final String reason;

  AuthPersistenceResult({
    required this.isAuthenticated,
    this.user,
    required this.reason,
  });

  @override
  String toString() {
    return 'AuthPersistenceResult(isAuthenticated: $isAuthenticated, reason: $reason)';
  }
}

/// بيانات تسجيل الدخول المحفوظة
class SavedLoginData {
  final String email;
  final bool rememberMe;
  final DateTime? lastLogin;

  SavedLoginData({
    required this.email,
    required this.rememberMe,
    this.lastLogin,
  });

  /// عدد الأيام منذ آخر تسجيل دخول
  int? get daysSinceLastLogin {
    if (lastLogin == null) return null;
    return DateTime.now().difference(lastLogin!).inDays;
  }

  /// هل الجلسة قريبة من الانتهاء؟
  bool get isNearExpiry {
    final days = daysSinceLastLogin;
    return days != null && days > 25;
  }

  /// هل انتهت صلاحية الجلسة؟
  bool get isExpired {
    final days = daysSinceLastLogin;
    return days != null && days > 30;
  }

  @override
  String toString() {
    return 'SavedLoginData(email: $email, rememberMe: $rememberMe, daysSinceLastLogin: $daysSinceLastLogin)';
  }
}

/// إضافة دوال مساعدة للتحقق من حالة المصادقة
extension AuthPersistenceHelperExtension on AuthPersistenceHelper {
  /// الحصول على حالة المصادقة المحفوظة
  static Future<Map<String, dynamic>?> getAuthState() async {
    try {
      final savedData = await AuthPersistenceHelper.getSavedLoginData();
      if (savedData != null) {
        return {
          'email': savedData.email,
          'rememberMe': savedData.rememberMe,
          'lastLogin': savedData.lastLogin,
        };
      }
      return null;
    } catch (e) {
      print('خطأ في الحصول على حالة المصادقة: $e');
      return null;
    }
  }
}
