import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../utils/app_logger.dart';

class UserManagementProvider with ChangeNotifier {
  final FirebaseService _firebase = FirebaseService.instance;
  
  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all users
  Future<void> loadUsers({bool forceRefresh = false}) async {
    try {
      _setLoading(true);
      _clearError();

      AppLogger.info('بدء تحميل المستخدمين من Firestore... (forceRefresh: $forceRefresh)');
      
      // التحقق من الاتصال بـ Firestore
      if (!_firebase.isAuthenticated) {
        AppLogger.warning('المستخدم غير مسجل الدخول');
      }

      // استخدام Source.server إذا كان forceRefresh = true لتجاهل الـ cache
      final source = forceRefresh ? Source.server : Source.serverAndCache;
      final querySnapshot = await _firebase.usersCollection
          .get(GetOptions(source: source));
      
      AppLogger.info('تم جلب ${querySnapshot.docs.length} مستند من Firestore (source: ${source.name})');

      final loadedUsers = <UserModel>[];
      for (var doc in querySnapshot.docs) {
        try {
          final user = UserModel.fromFirestore(doc);
          loadedUsers.add(user);
          AppLogger.debug('تم تحميل المستخدم: ${user.name} (${user.role}) - نشط: ${user.isActive}');
        } catch (e) {
          AppLogger.error('خطأ في تحميل مستخدم ${doc.id}: $e');
        }
      }

      _users = loadedUsers;
      AppLogger.info('تم تحميل ${_users.length} مستخدم بنجاح');
      
      // إحصائيات
      final teachers = _users.where((u) => u.role == UserRole.teacher).length;
      final active = _users.where((u) => u.isActive).length;
      AppLogger.info('المعلمين: $teachers، النشطين: $active');

      _setLoading(false);
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('خطأ في تحميل المستخدمين: $e', error: e, stackTrace: stackTrace);
      _setError('فشل في تحميل المستخدمين: $e');
    }
  }

  // Filter users
  List<UserModel> filterUsers({
    required List<UserModel> users,
    UserRole? role,
    EducationLevel? educationLevel,
    bool? isActive,
    String? searchQuery,
  }) {
    List<UserModel> filtered = users;

    if (role != null) {
      filtered = filtered.where((user) => user.role == role).toList();
    }

    if (educationLevel != null) {
      filtered = filtered.where((user) => user.educationLevel == educationLevel).toList();
    }

    if (isActive != null) {
      filtered = filtered.where((user) => user.isActive == isActive).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((user) {
        return user.name.toLowerCase().contains(query) ||
               user.email.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  // Get user statistics
  Map<String, int> getUserStatistics() {
    final total = _users.length;
    final teachers = _users.where((u) => u.role == UserRole.teacher).length;
    final deputies = _users.where((u) => u.role == UserRole.deputy).length;
    final principals = _users.where((u) => u.role == UserRole.principal).length;
    final active = _users.where((u) => u.isActive).length;
    final inactive = _users.where((u) => !u.isActive).length;

    return {
      'total': total,
      'teachers': teachers,
      'deputies': deputies,
      'principals': principals,
      'active': active,
      'inactive': inactive,
    };
  }

  // Create new user
  Future<void> createUser(UserModel user) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.usersCollection.doc(user.id).set(user.toFirestore());
      _users.add(user);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Update user
  Future<void> updateUser(UserModel user) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.usersCollection.doc(user.id).update(user.toFirestore());
      
      final index = _users.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _users[index] = user;
      }

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Toggle user active status
  Future<void> toggleUserActive(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      final userIndex = _users.indexWhere((u) => u.id == userId);
      if (userIndex == -1) throw Exception('المستخدم غير موجود');

      final user = _users[userIndex];
      final updatedUser = user.copyWith(
        isActive: !user.isActive,
        updatedAt: DateTime.now(),
      );

      await _firebase.usersCollection.doc(userId).update(updatedUser.toFirestore());
      _users[userIndex] = updatedUser;

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Delete user
  Future<void> deleteUser(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.usersCollection.doc(userId).delete();
      _users.removeWhere((u) => u.id == userId);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Get user by ID
  UserModel? getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  // Get users by role
  List<UserModel> getUsersByRole(UserRole role) {
    return _users.where((user) => user.role == role).toList();
  }

  // Get users by education level
  List<UserModel> getUsersByEducationLevel(EducationLevel level) {
    return _users.where((user) => user.educationLevel == level).toList();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _isLoading = false;
    AppLogger.error('UserManagementProvider Error: $error');
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Clear all data
  void clear() {
    _users.clear();
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
