import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  teacher, // معلم
  deputy, // وكيل
  principal // مدير
}

enum EducationLevel {
  middle, // متوسط
  high // ثانوي
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber; // رقم الهاتف للتواصل
  final UserRole role;
  final EducationLevel? educationLevel; // للوكيل فقط
  final List<String> subjects; // المواد التي يدرسها المعلم
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    required this.role,
    this.educationLevel,
    this.subjects = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  // تحويل من Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    try {
      final Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;

      if (data == null) {
        throw Exception('Document data is null for user: ${doc.id}');
      }

      return UserModel(
        id: doc.id,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        phoneNumber: data['phoneNumber'],
        role: _parseRole(data['role']),
        educationLevel: data['educationLevel'] != null
            ? _parseEducationLevel(data['educationLevel'])
            : null,
        subjects: _parseSubjects(data['subjects'], doc.id),
        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        updatedAt: data['updatedAt'] != null
            ? (data['updatedAt'] as Timestamp).toDate()
            : DateTime.now(),
        isActive: data['isActive'] ?? true,
      );
    } catch (e) {
      // تم إزالة print statements لتحسين الأداء
      rethrow;
    }
  }

  // معالجة آمنة لحقل role (يدعم String و int)
  static UserRole _parseRole(dynamic role) {
    if (role == null) return UserRole.teacher;

    // إذا كان النوع String
    if (role is String) {
      return UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.$role',
        orElse: () => UserRole.teacher,
      );
    }

    // إذا كان النوع int (للتوافق مع البيانات القديمة)
    if (role is int) {
      if (role >= 0 && role < UserRole.values.length) {
        return UserRole.values[role];
      }
    }

    return UserRole.teacher;
  }

  // معالجة آمنة لحقل educationLevel (يدعم String و int)
  static EducationLevel _parseEducationLevel(dynamic level) {
    if (level == null) return EducationLevel.middle;

    // إذا كان النوع String
    if (level is String) {
      return EducationLevel.values.firstWhere(
        (e) => e.toString() == 'EducationLevel.$level',
        orElse: () => EducationLevel.middle,
      );
    }

    // إذا كان النوع int (للتوافق مع البيانات القديمة)
    if (level is int) {
      if (level >= 0 && level < EducationLevel.values.length) {
        return EducationLevel.values[level];
      }
    }

    return EducationLevel.middle;
  }

  // معالجة آمنة للمواد
  static List<String> _parseSubjects(dynamic subjects, String userId) {
    try {
      if (subjects == null) {
        return [];
      }

      if (subjects is List) {
        return subjects.map((e) => e.toString()).toList();
      } else {
        // إذا كانت المواد ليست من نوع List، إرجاع قائمة فارغة
        return [];
      }
    } catch (e) {
      // في حالة حدوث خطأ، إرجاع قائمة فارغة
      return [];
    }
  }

  // تحويل إلى Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role.toString().split('.').last,
      'educationLevel': educationLevel?.toString().split('.').last,
      'subjects': subjects,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  // نسخ مع تعديل
  UserModel copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    UserRole? role,
    EducationLevel? educationLevel,
    List<String>? subjects,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      educationLevel: educationLevel ?? this.educationLevel,
      subjects: subjects ?? this.subjects,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
    );
  }

  // التحقق من الصلاحيات
  bool canManageUsers() => role == UserRole.principal;
  bool canExportData() => role == UserRole.deputy || role == UserRole.principal;
  bool canViewAllData() => role == UserRole.principal;
  bool canViewLevelData() =>
      role == UserRole.deputy || role == UserRole.principal;
}
