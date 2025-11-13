import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

enum ReportStatus {
  pending, // قيد الانتظار
  completed, // مكتمل
  cancelled // ملغي
}

class TeacherObservation {
  final String teacherId;
  final String teacherName;
  final String? phoneNumber; // رقم الجوال
  final String subject;
  final String? observations; // الملاحظات (null إذا لم يتم إضافتها بعد)
  final DateTime? submittedAt; // تاريخ الإرسال (null إذا لم يتم الإرسال بعد)

  TeacherObservation({
    required this.teacherId,
    required this.teacherName,
    this.phoneNumber,
    required this.subject,
    this.observations,
    this.submittedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'phoneNumber': phoneNumber,
      'subject': subject,
      'observations': observations,
      'submittedAt':
          submittedAt != null ? Timestamp.fromDate(submittedAt!) : null,
    };
  }

  factory TeacherObservation.fromMap(Map<String, dynamic> map) {
    return TeacherObservation(
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      phoneNumber: map['phoneNumber'],
      subject: map['subject'] ?? '',
      observations: map['observations'],
      submittedAt: map['submittedAt'] != null
          ? (map['submittedAt'] as Timestamp).toDate()
          : null,
    );
  }

  TeacherObservation copyWith({
    String? teacherId,
    String? teacherName,
    String? phoneNumber,
    String? subject,
    String? observations,
    DateTime? submittedAt,
  }) {
    return TeacherObservation(
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      subject: subject ?? this.subject,
      observations: observations ?? this.observations,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  // التحقق من إكمال الملاحظات
  bool get isCompleted => observations != null && observations!.isNotEmpty;
}

class StudentObservationReportModel {
  final String id;
  final String studentName;
  final String requestedBy; // معرف المدير الذي طلب التقرير
  final String requestedByName; // اسم المدير
  final List<TeacherObservation> teacherObservations; // ملاحظات المعلمين
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt; // تاريخ اكتمال التقرير
  final int? grade; // الصف
  final String? section; // الفصل
  final String? parentPhone; // رقم ولي الأمر (للاتصال عبر واتساب)
  final String? parentName; // اسم ولي الأمر
  final EducationLevel? educationLevel; // المرحلة التعليمية

  StudentObservationReportModel({
    required this.id,
    required this.studentName,
    required this.requestedBy,
    required this.requestedByName,
    required this.teacherObservations,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.grade,
    this.section,
    this.parentPhone,
    this.parentName,
    this.educationLevel,
  });

  // تحويل من Firestore
  factory StudentObservationReportModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // تحويل educationLevel من String إلى EducationLevel
    EducationLevel? educationLevel;
    if (data['educationLevel'] != null) {
      final levelString = data['educationLevel'] as String;
      educationLevel = EducationLevel.values.firstWhere(
        (e) => e.toString() == 'EducationLevel.$levelString',
        orElse: () => EducationLevel.middle,
      );
    }

    return StudentObservationReportModel(
      id: doc.id,
      studentName: data['studentName'] ?? '',
      requestedBy: data['requestedBy'] ?? '',
      requestedByName: data['requestedByName'] ?? '',
      teacherObservations: (data['teacherObservations'] as List<dynamic>?)
              ?.map(
                  (e) => TeacherObservation.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      status: ReportStatus.values.firstWhere(
        (e) => e.toString() == 'ReportStatus.${data['status']}',
        orElse: () => ReportStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      grade: data['grade'] as int?,
      section: data['section'] as String?,
      parentPhone: data['parentPhone'] as String?,
      parentName: data['parentName'] as String?,
      educationLevel: educationLevel,
    );
  }

  // تحويل إلى Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'studentName': studentName,
      'requestedBy': requestedBy,
      'requestedByName': requestedByName,
      'teacherObservations': teacherObservations.map((e) => e.toMap()).toList(),
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'grade': grade,
      'section': section,
      'parentPhone': parentPhone,
      'parentName': parentName,
      'educationLevel': educationLevel?.toString().split('.').last,
    };
  }

  // نسخ مع تعديل
  StudentObservationReportModel copyWith({
    String? studentName,
    String? requestedBy,
    String? requestedByName,
    List<TeacherObservation>? teacherObservations,
    ReportStatus? status,
    DateTime? updatedAt,
    DateTime? completedAt,
    int? grade,
    String? section,
    String? parentPhone,
    String? parentName,
    EducationLevel? educationLevel,
  }) {
    return StudentObservationReportModel(
      id: id,
      studentName: studentName ?? this.studentName,
      requestedBy: requestedBy ?? this.requestedBy,
      requestedByName: requestedByName ?? this.requestedByName,
      teacherObservations: teacherObservations ?? this.teacherObservations,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      completedAt: completedAt ?? this.completedAt,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      parentPhone: parentPhone ?? this.parentPhone,
      parentName: parentName ?? this.parentName,
      educationLevel: educationLevel ?? this.educationLevel,
    );
  }

  // الحصول على نص الحالة بالعربية
  String get statusArabic {
    switch (status) {
      case ReportStatus.pending:
        return 'قيد الانتظار';
      case ReportStatus.completed:
        return 'مكتمل';
      case ReportStatus.cancelled:
        return 'ملغي';
    }
  }

  // الحصول على التاريخ المنسق
  String get formattedCreatedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  // الحصول على عدد المعلمين الذين أكملوا ملاحظاتهم
  int get completedObservationsCount {
    return teacherObservations.where((obs) => obs.isCompleted).length;
  }

  // الحصول على عدد المعلمين المطلوب منهم ملاحظات
  int get totalObservationsCount {
    return teacherObservations.length;
  }

  // التحقق من اكتمال جميع الملاحظات
  bool get isFullyCompleted {
    return teacherObservations.isNotEmpty &&
        teacherObservations.every((obs) => obs.isCompleted);
  }

  // التحقق من وجود ملاحظات مكتملة (للسماح بالتصدير حتى لو لم يكملها الجميع)
  bool get hasCompletedObservations {
    return completedObservationsCount > 0;
  }

  // الحصول على نسبة الإكمال
  double get completionPercentage {
    if (teacherObservations.isEmpty) return 0.0;
    return completedObservationsCount / totalObservationsCount;
  }

  // الحصول على قائمة المواد
  List<String> get subjects {
    return teacherObservations.map((obs) => obs.subject).toList();
  }

  // الحصول على قائمة المعلمين
  List<String> get teacherNames {
    return teacherObservations.map((obs) => obs.teacherName).toList();
  }

  // الحصول على ملاحظة معلم معين (الملاحظة الأولى فقط)
  TeacherObservation? getObservationByTeacher(String teacherId) {
    try {
      return teacherObservations
          .firstWhere((obs) => obs.teacherId == teacherId);
    } catch (e) {
      return null;
    }
  }

  // الحصول على جميع ملاحظات معلم معين (جميع المواد)
  List<TeacherObservation> getObservationsByTeacher(String teacherId) {
    return teacherObservations
        .where((obs) => obs.teacherId == teacherId)
        .toList();
  }

  // الحصول على الملاحظات المكتملة فقط
  List<TeacherObservation> get completedObservations {
    return teacherObservations.where((obs) => obs.isCompleted).toList();
  }

  // الحصول على الملاحظات المعلقة
  List<TeacherObservation> get pendingObservations {
    return teacherObservations.where((obs) => !obs.isCompleted).toList();
  }
}
