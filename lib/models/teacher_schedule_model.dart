import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

/// نموذج حصة واحدة في الجدول الدراسي
class SchedulePeriod {
  final WeekDay day;
  final int period; // الحصة (1-6)
  final String subject; // المادة
  final bool isEmpty; // هل الحصة فارغة

  SchedulePeriod({
    required this.day,
    required this.period,
    required this.subject,
    this.isEmpty = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'day': day.toString().split('.').last,
      'period': period,
      'subject': subject,
      'isEmpty': isEmpty,
    };
  }

  factory SchedulePeriod.fromMap(Map<String, dynamic> map) {
    return SchedulePeriod(
      day: WeekDay.values.firstWhere(
        (e) => e.toString().split('.').last == map['day'],
        orElse: () => WeekDay.sunday,
      ),
      period: map['period'] ?? 1,
      subject: map['subject'] ?? '',
      isEmpty: map['isEmpty'] ?? false,
    );
  }

  SchedulePeriod copyWith({
    WeekDay? day,
    int? period,
    String? subject,
    bool? isEmpty,
  }) {
    return SchedulePeriod(
      day: day ?? this.day,
      period: period ?? this.period,
      subject: subject ?? this.subject,
      isEmpty: isEmpty ?? this.isEmpty,
    );
  }
}

/// أيام الأسبوع
enum WeekDay {
  sunday, // الأحد
  monday, // الاثنين
  tuesday, // الثلاثاء
  wednesday, // الأربعاء
  thursday, // الخميس
}

extension WeekDayExtension on WeekDay {
  String get arabicName {
    switch (this) {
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
}

/// نموذج الجدول الدراسي للمعلم
class TeacherScheduleModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final EducationLevel educationLevel;
  final int grade;
  final String section;
  final List<SchedulePeriod> periods; // جميع الحصص في الأسبوع
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  TeacherScheduleModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.educationLevel,
    required this.grade,
    required this.section,
    required this.periods,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  /// مفتاح الفصل الفريد
  String get classKey =>
      '${educationLevel.toString().split('.').last}_${grade}_$section';

  /// اسم الفصل للعرض
  String get displayName {
    final levelName =
        educationLevel == EducationLevel.middle ? 'متوسط' : 'ثانوي';
    return '$levelName - الصف $grade$section';
  }

  // تحويل من Firestore
  factory TeacherScheduleModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return TeacherScheduleModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString().split('.').last == data['educationLevel'],
        orElse: () => EducationLevel.middle,
      ),
      grade: data['grade'] ?? 1,
      section: data['section'] ?? 'أ',
      periods: (data['periods'] as List<dynamic>?)
              ?.map((e) => SchedulePeriod.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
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
      'periods': periods.map((p) => p.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  // نسخ مع تعديل
  TeacherScheduleModel copyWith({
    String? teacherName,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    List<SchedulePeriod>? periods,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return TeacherScheduleModel(
      id: id,
      teacherId: teacherId,
      teacherName: teacherName ?? this.teacherName,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      periods: periods ?? this.periods,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
    );
  }

  /// الحصول على حصة معينة
  SchedulePeriod? getPeriod(WeekDay day, int period) {
    try {
      return periods.firstWhere(
        (p) => p.day == day && p.period == period,
      );
    } catch (e) {
      return null;
    }
  }

  /// التحقق من وجود تعارض مع جدول آخر
  bool hasConflictWith(TeacherScheduleModel other) {
    if (classKey != other.classKey) return false;

    for (final period in periods) {
      if (period.isEmpty) continue;

      final otherPeriod = other.getPeriod(period.day, period.period);
      if (otherPeriod != null && !otherPeriod.isEmpty) {
        return true;
      }
    }
    return false;
  }

  /// الحصول على جميع المواد في الجدول
  List<String> get allSubjects {
    return periods
        .where((p) => !p.isEmpty && p.subject.isNotEmpty)
        .map((p) => p.subject)
        .toSet()
        .toList();
  }
}
