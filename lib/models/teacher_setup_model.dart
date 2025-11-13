import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

/// نموذج إعدادات المعلم الشاملة
class TeacherSetupModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final List<EducationLevel> educationLevels; // المراحل التي يدرسها
  final Map<EducationLevel, List<int>> gradesByLevel; // الصفوف لكل مرحلة
  final Map<String, List<String>>
      sectionsByGrade; // الفصول لكل صف (مفتاح: level_grade، قيمة: قائمة الفصول)
  final List<String> subjects; // المواد التي يدرسها
  final bool isSetupComplete; // هل تم إكمال الإعداد
  final DateTime createdAt;
  final DateTime updatedAt;

  TeacherSetupModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.educationLevels,
    required this.gradesByLevel,
    required this.sectionsByGrade,
    required this.subjects,
    this.isSetupComplete = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// الحصول على جميع الصفوف
  List<int> get allGrades {
    final grades = <int>[];
    for (final gradeList in gradesByLevel.values) {
      grades.addAll(gradeList);
    }
    return grades.toSet().toList()..sort();
  }

  /// الحصول على جميع الفصول المحتملة (مرحلة + صف + فصل)
  List<ClassInfo> get allClasses {
    final classes = <ClassInfo>[];

    for (final level in educationLevels) {
      final grades = gradesByLevel[level] ?? [];
      for (final grade in grades) {
        final gradeKey = '${level.toString().split('.').last}_$grade';
        final sections = sectionsByGrade[gradeKey] ?? [];
        for (final section in sections) {
          classes.add(ClassInfo(
            educationLevel: level,
            grade: grade,
            section: section,
          ));
        }
      }
    }

    return classes;
  }

  /// الحصول على الفصول لصف معين
  List<String> getSectionsForGrade(EducationLevel level, int grade) {
    final gradeKey = '${level.toString().split('.').last}_$grade';
    return sectionsByGrade[gradeKey] ?? [];
  }

  /// إضافة فصول لصف معين
  TeacherSetupModel setSectionsForGrade(
      EducationLevel level, int grade, List<String> sections) {
    final gradeKey = '${level.toString().split('.').last}_$grade';
    final newSectionsByGrade = Map<String, List<String>>.from(sectionsByGrade);
    newSectionsByGrade[gradeKey] = sections;

    return copyWith(sectionsByGrade: newSectionsByGrade);
  }

  /// الحصول على جميع الفصول المستخدمة (للتوافق مع الكود القديم)
  List<String> get allSections {
    final allSections = <String>{};
    for (final sections in sectionsByGrade.values) {
      allSections.addAll(sections);
    }
    return allSections.toList()..sort();
  }

  // تحويل من Firestore
  factory TeacherSetupModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // تحويل gradesByLevel من Map
    final Map<EducationLevel, List<int>> gradesByLevel = {};
    final gradesData = data['gradesByLevel'] as Map<String, dynamic>? ?? {};

    for (final entry in gradesData.entries) {
      final level = EducationLevel.values.firstWhere(
        (e) => e.toString().split('.').last == entry.key,
        orElse: () => EducationLevel.middle,
      );
      gradesByLevel[level] = List<int>.from(entry.value ?? []);
    }

    // تحويل sectionsByGrade من Map أو من sections القديمة للتوافق
    final Map<String, List<String>> sectionsByGrade = {};

    if (data.containsKey('sectionsByGrade')) {
      // النسخة الجديدة
      final sectionsData =
          data['sectionsByGrade'] as Map<String, dynamic>? ?? {};
      for (final entry in sectionsData.entries) {
        sectionsByGrade[entry.key] = List<String>.from(entry.value ?? []);
      }
    } else if (data.containsKey('sections')) {
      // التوافق مع النسخة القديمة - تطبيق نفس الفصول على جميع الصفوف
      final oldSections = List<String>.from(data['sections'] ?? []);
      for (final entry in gradesData.entries) {
        final grades = List<int>.from(entry.value ?? []);
        for (final grade in grades) {
          final gradeKey = '${entry.key}_$grade';
          sectionsByGrade[gradeKey] = oldSections;
        }
      }
    }

    return TeacherSetupModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      educationLevels: (data['educationLevels'] as List<dynamic>?)
              ?.map((e) => EducationLevel.values.firstWhere(
                    (level) => level.toString().split('.').last == e,
                    orElse: () => EducationLevel.middle,
                  ))
              .toList() ??
          [],
      gradesByLevel: gradesByLevel,
      sectionsByGrade: sectionsByGrade,
      subjects: List<String>.from(data['subjects'] ?? []),
      isSetupComplete: data['isSetupComplete'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // تحويل إلى Firestore
  Map<String, dynamic> toFirestore() {
    // تحويل gradesByLevel إلى Map
    final Map<String, dynamic> gradesData = {};
    for (final entry in gradesByLevel.entries) {
      gradesData[entry.key.toString().split('.').last] = entry.value;
    }

    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'educationLevels':
          educationLevels.map((e) => e.toString().split('.').last).toList(),
      'gradesByLevel': gradesData,
      'sectionsByGrade': sectionsByGrade,
      'subjects': subjects,
      'isSetupComplete': isSetupComplete,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // نسخ مع تعديل
  TeacherSetupModel copyWith({
    String? teacherName,
    List<EducationLevel>? educationLevels,
    Map<EducationLevel, List<int>>? gradesByLevel,
    Map<String, List<String>>? sectionsByGrade,
    List<String>? subjects,
    bool? isSetupComplete,
    DateTime? updatedAt,
  }) {
    return TeacherSetupModel(
      id: id,
      teacherId: teacherId,
      teacherName: teacherName ?? this.teacherName,
      educationLevels: educationLevels ?? this.educationLevels,
      gradesByLevel: gradesByLevel ?? this.gradesByLevel,
      sectionsByGrade: sectionsByGrade ?? this.sectionsByGrade,
      subjects: subjects ?? this.subjects,
      isSetupComplete: isSetupComplete ?? this.isSetupComplete,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// التحقق من صحة الإعداد
  bool get isValid {
    return educationLevels.isNotEmpty &&
        gradesByLevel.isNotEmpty &&
        sectionsByGrade.isNotEmpty &&
        subjects.isNotEmpty;
  }

  /// الحصول على الصفوف لمرحلة معينة
  List<int> getGradesForLevel(EducationLevel level) {
    return gradesByLevel[level] ?? [];
  }

  /// إضافة مرحلة تعليمية
  TeacherSetupModel addEducationLevel(EducationLevel level, List<int> grades) {
    final newLevels = List<EducationLevel>.from(educationLevels);
    if (!newLevels.contains(level)) {
      newLevels.add(level);
    }

    final newGradesByLevel = Map<EducationLevel, List<int>>.from(gradesByLevel);
    newGradesByLevel[level] = grades;

    return copyWith(
      educationLevels: newLevels,
      gradesByLevel: newGradesByLevel,
    );
  }

  /// حذف مرحلة تعليمية
  TeacherSetupModel removeEducationLevel(EducationLevel level) {
    final newLevels = List<EducationLevel>.from(educationLevels)..remove(level);
    final newGradesByLevel = Map<EducationLevel, List<int>>.from(gradesByLevel)
      ..remove(level);

    return copyWith(
      educationLevels: newLevels,
      gradesByLevel: newGradesByLevel,
    );
  }
}

/// معلومات الفصل
class ClassInfo {
  final EducationLevel educationLevel;
  final int grade;
  final String section;

  ClassInfo({
    required this.educationLevel,
    required this.grade,
    required this.section,
  });

  String get displayName {
    final levelName =
        educationLevel == EducationLevel.middle ? 'متوسط' : 'ثانوي';
    return '$levelName - الصف $grade$section';
  }

  String get key =>
      '${educationLevel.toString().split('.').last}_${grade}_$section';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClassInfo &&
        other.educationLevel == educationLevel &&
        other.grade == grade &&
        other.section == section;
  }

  @override
  int get hashCode =>
      educationLevel.hashCode ^ grade.hashCode ^ section.hashCode;
}
