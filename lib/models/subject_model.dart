import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

class SubjectModel {
  final String id;
  final String name; // اسم المادة
  final EducationLevel educationLevel;
  final List<int> grades; // الصفوف التي تدرس فيها هذه المادة
  final bool isActive;
  final bool isAvailableForParents; // هل المادة متاحة لولي الأمر في طلب الملاحظة
  final DateTime createdAt;
  final DateTime updatedAt;

  SubjectModel({
    required this.id,
    required this.name,
    required this.educationLevel,
    required this.grades,
    this.isActive = true,
    this.isAvailableForParents = false, // افتراضياً غير متاحة
    required this.createdAt,
    required this.updatedAt,
  });

  // تحويل من Firestore
  factory SubjectModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return SubjectModel(
      id: doc.id,
      name: data['name'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString() == 'EducationLevel.${data['educationLevel']}',
        orElse: () => EducationLevel.middle,
      ),
      grades: List<int>.from(data['grades'] ?? []),
      isActive: data['isActive'] ?? true,
      isAvailableForParents: data['isAvailableForParents'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // تحويل إلى Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'educationLevel': educationLevel.toString().split('.').last,
      'grades': grades,
      'isActive': isActive,
      'isAvailableForParents': isAvailableForParents,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // نسخ مع تعديل
  SubjectModel copyWith({
    String? name,
    EducationLevel? educationLevel,
    List<int>? grades,
    bool? isActive,
    bool? isAvailableForParents,
    DateTime? updatedAt,
  }) {
    return SubjectModel(
      id: id,
      name: name ?? this.name,
      educationLevel: educationLevel ?? this.educationLevel,
      grades: grades ?? this.grades,
      isActive: isActive ?? this.isActive,
      isAvailableForParents: isAvailableForParents ?? this.isAvailableForParents,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // الحصول على نص المرحلة بالعربية
  String get educationLevelArabic {
    switch (educationLevel) {
      case EducationLevel.middle:
        return 'متوسط';
      case EducationLevel.high:
        return 'ثانوي';
    }
  }

  // التحقق من توفر المادة للصف المحدد
  bool isAvailableForGrade(int grade) {
    return grades.contains(grade);
  }
}

// المواد الافتراضية للنظام - تم حذفها
class DefaultSubjects {
  static List<SubjectModel> getDefaultSubjects() {
    // لا توجد مواد افتراضية - يجب إضافة المواد يدويًا من لوحة الإدارة
    return [];
  }
}
