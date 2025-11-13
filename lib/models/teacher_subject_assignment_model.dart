import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

/// نموذج إسناد المواد للمعلمين
class TeacherSubjectAssignmentModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final List<String> subjects; // المواد المسندة للمعلم
  final EducationLevel educationLevel; // المرحلة التعليمية
  final Map<int, List<String>>
      gradesWithSections; // الصفوف مع فصولها (كل صف له فصوله الخاصة)
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  TeacherSubjectAssignmentModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.subjects,
    required this.educationLevel,
    required this.gradesWithSections,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  // Getters للتوافق مع الكود القديم
  List<int> get grades => gradesWithSections.keys.toList()..sort();
  List<String> get sections {
    final allSections = <String>{};
    for (final sectionsList in gradesWithSections.values) {
      allSections.addAll(sectionsList);
    }
    return allSections.toList();
  }

  factory TeacherSubjectAssignmentModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // دعم الترقية من الإصدارات القديمة
    Map<int, List<String>> gradesWithSections = {};

    if (data['gradesWithSections'] != null) {
      // الإصدار الجديد: استخدام Map
      final gradesData =
          data['gradesWithSections'] as Map<String, dynamic>? ?? {};
      for (final entry in gradesData.entries) {
        final grade = int.tryParse(entry.key) ?? 1;
        final sections = List<String>.from(entry.value ?? []);
        if (sections.isNotEmpty) {
          gradesWithSections[grade] = sections;
        }
      }
    } else if (data['grades'] != null && data['sections'] != null) {
      // الإصدار المتوسط: قوائم منفصلة - تطبيق نفس الفصول على جميع الصفوف
      final grades = List<int>.from(data['grades'] ?? []);
      final sections = List<String>.from(data['sections'] ?? []);
      for (final grade in grades) {
        gradesWithSections[grade] = List<String>.from(sections);
      }
    } else if (data['grade'] != null) {
      // الإصدار القديم: قيم فردية
      final grade = data['grade'] as int;
      final section = data['section'] as String? ?? '';
      gradesWithSections[grade] = [section];
    } else {
      // افتراضي
      gradesWithSections[1] = [''];
    }

    return TeacherSubjectAssignmentModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      subjects: List<String>.from(data['subjects'] ?? []),
      educationLevel: EducationLevel.values.firstWhere(
        (e) =>
            e.toString().split('.').last ==
            (data['educationLevel'] ?? 'middle'),
        orElse: () => EducationLevel.middle,
      ),
      gradesWithSections: gradesWithSections,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    // تحويل Map<int, List<String>> إلى Map<String, List<String>> للـ Firestore
    final gradesWithSectionsData = <String, List<String>>{};
    for (final entry in gradesWithSections.entries) {
      gradesWithSectionsData[entry.key.toString()] = entry.value;
    }

    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'subjects': subjects,
      'educationLevel': educationLevel.toString().split('.').last,
      'gradesWithSections': gradesWithSectionsData,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  TeacherSubjectAssignmentModel copyWith({
    String? teacherName,
    List<String>? subjects,
    EducationLevel? educationLevel,
    Map<int, List<String>>? gradesWithSections,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return TeacherSubjectAssignmentModel(
      id: id,
      teacherId: teacherId,
      teacherName: teacherName ?? this.teacherName,
      subjects: subjects ?? this.subjects,
      educationLevel: educationLevel ?? this.educationLevel,
      gradesWithSections: gradesWithSections ?? this.gradesWithSections,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
    );
  }

  /// التحقق من أن المعلم يدرس مادة معينة (مع تطابق مرن)
  bool teachesSubject(String subject) {
    final normalizedSubject = subject.trim().toLowerCase();
    return subjects.any((s) => s.trim().toLowerCase() == normalizedSubject);
  }

  /// التحقق من أن المعلم يدرس أي من المواد المحددة (مع تطابق مرن)
  bool teachesAnySubject(List<String> subjectList) {
    final normalizedSubjects =
        subjectList.map((s) => s.trim().toLowerCase()).toList();
    return subjects
        .any((s) => normalizedSubjects.contains(s.trim().toLowerCase()));
  }

  /// التحقق من أن الإسناد يطابق المرحلة والصف والفصل
  bool matchesClass({
    required EducationLevel level,
    required int grade,
    required String section,
  }) {
    final normalizedSection = section.trim().toLowerCase();
    if (educationLevel != level) return false;

    // التحقق من وجود الصف
    if (!gradesWithSections.containsKey(grade)) return false;

    // التحقق من وجود الفصل في قائمة فصول هذا الصف
    final sectionsForGrade = gradesWithSections[grade] ?? [];
    return sectionsForGrade
        .any((s) => s.trim().toLowerCase() == normalizedSection);
  }

  String get educationLevelArabic {
    switch (educationLevel) {
      case EducationLevel.middle:
        return 'متوسط';
      case EducationLevel.high:
        return 'ثانوي';
    }
  }

  String get classInfo {
    if (gradesWithSections.isEmpty) {
      return '$educationLevelArabic - لا توجد صفوف';
    }

    final parts = <String>[];
    final sortedGrades = gradesWithSections.keys.toList()..sort();

    for (final grade in sortedGrades) {
      final sections = gradesWithSections[grade] ?? [];
      if (sections.isEmpty) {
        parts.add('الصف $grade');
      } else if (sections.length == 1) {
        parts.add('الصف $grade - $sections.first');
      } else {
        parts.add('الصف $grade (${sections.join(", ")})');
      }
    }

    return '$educationLevelArabic - ${parts.join(" | ")}';
  }
}
