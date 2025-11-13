import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();

  AuthService._();

  final FirebaseService _firebase = FirebaseService.instance;
  // Google Sign In removed

  // Current user stream
  Stream<UserModel?> get userStream {
    return _firebase.auth.authStateChanges().asyncMap((user) async {
      if (user == null) {
        print('🔄 AuthService: المستخدم غير مسجل الدخول');
        return null;
      }

      print('🔄 AuthService: تغيير حالة المصادقة للمستخدم: ${user.uid}');
      try {
        final userModel = await getUserById(user.uid);
        if (userModel == null) {
          print(
              '⚠️ AuthService: لم يتم العثور على بيانات المستخدم في userStream');
        }
        return userModel;
      } catch (e) {
        print('❌ AuthService: خطأ في userStream: $e');
        return null;
      }
    });
  }

  // Get current user
  Future<UserModel?> get currentUser async {
    try {
      final user = _firebase.auth.currentUser;
      if (user == null) {
        print('🔄 AuthService: لا يوجد مستخدم مسجل الدخول حالياً');
        return null;
      }

      print('🔄 AuthService: جلب بيانات المستخدم الحالي: ${user.uid}');
      return await getUserById(user.uid);
    } catch (e) {
      print('❌ AuthService: خطأ في جلب المستخدم الحالي: $e');
      return null;
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      print('🔄 AuthService: محاولة تسجيل الدخول للمستخدم: $email');

      // محاولة تسجيل الدخول العادي أولاً
      try {
        print('🔄 AuthService: محاولة تسجيل الدخول العادي في Firebase Auth...');
        final credential = await _firebase.auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        if (credential.user != null) {
          print(
              '✅ AuthService: نجح تسجيل الدخول في Firebase Auth. UID: ${credential.user!.uid}');

          final userModel = await getUserById(credential.user!.uid);
          if (userModel == null) {
            print(
                '❌ AuthService: لم يتم العثور على بيانات المستخدم في Firestore بالـ UID');
            print('🔄 AuthService: البحث عن المستخدم بالبريد الإلكتروني...');

            // البحث عن المستخدم بالبريد الإلكتروني
            final userQuery = await _firebase.usersCollection
                .where('email', isEqualTo: email)
                .get();

            if (userQuery.docs.isNotEmpty) {
              final userDoc = userQuery.docs.first;
              final userData = UserModel.fromFirestore(userDoc);

              print(
                  '✅ AuthService: تم العثور على المستخدم بالبريد الإلكتروني: ${userData.name}');
              print('🔄 AuthService: تحديث معرف المستخدم في Firestore...');

              // إنشاء مستخدم جديد بالـ UID الصحيح
              final updatedUser = UserModel(
                id: credential.user!.uid,
                name: userData.name,
                email: userData.email,
                role: userData.role,
                educationLevel: userData.educationLevel,
                subjects: userData.subjects,
                createdAt: userData.createdAt,
                updatedAt: DateTime.now(),
                isActive: true,
              );

              // حذف المستند القديم
              await _firebase.usersCollection.doc(userData.id).delete();

              // إنشاء مستند جديد بالـ UID الصحيح
              await _firebase.usersCollection
                  .doc(credential.user!.uid)
                  .set(updatedUser.toFirestore());

              print('✅ AuthService: تم تحديث بيانات المستخدم بنجاح');
              return updatedUser;
            } else {
              print(
                  '❌ AuthService: لم يتم العثور على المستخدم بالبريد الإلكتروني أيضاً');
              await signOut();
              throw Exception('🚫 لم يتم العثور على بيانات المستخدم في النظام');
            }
          }
          if (userModel.isActive == false) {
            print('❌ AuthService: الحساب غير مفعل');
            await signOut();
            throw Exception('🚫 الحساب غير مفعل. يرجى التواصل مع المدير');
          }
          print(
              '✅ AuthService: تم العثور على بيانات المستخدم: ${userModel.name}');
          return userModel;
        }
      } on FirebaseAuthException catch (e) {
        // إذا كان الخطأ "user-not-found"، تحقق من Firestore
        print('🔄 AuthService: خطأ Firebase Auth: ${e.code} - ${e.message}');

        if (e.code == 'user-not-found') {
          print(
              '🔄 المستخدم غير موجود في Firebase Auth، البحث في Firestore...');

          // البحث عن المستخدم في Firestore
          final userQuery = await _firebase.usersCollection
              .where('email', isEqualTo: email)
              .get();

          print(
              '🔄 AuthService: نتائج البحث في Firestore: ${userQuery.docs.length} مستندات');

          if (userQuery.docs.isNotEmpty) {
            final userDoc = userQuery.docs.first;
            final userData = UserModel.fromFirestore(userDoc);

            print(
                '🔄 تم العثور على المستخدم في Firestore: ${userData.name}, نشط: ${userData.isActive}');
            print('🔄 إنشاء حساب Firebase Auth...');

            // إنشاء حساب Firebase Auth للمستخدم
            final newCredential =
                await _firebase.auth.createUserWithEmailAndPassword(
              email: email,
              password: password,
            );

            if (newCredential.user != null) {
              print(
                  '✅ AuthService: تم إنشاء حساب Firebase Auth. UID: ${newCredential.user!.uid}');

              // تحديث بيانات المستخدم في Firestore
              final updatedUser = UserModel(
                id: newCredential.user!.uid, // استخدام UID الجديد
                name: userData.name,
                email: userData.email,
                role: userData.role,
                educationLevel: userData.educationLevel,
                subjects: userData.subjects,
                createdAt: userData.createdAt,
                updatedAt: DateTime.now(),
                isActive: true, // تفعيل المستخدم
              );

              print('🔄 AuthService: حذف المستند القديم وإنشاء مستند جديد...');

              // حذف المستند القديم
              await _firebase.usersCollection.doc(userData.id).delete();

              // إنشاء مستند جديد بـ UID الصحيح
              await _firebase.usersCollection
                  .doc(newCredential.user!.uid)
                  .set(updatedUser.toFirestore());

              print('✅ تم تفعيل حساب المستخدم بنجاح: ${updatedUser.name}');
              return updatedUser;
            } else {
              print('❌ AuthService: فشل في إنشاء حساب Firebase Auth');
            }
          } else {
            print('❌ AuthService: لم يتم العثور على المستخدم في Firestore');
          }
        }

        // إعادة رمي الخطأ إذا لم يكن user-not-found أو لم يتم العثور على المستخدم
        print('❌ AuthService: إعادة رمي الخطأ: ${e.code}');
        throw Exception(_handleAuthException(e));
      }

      return null;
    } catch (e) {
      throw Exception('⚠️ خطأ غير متوقع: $e');
    }
  }

  // Google Sign In removed - not supported
  Future<UserModel?> signInWithGoogle() async {
    throw Exception('تسجيل الدخول بـ Google غير متاح');
  }

  // Create user account (Admin only) - Store in Firestore only
  Future<UserModel> createUserAccount({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    EducationLevel? educationLevel,
    List<String> subjects = const [],
    String? phoneNumber,
  }) async {
    try {
      print('🔄 محاولة إنشاء حساب جديد للمستخدم: $email');

      // التحقق من أن المدير مسجل دخول
      final currentUser = _firebase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('يجب أن تكون مسجل دخول لإنشاء مستخدمين جدد');
      }

      print('🔄 المدير الحالي: ${currentUser.email}');

      // التحقق من عدم وجود المستخدم مسبقاً
      final existingUserQuery = await _firebase.usersCollection
          .where('email', isEqualTo: email)
          .get();

      if (existingUserQuery.docs.isNotEmpty) {
        throw Exception('المستخدم موجود مسبقاً بهذا البريد الإلكتروني');
      }

      // إنشاء معرف فريد للمستخدم الجديد
      final newUserId = _firebase.usersCollection.doc().id;

      // Create user document in Firestore
      final userModel = UserModel(
        id: newUserId,
        name: name,
        email: email,
        phoneNumber: phoneNumber,
        role: role,
        educationLevel: educationLevel,
        subjects: subjects,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: false, // سيتم تفعيله عند أول تسجيل دخول
      );

      print('🔄 محاولة حفظ بيانات المستخدم في Firestore...');
      await _firebase.usersCollection
          .doc(newUserId)
          .set(userModel.toFirestore());

      print('✅ تم حفظ بيانات المستخدم في Firestore بنجاح');

      // إرسال رابط إعادة تعيين كلمة المرور للمستخدم الجديد
      // هذا سيسمح للمستخدم بإنشاء حساب Firebase Auth عند أول تسجيل دخول
      try {
        // ملاحظة: هذا يتطلب أن يكون البريد الإلكتروني موجود في Firebase Auth
        // لذلك سنحتاج لطريقة أخرى لإشعار المستخدم
        print(
            '📧 يرجى إشعار المستخدم بالبريد الإلكتروني وكلمة المرور: $password');
      } catch (e) {
        print('⚠️ تحذير: $e');
      }

      return userModel;
    } catch (e) {
      print('❌ خطأ في إنشاء الحساب: $e');
      print('📍 نوع الخطأ: ${e.runtimeType}');
      throw Exception('خطأ في إنشاء الحساب: $e');
    }
  }

  // Register new user (Public registration)
  Future<UserModel> registerUser({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Create Firebase Auth user
      final credential = await _firebase.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('فشل في إنشاء الحساب');
      }

      // Create user document with default teacher role
      final userModel = UserModel(
        id: credential.user!.uid,
        name: name,
        email: email,
        role: UserRole.teacher, // Default role for new registrations
        subjects: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firebase.usersCollection
          .doc(credential.user!.uid)
          .set(userModel.toFirestore());

      return userModel;
    } catch (e) {
      throw Exception('خطأ في إنشاء الحساب: $e');
    }
  }

  // Get user by ID - simplified version
  Future<UserModel?> getUserById(String userId) async {
    try {
      // Add null check for userId
      if (userId.isEmpty) {
        print('⚠️ AuthService: getUserById called with empty userId');
        return null;
      }

      print('🔄 AuthService: جلب بيانات المستخدم بالمعرف: $userId');

      // Simple get with timeout
      final doc = await _firebase.usersCollection
          .doc(userId)
          .get()
          .timeout(const Duration(seconds: 15));

      if (doc.exists && doc.data() != null) {
        print('✅ AuthService: تم العثور على بيانات المستخدم');
        return UserModel.fromFirestore(doc);
      } else {
        print(
            '❌ AuthService: لم يتم العثور على بيانات المستخدم بالمعرف: $userId');
        return null;
      }
    } catch (e) {
      print('❌ AuthService: خطأ في getUserById: $e');
      print('📍 AuthService: نوع الخطأ: ${e.runtimeType}');

      // Always return null to prevent cascade failures
      return null;
    }
  }

  // Update user profile
  Future<void> updateUserProfile(UserModel user) async {
    try {
      await _firebase.usersCollection.doc(user.id).update(user.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث الملف الشخصي: $e');
    }
  }

  // Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebase.auth.currentUser;
      if (user == null) throw Exception('المستخدم غير مسجل الدخول');

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _firebase.auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _firebase.auth.signOut();
  }

  // Delete user account (Admin only)
  Future<void> deleteUserAccount(String userId) async {
    try {
      // Deactivate user instead of deleting
      await _firebase.usersCollection.doc(userId).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('خطأ في حذف الحساب: $e');
    }
  }

  // Get all users (Admin only)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firebase.usersCollection
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('خطأ في جلب المستخدمين: $e');
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return '❌ البريد الإلكتروني غير مسجل في النظام';
      case 'wrong-password':
        return '🔒 كلمة المرور غير صحيحة';
      case 'invalid-credential':
        return '🚫 بيانات تسجيل الدخول غير صحيحة';
      case 'email-already-in-use':
        return '📧 البريد الإلكتروني مستخدم بالفعل';
      case 'weak-password':
        return '🔐 كلمة المرور ضعيفة (يجب أن تكون 6 أحرف على الأقل)';
      case 'invalid-email':
        return '📧 تنسيق البريد الإلكتروني غير صحيح';
      case 'user-disabled':
        return '🚫 الحساب معطل من قبل المدير';
      case 'too-many-requests':
        return '⏰ محاولات كثيرة. يرجى المحاولة بعد قليل';
      case 'network-request-failed':
        return '🌐 خطأ في الاتصال بالإنترنت';
      case 'operation-not-allowed':
        return '🚫 العملية غير مسموحة';
      default:
        return '⚠️ خطأ في تسجيل الدخول: ${e.message ?? 'خطأ غير معروف'}';
    }
  }
}
