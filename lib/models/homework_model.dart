import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';
import '../services/firebase_service.dart';

enum HomeworkType {
  grammar, // قواعد واستماع
  conversation, // محادثة
  reading, // قراءة
}

class HomeworkModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final EducationLevel educationLevel;
  final int grade; // الصف (1-6 للابتدائي، 1-3 للمتوسط/ثانوي)
  final List<String> sections; // الفصول (أ، ب، ج، د)
  final String subject; // المادة
  final String lessonTopic; // موضوع الدرس
  final int? pageNumber; // رقم الصفحة (اختياري)
  final String homeworkText; // نص الواجب
  final HomeworkType type; // نوع الواجب (قواعد، محادثة، قراءة)
  final DateTime date; // تاريخ الواجب
  final DateTime createdAt;
  final DateTime updatedAt;

  HomeworkModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.educationLevel,
    required this.grade,
    required this.sections,
    required this.subject,
    required this.lessonTopic,
    this.pageNumber,
    required this.homeworkText,
    required this.type,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
  });

  // تحويل من Firestore
  factory HomeworkModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // تحويل نوع الواجب من نص إلى enum
    HomeworkType type = HomeworkType.grammar; // قيمة افتراضية
    if (data['type'] != null) {
      try {
        type = HomeworkType.values.firstWhere(
          (e) => e.toString() == 'HomeworkType.${data['type']}',
          orElse: () => HomeworkType.grammar,
        );
      } catch (e) {
        type = HomeworkType.grammar;
      }
    }

    return HomeworkModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString() == 'EducationLevel.${data['educationLevel']}',
        orElse: () => EducationLevel.middle,
      ),
      grade: data['grade'] ?? 1,
      sections: List<String>.from(data['sections'] ?? []),
      subject: data['subject'] ?? '',
      lessonTopic: data['lessonTopic'] ?? '',
      pageNumber: data['pageNumber'],
      homeworkText: data['homeworkText'] ?? '',
      type: type,
      date: (data['date'] as Timestamp).toDate(),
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
      'sections': sections,
      'subject': subject,
      'lessonTopic': lessonTopic,
      'pageNumber': pageNumber,
      'homeworkText': homeworkText,
      'type': type.toString().split('.').last, // تخزين اسم النوع فقط
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // نسخ مع تعديل
  HomeworkModel copyWith({
    String? teacherName,
    EducationLevel? educationLevel,
    int? grade,
    List<String>? sections,
    String? subject,
    String? lessonTopic,
    int? pageNumber,
    String? homeworkText,
    HomeworkType? type,
    DateTime? date,
    DateTime? updatedAt,
  }) {
    return HomeworkModel(
      id: id,
      teacherId: teacherId,
      teacherName: teacherName ?? this.teacherName,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      sections: sections ?? this.sections,
      subject: subject ?? this.subject,
      lessonTopic: lessonTopic ?? this.lessonTopic,
      pageNumber: pageNumber,
      homeworkText: homeworkText ?? this.homeworkText,
      type: type ?? this.type,
      date: date ?? this.date,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // التحقق من إمكانية التعديل (نفس اليوم فقط)
  bool canEdit() {
    final now = DateTime.now();
    final homeworkDate = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    return homeworkDate.isAtSameMomentAs(today);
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

  // الحصول على نص الفصول
  String get sectionsText => sections.join('، ');

  // الحصول على التاريخ المنسق
  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  // الحصول على نص نوع الواجب بالعربية
  String get typeArabic {
    switch (type) {
      case HomeworkType.grammar:
        return 'قواعد';
      case HomeworkType.conversation:
        return 'محادثة';
      case HomeworkType.reading:
        return 'قراءة';
    }
  }

  // الحصول على توقيت الرفع المنسق
  String get formattedUploadTime {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} - ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  // الحصول على توقيت الرفع المنسق بالتفصيل
  String get detailedUploadTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'منذ لحظات';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return formattedUploadTime;
    }
  }

  // الحصول على رقم هاتف المعلم للتواصل
  Future<String?> getTeacherPhoneNumber() async {
    try {
      final firebase = FirebaseService.instance;
      final doc = await firebase.usersCollection.doc(teacherId).get();
      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>;
        return userData['phoneNumber'];
      }
    } catch (e) {
      // تم إزالة print statement لتحسين الأداء
    }
    return null;
  }
}
