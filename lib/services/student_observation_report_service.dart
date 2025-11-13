import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_observation_report_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';
import 'firebase_service.dart';
import 'notification_service.dart';
import '../utils/app_logger.dart';
import '../utils/helpers.dart';

/// معلومات المعلم للطريقة الجديدة
class TeacherInfo {
  final String id;
  final String name;
  final List<String> subjects;
  final List<String> educationLevels;
  final List<int> grades;

  TeacherInfo({
    required this.id,
    required this.name,
    required this.subjects,
    required this.educationLevels,
    required this.grades,
  });

  /// الحصول على نص وصفي للمراحل والصفوف
  String get levelsAndGradesDescription {
    final descriptions = <String>[];

    for (final level in educationLevels) {
      final levelGrades = grades.where((grade) {
        // تحديد الصفوف المناسبة لكل مرحلة
        switch (level) {
          case 'middle':
            return grade >= 1 && grade <= 3;
          case 'high':
            return grade >= 1 && grade <= 3;
          default:
            return false;
        }
      }).toList();

      if (levelGrades.isNotEmpty) {
        final levelName = _getLevelNameInArabic(level);
        final gradeNames =
            levelGrades.map((g) => _getGradeNameInArabic(g)).join('، ');
        descriptions.add('$levelName ($gradeNames)');
      }
    }

    return descriptions.join(' - ');
  }

  String _getLevelNameInArabic(String level) {
    switch (level) {
      case 'middle':
        return 'متوسط';
      case 'high':
        return 'ثانوي';
      default:
        return level;
    }
  }

  String _getGradeNameInArabic(int grade) {
    switch (grade) {
      case 1:
        return 'الأول';
      case 2:
        return 'الثاني';
      case 3:
        return 'الثالث';
      case 4:
        return 'الرابع';
      case 5:
        return 'الخامس';
      case 6:
        return 'السادس';
      default:
        return 'الصف $grade';
    }
  }
}

class StudentObservationReportService {
  static StudentObservationReportService? _instance;
  static StudentObservationReportService get instance =>
      _instance ??= StudentObservationReportService._();

  StudentObservationReportService._();

  final FirebaseService _firebase = FirebaseService.instance;
  final NotificationService _notificationService = NotificationService.instance;

  // الحصول على مرجع المجموعة
  CollectionReference get _collection =>
      _firebase.firestore.collection('student_observation_reports');

