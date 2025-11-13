import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/homework_model.dart';
import '../models/user_model.dart';
import '../utils/helpers.dart';
import 'firebase_service.dart';

class HomeworkService {
  static HomeworkService? _instance;
  static HomeworkService get instance => _instance ??= HomeworkService._();

  HomeworkService._();

  final FirebaseService _firebase = FirebaseService.instance;

  // Create homework
  Future<String> createHomework(HomeworkModel homework) async {
    try {
      final docRef =
          await _firebase.homeworksCollection.add(homework.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في إنشاء الواجب: $e');
    }
  }

  // Update homework
  Future<void> updateHomework(HomeworkModel homework) async {
    try {
      if (!homework.canEdit()) {
        throw Exception('لا يمكن تعديل الواجب إلا في نفس اليوم');
      }

      await _firebase.homeworksCollection
          .doc(homework.id)
          .update(homework.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث الواجب: $e');
    }
  }

  // Delete homework
  Future<void> deleteHomework(String homeworkId) async {
    try {
      final homework = await getHomeworkById(homeworkId);
      if (homework != null && !homework.canEdit()) {
        throw Exception('لا يمكن حذف الواجب إلا في نفس اليوم');
      }

      await _firebase.homeworksCollection.doc(homeworkId).delete();
    } catch (e) {
      throw Exception('خطأ في حذف الواجب: $e');
    }
  }

  // Get homework by ID
  Future<HomeworkModel?> getHomeworkById(String homeworkId) async {
    try {
      final doc = await _firebase.homeworksCollection.doc(homeworkId).get();
      if (doc.exists) {
        return HomeworkModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب الواجب: $e');
    }
  }

  // Get teacher's homeworks
  Stream<List<HomeworkModel>> getTeacherHomeworks(String teacherId) {
    // استخدام التصفية المحلية للترتيب لتجنب مشكلة الفهرس المركب
    return _firebase.homeworksCollection
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snapshot) {
      final homeworks =
          snapshot.docs.map((doc) => HomeworkModel.fromFirestore(doc)).toList();

      // ترتيب محلي حسب التاريخ (الأحدث أولاً)
      homeworks.sort((a, b) => b.date.compareTo(a.date));

      return homeworks;
    });
  }

  // Get homeworks by date range
  Future<List<HomeworkModel>> getHomeworksByDateRange({
    required String teacherId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      // استخدام التصفية المحلية للترتيب لتجنب مشكلة الفهرس المركب
      final snapshot = await _firebase.homeworksCollection
          .where('teacherId', isEqualTo: teacherId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      final homeworks =
          snapshot.docs.map((doc) => HomeworkModel.fromFirestore(doc)).toList();

      // ترتيب محلي حسب التاريخ (الأحدث أولاً)
      homeworks.sort((a, b) => b.date.compareTo(a.date));

      return homeworks;
    } catch (e) {
      throw Exception('خطأ في جلب الواجبات: $e');
    }
  }

  // Get homeworks by education level (for deputy/principal)
  Stream<List<HomeworkModel>> getHomeworksByEducationLevel(
    EducationLevel educationLevel,
  ) {
    final levelString = educationLevel.toString().split('.').last;

    // استخدام التصفية المحلية للترتيب لتجنب مشكلة الفهرس المركب
    return _firebase.homeworksCollection
        .where('educationLevel', isEqualTo: levelString)
        .snapshots()
        .map((snapshot) {
      final homeworks = snapshot.docs
          .map((doc) {
            try {
              final homework = HomeworkModel.fromFirestore(doc);
              return homework;
            } catch (e) {
              // تم إزالة print statement لتحسين الأداء
              return null;
            }
          })
          .where((homework) => homework != null)
          .cast<HomeworkModel>()
          .toList();

      // ترتيب محلي حسب التاريخ (الأحدث أولاً)
      homeworks.sort((a, b) => b.date.compareTo(a.date));

      return homeworks;
    });
  }

  // Get all homeworks (for principal) - محسن للمراقبة اليومية والأسبوعية
  Stream<List<HomeworkModel>> getAllHomeworks() {
    // للمراقبة اليومية والأسبوعية، نحتاج جميع الواجبات الحديثة
    // جلب الواجبات من آخر شهرين فقط لتحسين الأداء
    final twoMonthsAgo = DateTime.now().subtract(const Duration(days: 60));

    return _firebase.homeworksCollection
        .where('date', isGreaterThan: Timestamp.fromDate(twoMonthsAgo))
        .orderBy('date', descending: true)
        .limit(300) // زيادة الحد لضمان عدم فقدان البيانات الحديثة
        .snapshots()
        .map((snapshot) {
      final homeworks = snapshot.docs
          .map((doc) {
            try {
              return HomeworkModel.fromFirestore(doc);
            } catch (e) {
              // تم إزالة print statement لتحسين الأداء
              return null;
            }
          })
          .where((homework) => homework != null)
          .cast<HomeworkModel>()
          .toList();

      return homeworks;
    });
  }

  // Get homeworks by date for export
  Future<List<HomeworkModel>> getHomeworksForExport({
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    DateTime? date,
  }) async {
    try {
      // تم إزالة print statements لتحسين الأداء

      // استراتيجية بديلة لتجنب مشكلة الفهرس المفقود
      if (educationLevel != null && date != null) {
        return await _getHomeworksWithoutCompositeIndex(educationLevel, date);
      }

      Query query = _firebase.homeworksCollection;

      if (educationLevel != null) {
        final levelString = educationLevel.toString().split('.').last;
        query = query.where('educationLevel', isEqualTo: levelString);
      }

      if (grade != null) {
        query = query.where('grade', isEqualTo: grade);
      }

      if (date != null) {
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

        query = query
            .where('date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }
      final snapshot = await query.get();

      final homeworks = _processHomeworkDocuments(snapshot.docs);

      // ترتيب محلي حسب التاريخ (الأقدم أولاً)
      homeworks.sort((a, b) => a.date.compareTo(b.date));

      // تصفية الفصل إذا تم تحديده (لأن الفصل مخزن في مصفوفة)
      if (section != null) {
        return homeworks
            .where((homework) => homework.sections.contains(section))
            .toList();
      }

      return homeworks;
    } catch (e) {
      // تم إزالة print statement لتحسين الأداء

      // إذا فشل الاستعلام بسبب الفهرس، جرب الطريقة البديلة
      if (e.toString().contains('index') &&
          educationLevel != null &&
          date != null) {
        return await _getHomeworksWithoutCompositeIndex(educationLevel, date);
      }

      throw Exception('خطأ في جلب الواجبات للتصدير: $e');
    }
  }

  // طريقة بديلة لتجنب مشكلة الفهرس المركب
  Future<List<HomeworkModel>> _getHomeworksWithoutCompositeIndex(
    EducationLevel educationLevel,
    DateTime date,
  ) async {
    // تم إزالة print statement لتحسين الأداء

    final levelString = educationLevel.toString().split('.').last;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    // الحصول على جميع الواجبات للمستوى المحدد فقط
    final snapshot = await _firebase.homeworksCollection
        .where('educationLevel', isEqualTo: levelString)
        .get();

    // تم إزالة print statement لتحسين الأداء

    // تصفية التاريخ محلياً
    final filteredDocs = snapshot.docs.where((doc) {
      try {
        final data = doc.data() as Map<String, dynamic>?;

        // التحقق من وجود البيانات وحقل التاريخ
        if (data != null && data.containsKey('date') && data['date'] != null) {
          final docDate = (data['date'] as Timestamp).toDate();
          return docDate
                  .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
              docDate.isBefore(endOfDay.add(const Duration(seconds: 1)));
        }

        return false;
      } catch (e) {
        // تم إزالة print statement لتحسين الأداء
        return false;
      }
    }).toList();

    // تم إزالة print statement لتحسين الأداء

    return _processHomeworkDocuments(filteredDocs);
  }

  // معالجة مستندات الواجبات وتحويلها إلى نماذج
  List<HomeworkModel> _processHomeworkDocuments(
      List<QueryDocumentSnapshot> docs) {
    // تم إزالة print statement لتحسين الأداء

    final homeworks = <HomeworkModel>[];

    for (final doc in docs) {
      try {
        final homework = HomeworkModel.fromFirestore(doc);
        homeworks.add(homework);
      } catch (e) {
        // تم إزالة print statements لتحسين الأداء
      }
    }

    // تم إزالة print statements لتحسين الأداء

    return homeworks;
  }

  // Group homeworks by grade and section for template export
  Map<String, List<HomeworkModel>> groupHomeworksForTemplate(
    List<HomeworkModel> homeworks,
  ) {
    final Map<String, List<HomeworkModel>> grouped = {};

    for (final homework in homeworks) {
      for (final section in homework.sections) {
        final key =
            '${Helpers.getGradeArabic(homework.grade, homework.educationLevel)} $section';
        if (!grouped.containsKey(key)) {
          grouped[key] = [];
        }
        grouped[key]!.add(homework);
      }
    }

    return grouped;
  }

  // Check if homework exists for same parameters
  Future<bool> homeworkExists({
    required String teacherId,
    required EducationLevel educationLevel,
    required int grade,
    required List<String> sections,
    required String subject,
    required DateTime date,
    String? excludeId,
  }) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      // استخدام استعلام بسيط بدون فهرس مركب
      // نحصل على جميع واجبات المعلم ونصفيها محلياً
      final snapshot = await _firebase.homeworksCollection
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (final doc in snapshot.docs) {
        if (excludeId != null && doc.id == excludeId) continue;

        final homework = HomeworkModel.fromFirestore(doc);

        // تطبيق التصفية المحلية للتاريخ
        final homeworkDate = homework.date;
        if (homeworkDate.isBefore(startOfDay) ||
            homeworkDate.isAfter(endOfDay)) {
          continue;
        }

        // تطبيق التصفية المحلية للمعايير الأخرى
        if (homework.educationLevel != educationLevel ||
            homework.grade != grade ||
            homework.subject != subject) {
          continue;
        }

        // Check if any section overlaps
        if (homework.sections.any((section) => sections.contains(section))) {
          return true;
        }
      }

      return false;
    } catch (e) {
      throw Exception('خطأ في التحقق من وجود الواجب: $e');
    }
  }
}
