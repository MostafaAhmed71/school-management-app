import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

enum WeekDay {
  sunday, // الأحد
  monday, // الاثنين
  tuesday, // الثلاثاء
  wednesday, // الأربعاء
  thursday // الخميس
}

class WeeklyPlanEntry {
  final WeekDay day;
  final int period; // الحصة (1-6)
  final String subject; // المادة
  final String lessonTopic; // موضوع الدرس

  WeeklyPlanEntry({
    required this.day,
    required this.period,
    required this.subject,
    required this.lessonTopic,
  });

  Map<String, dynamic> toMap() {
    return {
      'day': day.toString().split('.').last,
      'period': period,
      'subject': subject,
      'lessonTopic': lessonTopic,
    };
  }

  factory WeeklyPlanEntry.fromMap(Map<String, dynamic> map) {
    return WeeklyPlanEntry(
      day: WeekDay.values.firstWhere(
        (e) => e.toString() == 'WeekDay.${map['day']}',
        orElse: () => WeekDay.sunday,
      ),
      period: map['period'] ?? 1,
      subject: map['subject'] ?? '',
      lessonTopic: map['lessonTopic'] ?? '',
    );
  }

  // الحصول على اسم اليوم بالعربية
  String get dayArabic {
    switch (day) {
      case WeekDay.sunday:
        return 'الأحد';
      case WeekDay.monday:
        return 'الاثنين';
      case WeekDay.tuesday:
        return 'الثلاثاء';
      case WeekDay.wednesday:
        return 'الأربعاء';
      case WeekDay.thursday:
        return 'الخميس';
    }
  }

  WeeklyPlanEntry copyWith({
    WeekDay? day,
    int? period,
    String? subject,
    String? lessonTopic,
  }) {
    return WeeklyPlanEntry(
      day: day ?? this.day,
      period: period ?? this.period,
      subject: subject ?? this.subject,
      lessonTopic: lessonTopic ?? this.lessonTopic,
    );
  }
}

class WeeklyPlanModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final EducationLevel educationLevel;
  final int grade; // الصف
  final String section; // الفصل
  final int weekNumber; // رقم الأسبوع (1-16)
  final List<WeeklyPlanEntry> entries; // جدول الأسبوع
  final DateTime createdAt;
  final DateTime updatedAt;

  WeeklyPlanModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.educationLevel,
    required this.grade,
    required this.section,
    required this.weekNumber,
    required this.entries,
    required this.createdAt,
    required this.updatedAt,
  });

  // تحويل من Firestore
  factory WeeklyPlanModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return WeeklyPlanModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString() == 'EducationLevel.${data['educationLevel']}',
        orElse: () => EducationLevel.middle,
      ),
      grade: data['grade'] ?? 1,
      section: data['section'] ?? 'أ',
      weekNumber: data['weekNumber'] ?? 1,
      entries: (data['entries'] as List<dynamic>?)
              ?.map((e) => WeeklyPlanEntry.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // تحويل إلى Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'educationLevel': educationLevel.toString().split('.').last,
      'grade': grade,
      'section': section,
      'weekNumber': weekNumber,
      'entries': entries.map((e) => e.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // نسخ مع تعديل
  WeeklyPlanModel copyWith({
    String? teacherName,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    int? weekNumber,
    List<WeeklyPlanEntry>? entries,
    DateTime? updatedAt,
  }) {
    return WeeklyPlanModel(
      id: id,
      teacherId: teacherId,
      teacherName: teacherName ?? this.teacherName,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      weekNumber: weekNumber ?? this.weekNumber,
      entries: entries ?? this.entries,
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

  // التحقق من تعارض الحصص
  static bool hasConflict(
    List<WeeklyPlanModel> existingPlans,
    EducationLevel level,
    int grade,
    String section,
    int week,
    WeekDay day,
    int period,
  ) {
    return existingPlans.any((plan) =>
        plan.educationLevel == level &&
        plan.grade == grade &&
        plan.section == section &&
        plan.weekNumber == week &&
        plan.entries
            .any((entry) => entry.day == day && entry.period == period));
  }
}