  /// إنشاء تقرير ملاحظات جديد
  Future<String?> createReport({
    required String studentName,
    required String requestedBy,
    required String requestedByName,
    List<String>? subjects,
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    List<String>? selectedTeacherIds,
    Map<String, List<String>>? selectedSubjectsByTeacher,
    String? parentPhone,
    String? parentName,
  }) async {
    try {
      AppLogger.info('إنشاء تقرير ملاحظات جديد للطالب: $studentName');

      List<TeacherObservation> teacherObservations = [];

      // تحديد الطريقة المستخدمة
      if (selectedTeacherIds != null && selectedTeacherIds.isNotEmpty) {
        // الطريقة الجديدة: اختيار المعلمين مباشرة
        AppLogger.info('استخدام طريقة اختيار المعلمين المباشرة');
        teacherObservations = await _getTeacherObservationsByIds(
          selectedTeacherIds,
          selectedSubjectsByTeacher: selectedSubjectsByTeacher,
        );
      } else if (subjects != null &&
          educationLevel != null &&
          grade != null &&
          section != null) {
        // الطريقة الحالية: البحث بناءً على المواد والصف والفصل
        AppLogger.info('استخدام طريقة البحث بناءً على المواد والصف والفصل');
        teacherObservations = await _getTeachersForSubjects(
          subjects,
          educationLevel,
          grade,
          section,
        );

        // إذا لم يتم العثور على معلمين، إنشاء ملاحظات فارغة للمواد
        if (teacherObservations.isEmpty) {
          AppLogger.warning(
              'لم يتم العثور على معلمين للمواد المحددة، سيتم إنشاء التقرير بملاحظات فارغة');

          // إنشاء ملاحظات فارغة لكل مادة
          for (final subject in subjects) {
            teacherObservations.add(TeacherObservation(
              teacherId: '', // فارغ - سيتم تعيين معلم لاحقاً
              teacherName: 'لم يتم تعيين معلم بعد',
              phoneNumber: null,
              subject: subject,
            ));
          }
        }
      } else {
        AppLogger.error('معاملات غير صحيحة لإنشاء التقرير');
        return null;
      }

      final now = DateTime.now();
      final report = StudentObservationReportModel(
        id: '', // سيتم تعيينه من Firestore
        studentName: studentName,
        requestedBy: requestedBy,
        requestedByName: requestedByName,
        teacherObservations: teacherObservations,
        status: ReportStatus.pending,
        createdAt: now,
        updatedAt: now,
        grade: grade,
        section: section,
        parentPhone: parentPhone,
        parentName: parentName,
        educationLevel: educationLevel,
      );

      // طباعة معلومات التقرير قبل الحفظ
      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('📝 معلومات التقرير قبل الحفظ:');
      AppLogger.info('  - اسم الطالب: $studentName');
      AppLogger.info('  - الصف: ${grade ?? "null"}');
      AppLogger.info('  - الفصل: ${section ?? "null"}');
      AppLogger.info(
          '  - المرحلة التعليمية: ${educationLevel?.toString().split('.').last ?? "null"}');

      // عرض اسم الصف الكامل إذا كان متوفراً
      if (grade != null && educationLevel != null) {
        final gradeArabic = Helpers.getGradeArabic(grade, educationLevel);
        AppLogger.info('  - اسم الصف الكامل: $gradeArabic');
      }

      AppLogger.info('  - عدد ملاحظات المعلمين: ${teacherObservations.length}');
      for (var i = 0; i < teacherObservations.length; i++) {
        final obs = teacherObservations[i];
        AppLogger.info(
            '  - معلم ${i + 1}: ${obs.teacherName}, مادة: ${obs.subject}, جوال: ${obs.phoneNumber ?? "null"}');
      }
      AppLogger.info('═══════════════════════════════════════════════════════');

      // إضافة التقرير إلى قاعدة البيانات
      final docRef = await _collection.add(report.toFirestore());

      // إرسال إشعارات للمعلمين
      await _sendNotificationsToTeachers(
        reportId: docRef.id,
        studentName: studentName,
        teacherObservations: teacherObservations,
      );

      AppLogger.info('تم إنشاء التقرير بنجاح: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      AppLogger.error('خطأ في إنشاء التقرير: $e');
      return null;
    }
  }

  /// الحصول على المعلمين الذين يدرسون المواد المحددة
  Future<List<TeacherObservation>> _getTeachersForSubjects(
    List<String> subjects,
    EducationLevel educationLevel,
    int grade,
    String section,
  ) async {
    try {
      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('🚀 بدء البحث عن المعلمين للمواد المحددة');
      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('📋 المعاملات:');
      AppLogger.info('  - عدد المواد: ${subjects.length}');
      AppLogger.info('  - المواد: ${subjects.join(", ")}');
      AppLogger.info('  - المرحلة: $educationLevel');
      AppLogger.info('  - الصف: $grade');
      AppLogger.info('  - الفصل: $section');
      AppLogger.info('═══════════════════════════════════════════════════════');

      final teacherObservations = <TeacherObservation>[];
      final foundTeachers = <String, Map<String, dynamic>>{}; // لتجنب التكرار

      final educationLevelString = educationLevel.toString().split('.').last;

      // المصدر الأول: البحث في teacher_setups collection
      AppLogger.info('🔍 البحث في إعدادات المعلمين (teacher_setups)...');
      await _searchInTeacherSetups(
        subjects,
        educationLevelString,
        grade,
        section,
        foundTeachers,
        teacherObservations,
      );

      // المصدر الثاني: البحث في lesson_topics collection
      AppLogger.info('🔍 البحث في مواضيع الدروس (lesson_topics)...');
      await _searchInLessonTopics(
        subjects,
        educationLevelString,
        grade,
        section,
        foundTeachers,
        teacherObservations,
      );

      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('📊 النتائج النهائية:');
      AppLogger.info(
          '  - إجمالي ملاحظات المعلمين: ${teacherObservations.length}');
      AppLogger.info('  - عدد المعلمين الفريدين: ${foundTeachers.length}');

      // طباعة تفاصيل كل معلم
      for (final entry in foundTeachers.entries) {
        final teacherData = entry.value;
        final teacherName = teacherData['name'] as String;
        final subjectsSet = teacherData['subjects'] as Set<String>;
        AppLogger.info('  ✓ $teacherName: ${subjectsSet.join(", ")}');
      }

      AppLogger.info('═══════════════════════════════════════════════════════');

      if (teacherObservations.isEmpty) {
        AppLogger.warning(
            'لم يتم العثور على أي معلم يدرس المواد المطلوبة للصف المحدد');
        AppLogger.warning('المواد المطلوبة: $subjects');
        AppLogger.warning('المرحلة: $educationLevelString');
        AppLogger.warning('الصف: $grade');
      }

      return teacherObservations;
    } catch (e) {
      AppLogger.error('خطأ في الحصول على المعلمين: $e');
      return [];
    }
  }

  /// البحث في إعدادات المعلمين (teacher_setups)
  Future<void> _searchInTeacherSetups(
    List<String> subjects,
    String educationLevelString,
    int grade,
    String section,
    Map<String, Map<String, dynamic>> foundTeachers,
    List<TeacherObservation> teacherObservations,
  ) async {
    try {
      AppLogger.info('🔍 البحث عن ${subjects.length} مادة في teacher_setups');
      AppLogger.info('المواد المطلوبة: ${subjects.join(", ")}');

      final teacherSetupsQuery = await _firebase.firestore
          .collection('teacher_setups')
          .where('isSetupComplete', isEqualTo: true)
          .get();

      AppLogger.info(
          'عدد إعدادات المعلمين الموجودة: ${teacherSetupsQuery.docs.length}');

      for (final setupDoc in teacherSetupsQuery.docs) {
        try {
          final setupData = setupDoc.data();
          final teacherId = setupData['teacherId'] as String;
          final teacherName = setupData['teacherName'] as String;

          // التحقق من المراحل التعليمية
          final educationLevels =
              (setupData['educationLevels'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  [];

          if (!educationLevels.contains(educationLevelString)) {
            continue;
          }

          // التحقق من الصفوف للمرحلة المحددة
          final gradesByLevel =
              setupData['gradesByLevel'] as Map<String, dynamic>? ?? {};
          final gradesForLevel =
              (gradesByLevel[educationLevelString] as List<dynamic>?)
                      ?.map((e) => e as int)
                      .toList() ??
                  [];

          if (!gradesForLevel.contains(grade)) {
            continue;
          }

          // التحقق من الفصول للصف المحدد (اختياري - قد لا يكون الفصل محدداً)
          final sectionsByGrade =
              setupData['sectionsByGrade'] as Map<String, dynamic>? ?? {};
          final gradeKey = '${educationLevelString}_$grade';
          final sectionsForGrade = (sectionsByGrade[gradeKey] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          // إذا كان الفصل محدداً، تحقق من أنه موجود
          // إذا لم يكن الفصل محدداً في البيانات، لا تتخطى
          if (sectionsForGrade.isNotEmpty &&
              !sectionsForGrade.contains(section)) {
            AppLogger.debug('⚠️ المعلم $teacherName لا يدرس في الفصل $section');
            continue;
          }

          // التحقق من المواد
          final teacherSubjects = (setupData['subjects'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          AppLogger.debug(
              'معلم: $teacherName، مواده: ${teacherSubjects.join(", ")}');

          // إضافة المعلم إلى القائمة إذا لم يكن موجوداً
          if (!foundTeachers.containsKey(teacherId)) {
            foundTeachers[teacherId] = {
              'name': teacherName,
              'subjects': <String>{},
            };
          }

          // إضافة ملاحظة لكل مادة يدرسها المعلم من المواد المطلوبة
          int matchedSubjectsCount = 0;
          for (final subject in subjects) {
            if (teacherSubjects.contains(subject)) {
              // تجنب إضافة نفس المادة مرتين لنفس المعلم
              final teacherSubjectsSet =
                  foundTeachers[teacherId]!['subjects'] as Set<String>;
              if (!teacherSubjectsSet.contains(subject)) {
                teacherSubjectsSet.add(subject);
                matchedSubjectsCount++;
                AppLogger.info(
                    '✓ [teacher_setups] تم العثور على معلم $teacherName لمادة $subject في الصف $grade');

                // جلب رقم الجوال من بيانات المستخدم
                String? phoneNumber;
                try {
                  final userDoc =
                      await _firebase.usersCollection.doc(teacherId).get();
                  if (userDoc.exists) {
                    final userData = userDoc.data() as Map<String, dynamic>?;
                    phoneNumber = userData?['phoneNumber'] as String?;
                  }
                } catch (e) {
                  AppLogger.debug(
                      'لم يتمكن من جلب رقم الجوال للمعلم $teacherId: $e');
                }

                teacherObservations.add(TeacherObservation(
                  teacherId: teacherId,
                  teacherName: teacherName,
                  phoneNumber: phoneNumber,
                  subject: subject,
                ));
              }
            }
          }

          if (matchedSubjectsCount == 0) {
            AppLogger.debug(
                '⚠️ المعلم $teacherName لا يدرس أي من المواد المطلوبة');
          }
        } catch (setupError) {
          AppLogger.error(
              'خطأ في معالجة إعدادات المعلم ${setupDoc.id}: $setupError');
          continue;
        }
      }
    } catch (e) {
      AppLogger.error('خطأ في البحث في teacher_setups: $e');
    }
  }

  /// البحث في مواضيع الدروس (lesson_topics)
  Future<void> _searchInLessonTopics(
    List<String> subjects,
    String educationLevelString,
    int grade,
    String section,
    Map<String, Map<String, dynamic>> foundTeachers,
    List<TeacherObservation> teacherObservations,
  ) async {
    try {
      AppLogger.info('🔍 البحث عن ${subjects.length} مادة في lesson_topics');
      AppLogger.info('المواد المطلوبة: ${subjects.join(", ")}');

      // البحث في lesson_topics للمواد المطلوبة
      for (final subject in subjects) {
        AppLogger.info('🔎 البحث عن مادة: $subject');

        // محاولة البحث مع جميع الشروط
        var lessonTopicsQuery = await _firebase.firestore
            .collection('lesson_topics')
            .where('subject', isEqualTo: subject)
            .where('educationLevel', isEqualTo: educationLevelString)
            .where('grade', isEqualTo: grade)
            .where('section', isEqualTo: section)
            .get();

        AppLogger.info(
            'عدد مواضيع الدروس لمادة "$subject" في الصف $grade: ${lessonTopicsQuery.docs.length}');

        // إذا لم يتم العثور على نتائج، جرب بدون شرط الفصل
        if (lessonTopicsQuery.docs.isEmpty) {
          AppLogger.warning(
              '⚠️ لم يتم العثور على مواضيع دروس لمادة "$subject" في الصف $grade والفصل $section');
          AppLogger.info('🔄 محاولة البحث بدون شرط الفصل...');

          lessonTopicsQuery = await _firebase.firestore
              .collection('lesson_topics')
              .where('subject', isEqualTo: subject)
              .where('educationLevel', isEqualTo: educationLevelString)
              .where('grade', isEqualTo: grade)
              .get();

          AppLogger.info(
              'عدد مواضيع الدروس لمادة "$subject" في الصف $grade (بدون فصل): ${lessonTopicsQuery.docs.length}');
        }

        for (final topicDoc in lessonTopicsQuery.docs) {
          try {
            final topicData = topicDoc.data();
            final teacherId = topicData['teacherId'] as String;
            final teacherName = topicData['teacherName'] as String;
            final topicSection = topicData['section'] as String?;

            AppLogger.debug(
                'معالجة موضوع: $teacherName - $subject - فصل: $topicSection');

            // التحقق من أن المعلم لم يتم إضافته لهذه المادة من قبل
            if (!foundTeachers.containsKey(teacherId)) {
              foundTeachers[teacherId] = {
                'name': teacherName,
                'subjects': <String>{},
              };
            }

            final teacherSubjectsSet =
                foundTeachers[teacherId]!['subjects'] as Set<String>;
            if (!teacherSubjectsSet.contains(subject)) {
              teacherSubjectsSet.add(subject);
              AppLogger.info(
                  '✓ [lesson_topics] تم العثور على معلم $teacherName لمادة $subject في الصف $grade');

              // جلب رقم الجوال من بيانات المستخدم
              String? phoneNumber;
              try {
                final userDoc =
                    await _firebase.usersCollection.doc(teacherId).get();
                if (userDoc.exists) {
                  final userData = userDoc.data() as Map<String, dynamic>?;
                  phoneNumber = userData?['phoneNumber'] as String?;
                }
              } catch (e) {
                AppLogger.debug(
                    'لم يتمكن من جلب رقم الجوال للمعلم $teacherId: $e');
              }

              teacherObservations.add(TeacherObservation(
                teacherId: teacherId,
                teacherName: teacherName,
                phoneNumber: phoneNumber,
                subject: subject,
              ));
            } else {
              AppLogger.debug(
                  'تم تخطي المعلم $teacherName - المادة $subject موجودة بالفعل');
            }
          } catch (topicError) {
            AppLogger.error(
                'خطأ في معالجة موضوع الدرس ${topicDoc.id}: $topicError');
            continue;
          }
        }
      }

      AppLogger.info(
          '✅ انتهى البحث في lesson_topics - إجمالي الملاحظات: ${teacherObservations.length}');
    } catch (e) {
      AppLogger.error('خطأ في البحث في lesson_topics: $e');
    }
  }

  /// الحصول على ملاحظات المعلمين بناءً على معرفاتهم (للطريقة الجديدة)
  Future<List<TeacherObservation>> _getTeacherObservationsByIds(
    List<String> teacherIds, {
    Map<String, List<String>>? selectedSubjectsByTeacher,
  }) async {
    try {
      final teacherObservations = <TeacherObservation>[];

      AppLogger.info('البحث عن المعلمين بالمعرفات: $teacherIds');

      for (final teacherId in teacherIds) {
        try {
          // الحصول على بيانات المعلم من teacher_setups
          final setupDoc = await _firebase.firestore
              .collection('teacher_setups')
              .doc(teacherId)
              .get();

          if (!setupDoc.exists) {
            AppLogger.warning('لم يتم العثور على إعدادات المعلم: $teacherId');
            continue;
          }

          final setupData = setupDoc.data()!;
          final teacherName = setupData['teacherName'] as String;
          final allSubjects = (setupData['subjects'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          // جلب رقم الجوال من بيانات المستخدم في users collection
          String? phoneNumber;
          try {
            final userDoc =
                await _firebase.usersCollection.doc(teacherId).get();
            if (userDoc.exists) {
              final userData = userDoc.data() as Map<String, dynamic>?;
              phoneNumber = userData?['phoneNumber'] as String?;
              AppLogger.debug(
                  'تم جلب رقم الجوال للمعلم $teacherName: ${phoneNumber ?? "غير متوفر"}');
            }
          } catch (e) {
            AppLogger.warning(
                'لم يتمكن من جلب رقم الجوال للمعلم $teacherId: $e');
          }

          // الحصول على المواد المختارة للمعلم
          final selectedSubjects =
              selectedSubjectsByTeacher?[teacherId] ?? allSubjects;

          AppLogger.debug(
              'معلم: $teacherName، جميع المواد: $allSubjects، المواد المختارة: $selectedSubjects');

          // إنشاء ملاحظة لكل مادة مختارة
          for (final subject in selectedSubjects) {
            teacherObservations.add(TeacherObservation(
              teacherId: teacherId,
              teacherName: teacherName,
              phoneNumber: phoneNumber,
              subject: subject,
            ));
          }

          AppLogger.info(
              'تم إضافة ${selectedSubjects.length} ملاحظة للمعلم $teacherName (رقم الجوال: ${phoneNumber ?? "غير متوفر"})');
        } catch (teacherError) {
          AppLogger.error('خطأ في معالجة المعلم $teacherId: $teacherError');
          continue;
        }
      }

      AppLogger.info(
          'إجمالي الملاحظات المطلوبة: ${teacherObservations.length}');
      return teacherObservations;
    } catch (e) {
      AppLogger.error('خطأ في الحصول على ملاحظات المعلمين: $e');
      return [];
    }
  }

  /// إرسال إشعارات للمعلمين
  Future<void> _sendNotificationsToTeachers({
    required String reportId,
    required String studentName,
    required List<TeacherObservation> teacherObservations,
  }) async {
    try {
      AppLogger.info('📤 بدء إرسال الإشعارات للمعلمين');
      AppLogger.info('📤 عدد المعلمين: ${teacherObservations.length}');
      AppLogger.info('📤 reportId: $reportId');
      AppLogger.info('📤 studentName: $studentName');

      int sentCount = 0;
      int skippedCount = 0;

      for (final observation in teacherObservations) {
        // تخطي إرسال الإشعار إذا لم يتم تعيين معلم
        if (observation.teacherId.isEmpty) {
          AppLogger.warning(
              '⚠️ تخطي إرسال إشعار لمادة ${observation.subject} - لم يتم تعيين معلم');
          skippedCount++;
          continue;
        }

        try {
          AppLogger.info(
              '📤 إرسال إشعار للمعلم: ${observation.teacherId} - مادة: ${observation.subject}');

          await _notificationService.sendNotificationToUser(
            userId: observation.teacherId,
            title: 'طلب ملاحظات جديد',
            body:
                'مطلوب إضافة ملاحظات عن الطالب $studentName في مادة ${observation.subject}',
            type: NotificationType.studentObservationRequest,
            data: {
              'reportId': reportId,
              'studentName': studentName,
              'subject': observation.subject,
            },
          );

          sentCount++;
          AppLogger.info(
              '✅ تم إرسال إشعار بنجاح للمعلم: ${observation.teacherId}');
        } catch (e, stackTrace) {
          AppLogger.error(
              '❌ خطأ في إرسال إشعار للمعلم ${observation.teacherId}: $e');
          AppLogger.error('❌ Stack trace: $stackTrace');
        }
      }

      AppLogger.info('✅ تم إرسال $sentCount إشعار بنجاح');
      if (skippedCount > 0) {
        AppLogger.warning('⚠️ تم تخطي $skippedCount إشعار (لم يتم تعيين معلم)');
      }
    } catch (e, stackTrace) {
      AppLogger.error('❌ خطأ عام في إرسال الإشعارات: $e');
      AppLogger.error('❌ Stack trace: $stackTrace');
    }
  }

  /// الحصول على قائمة المعلمين المتاحين بناءً على المراحل والصفوف والفصول (للطريقة الجديدة)
  Future<List<TeacherInfo>> getAvailableTeachers({
    required List<EducationLevel> educationLevels,
    required List<int> grades,
    List<String>? sections,
  }) async {
    try {
      final teachers = <TeacherInfo>[];

      AppLogger.info(
          'البحث عن المعلمين للمراحل: ${educationLevels.map((e) => e.toString().split('.').last).toList()}');
      AppLogger.info('الصفوف: $grades');
      AppLogger.info('الفصول: ${sections?.join(", ") ?? "جميع الفصول"}');

      // البحث في teacher_setups collection
      final teacherSetupsQuery = await _firebase.firestore
          .collection('teacher_setups')
          .where('isSetupComplete', isEqualTo: true)
          .get();

      AppLogger.info(
          'عدد إعدادات المعلمين الموجودة: ${teacherSetupsQuery.docs.length}');

      for (final setupDoc in teacherSetupsQuery.docs) {
        try {
          final setupData = setupDoc.data();
          final teacherId = setupData['teacherId'] as String;
          final teacherName = setupData['teacherName'] as String;

          // التحقق من المراحل التعليمية
          final teacherEducationLevels =
              (setupData['educationLevels'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  [];

          // التحقق من وجود تطابق في المراحل
          final hasMatchingLevel = educationLevels.any((level) =>
              teacherEducationLevels
                  .contains(level.toString().split('.').last));

          if (!hasMatchingLevel) {
            continue;
          }

          // التحقق من الصفوف
          final gradesByLevel =
              setupData['gradesByLevel'] as Map<String, dynamic>? ?? {};
          final teacherGrades = <int>[];

          for (final level in educationLevels) {
            final levelString = level.toString().split('.').last;
            final gradesForLevel =
                (gradesByLevel[levelString] as List<dynamic>?)
                        ?.map((e) => e as int)
                        .toList() ??
                    [];
            teacherGrades.addAll(gradesForLevel);
          }

          // التحقق من وجود تطابق في الصفوف
          final hasMatchingGrade =
              grades.any((grade) => teacherGrades.contains(grade));

          if (!hasMatchingGrade) {
            continue;
          }

          // التحقق من الفصول إذا تم تحديدها
          if (sections != null && sections.isNotEmpty) {
            final sectionsByGrade =
                setupData['sectionsByGrade'] as Map<String, dynamic>? ?? {};
            bool hasSectionMatch = false;

            for (final level in educationLevels) {
              final levelString = level.toString().split('.').last;
              for (final grade in grades) {
                final gradeKey = '${levelString}_$grade';
                final teacherSections =
                    (sectionsByGrade[gradeKey] as List<dynamic>?)
                            ?.map((e) => e.toString())
                            .toList() ??
                        [];

                // التحقق من وجود تطابق في الفصول
                if (sections
                    .any((section) => teacherSections.contains(section))) {
                  hasSectionMatch = true;
                  break;
                }
              }
              if (hasSectionMatch) break;
            }

            if (!hasSectionMatch) {
              AppLogger.debug('المعلم $teacherName لا يدرس في الفصول المحددة');
              continue;
            }
          }

          // الحصول على المواد
          final subjects = (setupData['subjects'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          // إنشاء معلومات المعلم
          final teacherInfo = TeacherInfo(
            id: teacherId,
            name: teacherName,
            subjects: subjects,
            educationLevels: teacherEducationLevels,
            grades: teacherGrades.toSet().toList()..sort(),
          );

          teachers.add(teacherInfo);
          AppLogger.debug('تم إضافة المعلم: $teacherName');
        } catch (teacherError) {
          AppLogger.error('خطأ في معالجة المعلم ${setupDoc.id}: $teacherError');
          continue;
        }
      }

      AppLogger.info('تم العثور على ${teachers.length} معلم متاح');
      return teachers;
    } catch (e) {
      AppLogger.error('خطأ في الحصول على المعلمين المتاحين: $e');
      return [];
    }
  }

  /// تحديث ملاحظات معلم لمادة معينة
  Future<bool> updateTeacherObservation({
    required String reportId,
    required String teacherId,
    required String observations,
    String? subject, // المادة المراد تحديث ملاحظاتها
  }) async {
    try {
      AppLogger.info('تحديث ملاحظات المعلم: $teacherId في التقرير: $reportId');

      final docRef = _collection.doc(reportId);
      final doc = await docRef.get();

      if (!doc.exists) {
        AppLogger.warning('التقرير غير موجود: $reportId');
        return false;
      }

      final report = StudentObservationReportModel.fromFirestore(doc);

      // تحديث ملاحظات المعلم لمادة معينة فقط
      final updatedObservations = report.teacherObservations.map((obs) {
        // تحديث فقط إذا كان المعلم والمادة متطابقة
        if (obs.teacherId == teacherId &&
            (subject == null || obs.subject == subject)) {
          return obs.copyWith(
            observations: observations,
            submittedAt: DateTime.now(),
          );
        }
        return obs;
      }).toList();

      // التحقق من اكتمال جميع الملاحظات
      final isFullyCompleted =
          updatedObservations.every((obs) => obs.isCompleted);
      final newStatus =
          isFullyCompleted ? ReportStatus.completed : ReportStatus.pending;
      final completedAt = isFullyCompleted ? DateTime.now() : null;

      // تحديث التقرير
      final updatedReport = report.copyWith(
        teacherObservations: updatedObservations,
        status: newStatus,
        updatedAt: DateTime.now(),
        completedAt: completedAt,
      );

      await docRef.update(updatedReport.toFirestore());

      // إرسال إشعار للمدير إذا تم إكمال التقرير
      if (isFullyCompleted) {
        await _notificationService.sendNotificationToUser(
          userId: report.requestedBy,
          title: 'تقرير ملاحظات مكتمل',
          body: 'تم إكمال تقرير ملاحظات الطالب ${report.studentName}',
          type: NotificationType.studentObservationCompleted,
          data: {
            'reportId': reportId,
            'studentName': report.studentName,
          },
        );
      }

      AppLogger.info('تم تحديث الملاحظات بنجاح');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في تحديث الملاحظات: $e');
      return false;
    }
  }

  /// الحصول على التقارير للمدير
  Stream<List<StudentObservationReportModel>> getReportsForPrincipal(
      String principalId) {
    return _collection
        .where('requestedBy', isEqualTo: principalId)
        .snapshots()
        .map((snapshot) {
      final reports = snapshot.docs
          .map((doc) => StudentObservationReportModel.fromFirestore(doc))
          .toList();

      // ترتيب البيانات محلياً لتجنب مشكلة الفهرس المركب
      reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reports;
    });
  }

  /// الحصول على التقارير المعلقة للمعلم (تشمل المكتملة والمعلقة)
  Stream<List<StudentObservationReportModel>> getPendingReportsForTeacher(
      String teacherId) {
    return _collection.where('status', isEqualTo: 'pending').snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => StudentObservationReportModel.fromFirestore(doc))
            .where((report) => report.teacherObservations.any((obs) =>
                obs.teacherId == teacherId)) // إزالة شرط !obs.isCompleted
            .toList());
  }

  /// الحصول على تقرير محدد
  Future<StudentObservationReportModel?> getReport(String reportId) async {
    try {
      final doc = await _collection.doc(reportId).get();
      if (doc.exists) {
        return StudentObservationReportModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.error('خطأ في الحصول على التقرير: $e');
      return null;
    }
  }

  /// حذف تقرير
  Future<bool> deleteReport(String reportId) async {
    try {
      await _collection.doc(reportId).delete();
      AppLogger.info('تم حذف التقرير: $reportId');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في حذف التقرير: $e');
      return false;
    }
  }

  /// حذف معلم من التقرير (حذف جميع ملاحظاته)
  Future<bool> removeTeacherFromReport({
    required String reportId,
    required String teacherId,
  }) async {
    try {
      AppLogger.info('حذف المعلم: $teacherId من التقرير: $reportId');

      final docRef = _collection.doc(reportId);
      final doc = await docRef.get();

      if (!doc.exists) {
        AppLogger.warning('التقرير غير موجود: $reportId');
        return false;
      }

      final report = StudentObservationReportModel.fromFirestore(doc);

      // إزالة جميع ملاحظات المعلم المحدد
      final updatedObservations = report.teacherObservations
          .where((obs) => obs.teacherId != teacherId)
          .toList();

      // التحقق من أن هناك ملاحظات متبقية
      if (updatedObservations.isEmpty) {
        AppLogger.warning('لا توجد ملاحظات متبقية بعد حذف المعلم');
        return false;
      }

      // التحقق من اكتمال جميع الملاحظات المتبقية
      final isFullyCompleted =
          updatedObservations.every((obs) => obs.isCompleted);
      final newStatus =
          isFullyCompleted ? ReportStatus.completed : ReportStatus.pending;
      final completedAt = isFullyCompleted ? DateTime.now() : null;

      // تحديث التقرير
      final updatedReport = report.copyWith(
        teacherObservations: updatedObservations,
        status: newStatus,
        updatedAt: DateTime.now(),
        completedAt: completedAt,
      );

      await docRef.update(updatedReport.toFirestore());

      AppLogger.info('تم حذف المعلم من التقرير بنجاح');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في حذف المعلم من التقرير: $e');
      return false;
    }
  }

  /// الحصول على إحصائيات التقارير
  Future<Map<String, int>> getReportStatistics(String principalId) async {
    try {
      final snapshot =
          await _collection.where('requestedBy', isEqualTo: principalId).get();

      int pending = 0;
      int completed = 0;
      int cancelled = 0;

      for (final doc in snapshot.docs) {
        final report = StudentObservationReportModel.fromFirestore(doc);
        switch (report.status) {
          case ReportStatus.pending:
            pending++;
            break;
          case ReportStatus.completed:
            completed++;
            break;
          case ReportStatus.cancelled:
            cancelled++;
            break;
        }
      }

      return {
        'pending': pending,
        'completed': completed,
        'cancelled': cancelled,
        'total': snapshot.docs.length,
      };
    } catch (e) {
      AppLogger.error('خطأ في الحصول على الإحصائيات: $e');
      return {
        'pending': 0,
        'completed': 0,
        'cancelled': 0,
        'total': 0,
      };
    }
  }
}
