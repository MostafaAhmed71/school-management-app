import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';
import '../utils/auth_persistence_helper.dart';
import '../utils/app_logger.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  final PreferencesService _prefsService = PreferencesService.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _mounted = true;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get mounted => _mounted;

  // User role checks
  bool get isTeacher => _currentUser?.role == UserRole.teacher;
  bool get isDeputy => _currentUser?.role == UserRole.deputy;
  bool get isPrincipal => _currentUser?.role == UserRole.principal;
  bool get canExport => isDeputy || isPrincipal;
  bool get canManageUsers => isPrincipal;

  AuthProvider() {
    _initializeAuth();
  }

  // Initialize authentication state
  Future<void> _initializeAuth() async {
    try {
      // Check if user is already signed in
      _currentUser = await _authService.currentUser;

      // Use post frame callback to avoid calling notifyListeners during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        notifyListeners();
      });

      // Listen to auth state changes with post frame callback
      _authService.userStream.listen((user) {
        _currentUser = user;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          notifyListeners();
        });
      });
    } catch (e) {
      AppLogger.debug('خطأ في تهيئة المصادقة: $e');
      _currentUser = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        notifyListeners();
      });
    }
  }

  // Sign in
  Future<bool> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      AppLogger.debug(
          '🔄 AuthProvider: نتيجة تسجيل الدخول - المستخدم: ${user?.name}, الدور: ${user?.role}');

      if (user != null) {
        _currentUser = user;
        AppLogger.success(
            'AuthProvider: تم تعيين المستخدم الحالي - ${user.name}');

        // حفظ حالة تسجيل الدخول باستخدام AuthPersistenceHelper
        await AuthPersistenceHelper.saveAuthState(
          email: email,
          rememberMe: rememberMe,
        );

        notifyListeners();
        AppLogger.success('AuthProvider: تم إشعار المستمعين');
        return true;
      }
      AppLogger.error('AuthProvider: فشل تسجيل الدخول - المستخدم null');
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Sign in with Google
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _clearError();

      final user = await _authService.signInWithGoogle();

      if (user != null) {
        _currentUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Register new user
  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final user = await _authService.registerUser(
        name: name,
        email: email,
        password: password,
      );

      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _setLoading(true);
      await _authService.signOut();

      // مسح البيانات المحفوظة إذا لم يكن "تذكرني" مفعل
      final rememberMe = await _prefsService.getRememberMe();
      if (!rememberMe) {
        await AuthPersistenceHelper.clearAuthState();
      }

      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Create user account (Admin only)
  Future<bool> createUserAccount({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    EducationLevel? educationLevel,
    List<String> subjects = const [],
    String? phoneNumber,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await _authService.createUserAccount(
        email: email,
        password: password,
        name: name,
        role: role,
        educationLevel: educationLevel,
        subjects: subjects,
        phoneNumber: phoneNumber,
      );

      // المدير يبقى مسجل دخول، لا حاجة لتغيير حالة المصادقة

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(UserModel user) async {
    try {
      _setLoading(true);
      _clearError();

      await _authService.updateUserProfile(user);

      // Update current user if it's the same user
      if (_currentUser?.id == user.id) {
        _currentUser = user;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _clearError();

      await _authService.resetPassword(email);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get all users (Admin only)
  Future<List<UserModel>> getAllUsers() async {
    try {
      _setLoading(true);
      _clearError();

      return await _authService.getAllUsers();
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Delete user account (Admin only)
  Future<bool> deleteUserAccount(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      await _authService.deleteUserAccount(userId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Check if user can access education level
  bool canAccessEducationLevel(EducationLevel level) {
    if (isPrincipal) return true;
    if (isDeputy) return _currentUser?.educationLevel == level;
    return false;
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }

  // الحصول على البيانات المحفوظة
  Future<String?> getSavedUserEmail() async {
    final savedData = await AuthPersistenceHelper.getSavedLoginData();
    return savedData?.email;
  }

  Future<bool> getRememberMeStatus() async {
    final savedData = await AuthPersistenceHelper.getSavedLoginData();
    return savedData?.rememberMe ?? false;
  }

  Future<DateTime?> getLastLoginDate() async {
    final savedData = await AuthPersistenceHelper.getSavedLoginData();
    return savedData?.lastLogin;
  }

  // تحديث المستخدم الحالي (للاستخدام الداخلي)
  void setCurrentUser(UserModel? user) {
    _currentUser = user;
    notifyListeners();
  }

  // التحقق من حالة المصادقة
  Future<void> checkAuthState() async {
    try {
      _setLoading(true);

      // التحقق من المستخدم الحالي في الخدمة
      final user = await _authService.currentUser;

      if (user != null) {
        _currentUser = user;
        AppLogger.success(
            'AuthProvider: تم العثور على مستخدم مسجل دخول - ${user.name}');
      } else {
        _currentUser = null;
        AppLogger.debug('ℹ️ AuthProvider: لا يوجد مستخدم مسجل دخول');
      }

      notifyListeners();
    } catch (e) {
      AppLogger.error('AuthProvider: خطأ في التحقق من حالة المصادقة - $e');
      _currentUser = null;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _clearError();

      // TODO: Implement password reset email functionality
      // For now, simulate the process
      await Future.delayed(const Duration(seconds: 2));

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }
}
