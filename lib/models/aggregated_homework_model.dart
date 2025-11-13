import 'homework_model.dart';
import 'user_model.dart';
import '../utils/helpers.dart';

/// نموذج الواجبات المجمعة لفصل واحد
class AggregatedHomework {
  final String classKey; // مثل: "ابتدائي_1_أ"
  final EducationLevel educationLevel;
  final int grade;
  final String section;
  final List<HomeworkModel> homeworks;
  final DateTime aggregationDate;

  AggregatedHomework({
    required this.classKey,
    required this.educationLevel,
    required this.grade,
    required this.section,
    required this.homeworks,
    required this.aggregationDate,
  });

  String get displayName =>
      '${Helpers.getGradeArabic(grade, educationLevel)} ($section)';

  /// الحصول على المواد الفريدة في الواجبات
  List<String> get uniqueSubjects {
    return homeworks.map((hw) => hw.subject).toSet().toList();
  }

  /// الحصول على المعلمين الفريدين في الواجبات
  List<String> get uniqueTeachers {
    return homeworks.map((hw) => hw.teacherName).toSet().toList();
  }

  /// التحقق من وجود واجبات
  bool get hasHomeworks => homeworks.isNotEmpty;

  /// عدد الواجبات
  int get homeworkCount => homeworks.length;

  /// الحصول على واجبات مادة معينة
  List<HomeworkModel> getHomeworksBySubject(String subject) {
    return homeworks.where((hw) => hw.subject == subject).toList();
  }

  /// الحصول على واجبات معلم معين
  List<HomeworkModel> getHomeworksByTeacher(String teacherName) {
    return homeworks.where((hw) => hw.teacherName == teacherName).toList();
  }

  /// تحويل إلى Map للتصدير
  Map<String, dynamic> toMap() {
    return {
      'classKey': classKey,
      'educationLevel': educationLevel.toString().split('.').last,
      'grade': grade,
      'section': section,
      'homeworkCount': homeworkCount,
      'uniqueSubjects': uniqueSubjects,
      'uniqueTeachers': uniqueTeachers,
      'aggregationDate': aggregationDate.toIso8601String(),
      'displayName': displayName,
    };
  }

  /// إنشاء من Map (مبسط - بدون الواجبات الفعلية)
  factory AggregatedHomework.fromMap(Map<String, dynamic> map) {
    return AggregatedHomework(
      classKey: map['classKey'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString().split('.').last == map['educationLevel'],
        orElse: () => EducationLevel.middle,
      ),
      grade: map['grade'] ?? 1,
      section: map['section'] ?? 'أ',
      homeworks: [], // سيتم تعبئتها من مصدر آخر
      aggregationDate: DateTime.parse(
          map['aggregationDate'] ?? DateTime.now().toIso8601String()),
    );
  }

  /// نسخ مع تعديل
  AggregatedHomework copyWith({
    String? classKey,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    List<HomeworkModel>? homeworks,
    DateTime? aggregationDate,
  }) {
    return AggregatedHomework(
      classKey: classKey ?? this.classKey,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      homeworks: homeworks ?? this.homeworks,
      aggregationDate: aggregationDate ?? this.aggregationDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AggregatedHomework &&
        other.classKey == classKey &&
        other.educationLevel == educationLevel &&
        other.grade == grade &&
        other.section == section &&
        other.aggregationDate == aggregationDate;
  }

  @override
  int get hashCode {
    return classKey.hashCode ^
        educationLevel.hashCode ^
        grade.hashCode ^
        section.hashCode ^
        aggregationDate.hashCode;
  }

  @override
  String toString() {
    return 'AggregatedHomework(classKey: $classKey, displayName: $displayName, homeworkCount: $homeworkCount)';
  }
}
