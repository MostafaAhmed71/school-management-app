import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

enum RequestStatus {
  pending,
  inProgress,
  completed,
  cancelled
}

class StudentRequestInfo {
  final String studentName;
  final EducationLevel educationLevel;
  final int grade;
  final String section;
  final List<String> requestedSubjects;

  StudentRequestInfo({
    required this.studentName,
    required this.educationLevel,
    required this.grade,
    required this.section,
    required this.requestedSubjects,
  });

  Map<String, dynamic> toMap() {
    return {
      'studentName': studentName,
      'educationLevel': educationLevel.toString().split('.').last,
      'grade': grade,
      'section': section,
      'requestedSubjects': requestedSubjects,
    };
  }

  factory StudentRequestInfo.fromMap(Map<String, dynamic> map) {
    return StudentRequestInfo(
      studentName: map['studentName'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString().split('.').last == map['educationLevel'],
        orElse: () => EducationLevel.middle,
      ),
      grade: map['grade'] ?? 1,
      section: (map['section'] ?? '').toString(),
      requestedSubjects: List<String>.from(map['requestedSubjects'] ?? []),
    );
  }

  StudentRequestInfo copyWith({
    String? studentName,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    List<String>? requestedSubjects,
  }) {
    return StudentRequestInfo(
      studentName: studentName ?? this.studentName,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      requestedSubjects: requestedSubjects ?? this.requestedSubjects,
    );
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
    final sectionSuffix = section.trim().isNotEmpty ? ' $section' : '';
    return '$educationLevelArabic - الصف $grade$sectionSuffix';
  }
}

class ParentObservationRequestModel {
  final String id;
  final String parentName;
  final String parentPhone;
  final List<StudentRequestInfo> students;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? linkedReportId;
  final String? processedBy;
  final String? processedByName;
  final DateTime? completedAt;

  ParentObservationRequestModel({
    required this.id,
    required this.parentName,
    required this.parentPhone,
    required this.students,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.linkedReportId,
    this.processedBy,
    this.processedByName,
    this.completedAt,
  });

  factory ParentObservationRequestModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return ParentObservationRequestModel(
      id: doc.id,
      parentName: data['parentName'] ?? '',
      parentPhone: data['parentPhone'] ?? '',
      students: (data['students'] as List<dynamic>?)
              ?.map((e) => StudentRequestInfo.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      status: RequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => RequestStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      linkedReportId: data['linkedReportId'],
      processedBy: data['processedBy'],
      processedByName: data['processedByName'],
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'parentName': parentName,
      'parentPhone': parentPhone,
      'students': students.map((s) => s.toMap()).toList(),
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'linkedReportId': linkedReportId,
      'processedBy': processedBy,
      'processedByName': processedByName,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  ParentObservationRequestModel copyWith({
    String? parentName,
    String? parentPhone,
    List<StudentRequestInfo>? students,
    RequestStatus? status,
    DateTime? updatedAt,
    String? linkedReportId,
    String? processedBy,
    String? processedByName,
    DateTime? completedAt,
  }) {
    return ParentObservationRequestModel(
      id: id,
      parentName: parentName ?? this.parentName,
      parentPhone: parentPhone ?? this.parentPhone,
      students: students ?? this.students,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      linkedReportId: linkedReportId ?? this.linkedReportId,
      processedBy: processedBy ?? this.processedBy,
      processedByName: processedByName ?? this.processedByName,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  String get statusArabic {
    switch (status) {
      case RequestStatus.pending:
        return 'قيد الانتظار';
      case RequestStatus.inProgress:
        return 'قيد المعالجة';
      case RequestStatus.completed:
        return 'مكتمل';
      case RequestStatus.cancelled:
        return 'ملغي';
    }
  }

  String get formattedCreatedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  String get formattedCreatedDateTime {
    final hour = createdAt.hour > 12 ? createdAt.hour - 12 : createdAt.hour;
    final period = createdAt.hour >= 12 ? 'م' : 'ص';
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} - $hour:${createdAt.minute.toString().padLeft(2, '0')} $period';
  }

  List<String> get allRequestedSubjects {
    final subjects = <String>{};
    for (final student in students) {
      subjects.addAll(student.requestedSubjects);
    }
    return subjects.toList();
  }

  int get totalStudentsCount => students.length;

  int get totalSubjectsCount {
    final subjects = <String>{};
    for (final student in students) {
      subjects.addAll(student.requestedSubjects);
    }
    return subjects.length;
  }
}
