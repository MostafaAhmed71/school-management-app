import '../models/homework_model.dart';
import '../models/user_model.dart';
import '../models/aggregated_homework_model.dart';
import 'firebase_service.dart';
import '../utils/constants.dart';

/// خدمة تجميع الواجبات حسب الفصل والمرحلة
class HomeworkAggregationService {
  static final HomeworkAggregationService _instance =
      HomeworkAggregationService._internal();
  factory HomeworkAggregationService() => _instance;
  HomeworkAggregationService._internal();

  static HomeworkAggregationService get instance => _instance;

  final FirebaseService _firebase = FirebaseService.instance;

  /// الحصول على جميع الفصول المتاحة لمرحلة معينة
  List<Map<String, dynamic>> _getAllAvailableClasses(
      EducationLevel educationLevel) {
    final List<Map<String, dynamic>> classes = [];
    final grades =
        AppConstants.gradesByLevel[educationLevel.toString().split('.').last] ??
            [];

    for (final grade in grades) {
      for (final section in AppConstants.defaultSections) {
        classes.add({
          'educationLevel': educationLevel,
          'grade': grade,
          'section': section,
          'classKey':
              '${educationLevel.toString().split('.').last}_${grade}_$section',
        });
      }
    }

    return classes;
  }

  /// تجميع الواجبات حسب الفصل لمرحلة معينة مع إنشاء قوالب فارغة للفصول بدون واجبات
  Future<List<AggregatedHomework>> aggregateHomeworksByLevel({
    required EducationLevel educationLevel,
    DateTime? date,
    bool includeEmptyClasses = true,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final startOfDay =
          DateTime(targetDate.year, targetDate.month, targetDate.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // الحصول على جميع الفصول المتاحة لهذه المرحلة
      final availableClasses = _getAllAvailableClasses(educationLevel);

      // جلب جميع الواجبات للمرحلة (بدون تصفية التاريخ في الاستعلام)
      final query = _firebase.homeworksCollection.where('educationLevel',
          isEqualTo: educationLevel.toString().split('.').last);

      final snapshot = await query.get();
      final allHomeworks =
          snapshot.docs.map((doc) => HomeworkModel.fromFirestore(doc)).toList();

      // تصفية التاريخ محلياً
      final homeworks = allHomeworks.where((homework) {
        return homework.date
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            homework.date.isBefore(endOfDay);
      }).toList();

      // تم العثور على ${homeworks.length} واجب للتاريخ المحدد

      // تجميع الواجبات حسب الفصل
      final Map<String, List<HomeworkModel>> groupedHomeworks = {};

      for (final homework in homeworks) {
        for (final section in homework.sections) {
          final classKey =
              '${educationLevel.toString().split('.').last}_${homework.grade}_$section';

          if (!groupedHomeworks.containsKey(classKey)) {
            groupedHomeworks[classKey] = [];
          }

          // التأكد من عدم إضافة نفس الواجب مرتين لنفس الفصل
          if (!groupedHomeworks[classKey]!.any((h) => h.id == homework.id)) {
            groupedHomeworks[classKey]!.add(homework);
          }
        }
      }

      // إنشاء قوالب للفصول حسب الخيار المحدد
      final List<AggregatedHomework> result = [];

      if (includeEmptyClasses) {
        // إنشاء قوالب لجميع الفصول (مع الفارغة)
        for (final classInfo in availableClasses) {
          final classKey = classInfo['classKey'] as String;
          final homeworksForClass = groupedHomeworks[classKey] ?? [];

          result.add(AggregatedHomework(
            classKey: classKey,
            educationLevel: classInfo['educationLevel'] as EducationLevel,
            grade: classInfo['grade'] as int,
            section: classInfo['section'] as String,
            homeworks: homeworksForClass,
            aggregationDate: targetDate,
          ));
        }
      } else {
        // إنشاء قوالب فقط للفصول التي بها واجبات
        for (final classKey in groupedHomeworks.keys) {
          final homeworksForClass = groupedHomeworks[classKey]!;

          // البحث عن معلومات الفصل
          final classInfo = availableClasses.firstWhere(
            (info) => info['classKey'] == classKey,
            orElse: () => {
              'classKey': classKey,
              'educationLevel': homeworksForClass.first.educationLevel,
              'grade': homeworksForClass.first.grade,
              'section': homeworksForClass.first.sections.first,
            },
          );

          result.add(AggregatedHomework(
            classKey: classKey,
            educationLevel: classInfo['educationLevel'] as EducationLevel,
            grade: classInfo['grade'] as int,
            section: classInfo['section'] as String,
            homeworks: homeworksForClass,
            aggregationDate: targetDate,
          ));
        }
      }

      // ترتيب النتائج حسب الصف والفصل
      result.sort((a, b) {
        final gradeComparison = a.grade.compareTo(b.grade);
        if (gradeComparison != 0) return gradeComparison;
        return a.section.compareTo(b.section);
      });

      return result;
    } catch (e) {
      throw Exception('خطأ في تجميع الواجبات: $e');
    }
  }

  /// تجميع الواجبات لجميع المراحل (للمدير فقط)
  Future<List<AggregatedHomework>> aggregateAllHomeworks({
    DateTime? date,
    bool includeEmptyClasses = true,
  }) async {
    try {
      final List<AggregatedHomework> allAggregated = [];

      for (final level in EducationLevel.values) {
        final levelHomeworks = await aggregateHomeworksByLevel(
          educationLevel: level,
          date: date,
          includeEmptyClasses: includeEmptyClasses,
        );
        allAggregated.addAll(levelHomeworks);
      }

      return allAggregated;
    } catch (e) {
      throw Exception('خطأ في تجميع جميع الواجبات: $e');
    }
  }

  /// تجميع الواجبات لفصل محدد
  Future<AggregatedHomework?> aggregateHomeworksForClass({
    required EducationLevel educationLevel,
    required int grade,
    required String section,
    DateTime? date,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final startOfDay =
          DateTime(targetDate.year, targetDate.month, targetDate.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // جلب الواجبات للفصل المحدد (بدون تصفية التاريخ في الاستعلام)
      final query = _firebase.homeworksCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .where('grade', isEqualTo: grade)
          .where('sections', arrayContains: section);

      final snapshot = await query.get();
      final allHomeworks =
          snapshot.docs.map((doc) => HomeworkModel.fromFirestore(doc)).toList();

      // تصفية التاريخ محلياً
      final homeworks = allHomeworks.where((homework) {
        return homework.date
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            homework.date.isBefore(endOfDay);
      }).toList();

      if (homeworks.isEmpty) {
        return null;
      }

      final classKey =
          '${educationLevel.toString().split('.').last}_${grade}_$section';

      return AggregatedHomework(
        classKey: classKey,
        educationLevel: educationLevel,
        grade: grade,
        section: section,
        homeworks: homeworks,
        aggregationDate: targetDate,
      );
    } catch (e) {
      throw Exception('خطأ في تجميع واجبات الفصل: $e');
    }
  }

  /// الحصول على إحصائيات الواجبات المجمعة
  Future<Map<String, dynamic>> getHomeworkStatistics({
    EducationLevel? educationLevel,
    DateTime? date,
  }) async {
    try {
      final List<AggregatedHomework> aggregated;

      if (educationLevel != null) {
        aggregated = await aggregateHomeworksByLevel(
          educationLevel: educationLevel,
          date: date,
        );
      } else {
        aggregated = await aggregateAllHomeworks(date: date);
      }

      final totalClasses = aggregated.length;
      final totalHomeworks =
          aggregated.fold(0, (total, item) => total + item.homeworks.length);
      final classesWithHomework =
          aggregated.where((item) => item.homeworks.isNotEmpty).length;

      // إحصائيات المواد
      final Map<String, int> subjectStats = {};
      for (final item in aggregated) {
        for (final homework in item.homeworks) {
          subjectStats[homework.subject] =
              (subjectStats[homework.subject] ?? 0) + 1;
        }
      }

      return {
        'totalClasses': totalClasses,
        'totalHomeworks': totalHomeworks,
        'classesWithHomework': classesWithHomework,
        'classesWithoutHomework': totalClasses - classesWithHomework,
        'subjectStats': subjectStats,
        'aggregationDate': date ?? DateTime.now(),
      };
    } catch (e) {
      throw Exception('خطأ في حساب إحصائيات الواجبات: $e');
    }
  }

  /// البحث في الواجبات المجمعة
  List<AggregatedHomework> searchAggregatedHomeworks(
    List<AggregatedHomework> homeworks,
    String query,
  ) {
    if (query.isEmpty) return homeworks;

    final lowerQuery = query.toLowerCase();
    return homeworks.where((item) {
      // البحث في اسم الفصل
      if (item.displayName.toLowerCase().contains(lowerQuery)) {
        return true;
      }

      // البحث في محتوى الواجبات
      return item.homeworks.any((homework) =>
          homework.subject.toLowerCase().contains(lowerQuery) ||
          homework.lessonTopic.toLowerCase().contains(lowerQuery) ||
          homework.homeworkText.toLowerCase().contains(lowerQuery) ||
          homework.teacherName.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  /// تصفية الواجبات المجمعة حسب المعايير
  List<AggregatedHomework> filterAggregatedHomeworks(
    List<AggregatedHomework> homeworks, {
    String? subject,
    int? minHomeworkCount,
    int? maxHomeworkCount,
  }) {
    return homeworks.where((item) {
      // تصفية حسب المادة
      if (subject != null && subject.isNotEmpty) {
        if (!item.homeworks.any((hw) => hw.subject == subject)) {
          return false;
        }
      }

      // تصفية حسب عدد الواجبات
      final homeworkCount = item.homeworks.length;
      if (minHomeworkCount != null && homeworkCount < minHomeworkCount) {
        return false;
      }
      if (maxHomeworkCount != null && homeworkCount > maxHomeworkCount) {
        return false;
      }

      return true;
    }).toList();
  }
}
