import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// أسباب التواصل مع أولياء الأمور
enum CommunicationReason {
  appreciation, // تكريم
  absence, // غياب
  lateness, // تأخر
  academicPerformance, // الأداء الدراسي
  behavior, // سلوك
  other // أخرى
}

/// طرق التواصل
enum CommunicationMethod {
  phoneCall, // مكالمة هاتفية
  message, // رسالة
  platform, // المنصة
  whatsapp, // واتساب
  inPerson, // حضوري
  paperNotice, // إشعار ورقي
  other // أخرى
}

/// من قام بالتواصل
enum CommunicationInitiator {
  studentAdvisor, // الموجه الطلابي
  studentDeputy, // الوكيل الطلابي
  principal, // قائد المدرسة
  vicePrincipal, // وكيل المدرسة
  teacher, // المعلم
  other // آخر
}

/// حالة التقرير
enum CommunicationStatus {
  draft, // مسودة
  submitted, // مرسل للمراجعة
  approved, // معتمد
  rejected, // مرفوض
  sent // تم الإرسال لولي الأمر
}

/// نموذج تقرير التواصل مع أولياء الأمور
class ParentCommunicationModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final String studentName;
  final DateTime communicationDate;
  final String classGrade; // الصف/الفصل
  final String semester; // الفصل الدراسي
  final String notes; // ملاحظة
  final CommunicationReason reason;
  final String? customReason; // سبب مخصص إذا كان "أخرى"
  final CommunicationMethod method;
  final String? customMethod; // طريقة مخصصة إذا كانت "أخرى"
  final CommunicationInitiator initiator;
  final String? customInitiator; // مبادر مخصص إذا كان "آخر"
  final String communicationGoal; // الهدف من التواصل
  final String? otherPersonName; // اسم آخر (مدير المدرسة/اسم المدير)
  final CommunicationStatus status;
  final String? rejectionReason; // سبب الرفض إذا كان مرفوض
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? approvedBy; // معتمد من قبل (ID المدير)
  final String? approvedByName; // اسم المعتمد
  final DateTime? approvedAt; // تاريخ الاعتماد

  // معلومات المؤسسة الثابتة
  static const String schoolName = "متوسطة وثانوية نخبة الشمال برفحاء";
  static const String educationDepartment =
      "إدارة التعليم بمنطقة الحدود الشمالية";
  static const String ministry = "وزارة التعليم";

  const ParentCommunicationModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.studentName,
    required this.communicationDate,
    required this.classGrade,
    required this.semester,
    required this.notes,
    required this.reason,
    this.customReason,
    required this.method,
    this.customMethod,
    required this.initiator,
    this.customInitiator,
    required this.communicationGoal,
    this.otherPersonName,
    required this.status,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
    this.approvedBy,
    this.approvedByName,
    this.approvedAt,
  });

  /// تحويل من Firestore
  factory ParentCommunicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ParentCommunicationModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      studentName: data['studentName'] ?? '',
      communicationDate: (data['communicationDate'] as Timestamp).toDate(),
      classGrade: data['classGrade'] ?? '',
      semester: data['semester'] ?? '',
      notes: data['notes'] ?? '',
      reason: CommunicationReason.values.firstWhere(
        (e) => e.toString() == 'CommunicationReason.${data['reason']}',
        orElse: () => CommunicationReason.other,
      ),
      customReason: data['customReason'],
      method: CommunicationMethod.values.firstWhere(
        (e) => e.toString() == 'CommunicationMethod.${data['method']}',
        orElse: () => CommunicationMethod.other,
      ),
      customMethod: data['customMethod'],
      initiator: CommunicationInitiator.values.firstWhere(
        (e) => e.toString() == 'CommunicationInitiator.${data['initiator']}',
        orElse: () => CommunicationInitiator.other,
      ),
      customInitiator: data['customInitiator'],
      communicationGoal: data['communicationGoal'] ?? '',
      otherPersonName: data['otherPersonName'],
      status: CommunicationStatus.values.firstWhere(
        (e) => e.toString() == 'CommunicationStatus.${data['status']}',
        orElse: () => CommunicationStatus.draft,
      ),
      rejectionReason: data['rejectionReason'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      approvedBy: data['approvedBy'],
      approvedByName: data['approvedByName'],
      approvedAt: data['approvedAt'] != null
          ? (data['approvedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// تحويل إلى Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'studentName': studentName,
      'communicationDate': Timestamp.fromDate(communicationDate),
      'classGrade': classGrade,
      'semester': semester,
      'notes': notes,
      'reason': reason.toString().split('.').last,
      'customReason': customReason,
      'method': method.toString().split('.').last,
      'customMethod': customMethod,
      'initiator': initiator.toString().split('.').last,
      'customInitiator': customInitiator,
      'communicationGoal': communicationGoal,
      'otherPersonName': otherPersonName,
      'status': status.toString().split('.').last,
      'rejectionReason': rejectionReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'approvedBy': approvedBy,
      'approvedByName': approvedByName,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
    };
  }

  /// نسخ مع تعديل
  ParentCommunicationModel copyWith({
    String? id,
    String? studentName,
    DateTime? communicationDate,
    String? classGrade,
    String? semester,
    String? notes,
    CommunicationReason? reason,
    String? customReason,
    CommunicationMethod? method,
    String? customMethod,
    CommunicationInitiator? initiator,
    String? customInitiator,
    String? communicationGoal,
    String? otherPersonName,
    CommunicationStatus? status,
    String? rejectionReason,
    DateTime? updatedAt,
    String? approvedBy,
    String? approvedByName,
    DateTime? approvedAt,
  }) {
    return ParentCommunicationModel(
      id: id ?? this.id,
      teacherId: teacherId,
      teacherName: teacherName,
      studentName: studentName ?? this.studentName,
      communicationDate: communicationDate ?? this.communicationDate,
      classGrade: classGrade ?? this.classGrade,
      semester: semester ?? this.semester,
      notes: notes ?? this.notes,
      reason: reason ?? this.reason,
      customReason: customReason ?? this.customReason,
      method: method ?? this.method,
      customMethod: customMethod ?? this.customMethod,
      initiator: initiator ?? this.initiator,
      customInitiator: customInitiator ?? this.customInitiator,
      communicationGoal: communicationGoal ?? this.communicationGoal,
      otherPersonName: otherPersonName ?? this.otherPersonName,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedByName: approvedByName ?? this.approvedByName,
      approvedAt: approvedAt ?? this.approvedAt,
    );
  }

  /// الحصول على نص سبب التواصل بالعربية
  String get reasonArabic {
    switch (reason) {
      case CommunicationReason.appreciation:
        return 'تكريم';
      case CommunicationReason.absence:
        return 'غياب';
      case CommunicationReason.lateness:
        return 'تأخر';
      case CommunicationReason.academicPerformance:
        return 'الأداء الدراسي';
      case CommunicationReason.behavior:
        return 'سلوك';
      case CommunicationReason.other:
        return customReason ?? 'أخرى';
    }
  }

  /// الحصول على نص طريقة التواصل بالعربية
  String get methodArabic {
    switch (method) {
      case CommunicationMethod.phoneCall:
        return 'مكالمة هاتفية';
      case CommunicationMethod.message:
        return 'رسالة';
      case CommunicationMethod.platform:
        return 'المنصة';
      case CommunicationMethod.whatsapp:
        return 'واتساب';
      case CommunicationMethod.inPerson:
        return 'حضوري';
      case CommunicationMethod.paperNotice:
        return 'إشعار ورقي';
      case CommunicationMethod.other:
        return customMethod ?? 'أخرى';
    }
  }

  /// الحصول على نص المبادر بالتواصل بالعربية
  String get initiatorArabic {
    switch (initiator) {
      case CommunicationInitiator.studentAdvisor:
        return 'الموجه الطلابي';
      case CommunicationInitiator.studentDeputy:
        return 'الوكيل الطلابي';
      case CommunicationInitiator.principal:
        return 'قائد المدرسة';
      case CommunicationInitiator.vicePrincipal:
        return 'وكيل المدرسة';
      case CommunicationInitiator.teacher:
        return 'المعلم';
      case CommunicationInitiator.other:
        return customInitiator ?? 'آخر';
    }
  }

  /// الحصول على نص حالة التقرير بالعربية
  String get statusArabic {
    switch (status) {
      case CommunicationStatus.draft:
        return 'مسودة';
      case CommunicationStatus.submitted:
        return 'مرسل للمراجعة';
      case CommunicationStatus.approved:
        return 'معتمد';
      case CommunicationStatus.rejected:
        return 'مرفوض';
      case CommunicationStatus.sent:
        return 'تم الإرسال';
    }
  }

  /// لون حالة التقرير
  Color get statusColor {
    switch (status) {
      case CommunicationStatus.draft:
        return Colors.grey;
      case CommunicationStatus.submitted:
        return Colors.orange;
      case CommunicationStatus.approved:
        return Colors.green;
      case CommunicationStatus.rejected:
        return Colors.red;
      case CommunicationStatus.sent:
        return Colors.blue;
    }
  }
}
