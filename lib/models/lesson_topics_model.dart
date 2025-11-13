import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

/// نموذج مواضيع الدروس لمادة معينة في صف وفصل محدد
class LessonTopicsModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final EducationLevel educationLevel;
  final int grade;
  final String section;
  final String subject; // المادة
  final List<String> topics; // قائمة مواضيع الدروس
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  LessonTopicsModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.educationLevel,
    required this.grade,
    required this.section,
    required this.subject,
    required this.topics,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  /// مفتاح فريد للمادة في الفصل
  String get subjectKey =>
      '${educationLevel.toString().split('.').last}_${grade}_${section}_$subject';

  /// مفتاح الفصل
  String get classKey =>
      '${educationLevel.toString().split('.').last}_${grade}_$section';

  /// اسم الفصل والمادة للعرض
  String get displayName {
    final levelName =
        educationLevel == EducationLevel.middle ? 'متوسط' : 'ثانوي';
    return '$subject - $levelName الصف $grade$section';
  }

  // تحويل من Firestore
  factory LessonTopicsModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return LessonTopicsModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      educationLevel: EducationLevel.values.firstWhere(
        (e) => e.toString().split('.').last == data['educationLevel'],
        orElse: () => EducationLevel.middle,
      ),
      grade: data['grade'] ?? 1,
      section: data['section'] ?? 'أ',
      subject: data['subject'] ?? '',
      topics: List<String>.from(data['topics'] ?? []),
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
      'subject': subject,
      'topics': topics,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  // نسخ مع تعديل
  LessonTopicsModel copyWith({
    String? teacherName,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    String? subject,
    List<String>? topics,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return LessonTopicsModel(
      id: id,
      teacherId: teacherId,
      teacherName: teacherName ?? this.teacherName,
      educationLevel: educationLevel ?? this.educationLevel,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      subject: subject ?? this.subject,
      topics: topics ?? this.topics,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
    );
  }

  /// إضافة موضوع جديد
  LessonTopicsModel addTopic(String topic) {
    if (topics.contains(topic)) return this;

    final newTopics = List<String>.from(topics)..add(topic);
    return copyWith(topics: newTopics);
  }

  /// حذف موضوع
  LessonTopicsModel removeTopic(String topic) {
    final newTopics = List<String>.from(topics)..remove(topic);
    return copyWith(topics: newTopics);
  }

  /// تحديث موضوع
  LessonTopicsModel updateTopic(int index, String newTopic) {
    if (index < 0 || index >= topics.length) return this;

    final newTopics = List<String>.from(topics);
    newTopics[index] = newTopic;
    return copyWith(topics: newTopics);
  }

  /// إعادة ترتيب المواضيع
  LessonTopicsModel reorderTopics(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= topics.length ||
        newIndex < 0 ||
        newIndex >= topics.length) {
      return this;
    }

    final newTopics = List<String>.from(topics);
    final item = newTopics.removeAt(oldIndex);
    newTopics.insert(newIndex, item);
    return copyWith(topics: newTopics);
  }
}
