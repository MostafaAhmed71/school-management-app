import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/teacher_setup_model.dart';
import '../models/teacher_schedule_model.dart';
import '../models/lesson_topics_model.dart';
import '../models/user_model.dart';
import '../utils/app_logger.dart';
import 'firebase_service.dart';

class TeacherSetupService {
  static final TeacherSetupService _instance = TeacherSetupService._internal();
  factory TeacherSetupService() => _instance;
  TeacherSetupService._internal();

  static TeacherSetupService get instance => _instance;

  final FirebaseService _firebase = FirebaseService.instance;

  /// مجموعة إعدادات المعلمين
  CollectionReference get _teacherSetupsCollection =>
      _firebase.firestore.collection('teacher_setups');

  /// مجموعة الجداول الدراسية
  CollectionReference get _schedulesCollection =>
      _firebase.firestore.collection('teacher_schedules');

  /// مجموعة مواضيع الدروس
  CollectionReference get _lessonTopicsCollection =>
      _firebase.firestore.collection('lesson_topics');

  // ==================== إعدادات المعلم ====================

  /// الحصول على إعدادات المعلم
  Future<TeacherSetupModel?> getTeacherSetup(String teacherId) async {
    try {
      AppLogger.debug('جاري جلب إعدادات المعلم: $teacherId');

      final doc = await _teacherSetupsCollection.doc(teacherId).get();

      if (!doc.exists) {
        AppLogger.debug('لا توجد إعدادات للمعلم: $teacherId');
        return null;
      }

      return TeacherSetupModel.fromFirestore(doc);
    } catch (e) {
      AppLogger.error('خطأ في جلب إعدادات المعلم: $e');
      rethrow;
    }
  }

  /// حفظ إعدادات المعلم
  Future<void> saveTeacherSetup(TeacherSetupModel setup) async {
    try {
      AppLogger.debug('جاري حفظ إعدادات المعلم: ${setup.teacherId}');

      await _teacherSetupsCollection
          .doc(setup.teacherId)
          .set(setup.toFirestore());

      AppLogger.debug('تم حفظ إعدادات المعلم بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في حفظ إعدادات المعلم: $e');
      rethrow;
    }
  }

  /// تحديث حالة إكمال الإعداد
  Future<void> markSetupComplete(String teacherId) async {
    try {
      await _teacherSetupsCollection.doc(teacherId).update({
        'isSetupComplete': true,
        'updatedAt': Timestamp.now(),
      });

      AppLogger.debug('تم تحديث حالة إكمال الإعداد للمعلم: $teacherId');
    } catch (e) {
      AppLogger.error('خطأ في تحديث حالة الإعداد: $e');
      rethrow;
    }
  }

  // ==================== الجداول الدراسية ====================

  /// الحصول على جداول المعلم
  Stream<List<TeacherScheduleModel>> getTeacherSchedules(String teacherId) {
    try {
      AppLogger.debug('جاري جلب جداول المعلم: $teacherId');

      return _schedulesCollection
          .where('teacherId', isEqualTo: teacherId)
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => TeacherScheduleModel.fromFirestore(doc))
              .toList());
    } catch (e) {
      AppLogger.error('خطأ في جلب جداول المعلم: $e');
      rethrow;
    }
  }

  /// حفظ جدول دراسي
  Future<String> saveSchedule(TeacherScheduleModel schedule) async {
    try {
      AppLogger.debug('جاري حفظ الجدول الدراسي للفصل: ${schedule.classKey}');

      DocumentReference docRef;
      if (schedule.id.isEmpty) {
        docRef = await _schedulesCollection.add(schedule.toFirestore());
      } else {
        docRef = _schedulesCollection.doc(schedule.id);
        await docRef.set(schedule.toFirestore());
      }

      AppLogger.debug('تم حفظ الجدول الدراسي بنجاح');
      return docRef.id;
    } catch (e) {
      AppLogger.error('خطأ في حفظ الجدول الدراسي: $e');
      rethrow;
    }
  }

  /// التحقق من تعارض الحصص
  Future<List<ConflictInfo>> checkScheduleConflicts(
    TeacherScheduleModel schedule,
  ) async {
    try {
      AppLogger.debug('جاري التحقق من تعارض الحصص للفصل: ${schedule.classKey}');

      final conflicts = <ConflictInfo>[];

      // جلب جميع الجداول للفصل نفسه
      final existingSchedules = await _schedulesCollection
          .where('educationLevel',
              isEqualTo: schedule.educationLevel.toString().split('.').last)
          .where('grade', isEqualTo: schedule.grade)
          .where('section', isEqualTo: schedule.section)
          .where('isActive', isEqualTo: true)
          .get();

      for (final doc in existingSchedules.docs) {
        if (doc.id == schedule.id) continue; // تجاهل الجدول نفسه

        final existingSchedule = TeacherScheduleModel.fromFirestore(doc);

        // التحقق من التعارض في كل حصة
        for (final period in schedule.periods) {
          if (period.isEmpty) continue;

          final conflictingPeriod =
              existingSchedule.getPeriod(period.day, period.period);
          if (conflictingPeriod != null && !conflictingPeriod.isEmpty) {
            conflicts.add(ConflictInfo(
              day: period.day,
              period: period.period,
              conflictingTeacherId: existingSchedule.teacherId,
              conflictingTeacherName: existingSchedule.teacherName,
              conflictingSubject: conflictingPeriod.subject,
            ));
          }
        }
      }

      AppLogger.debug('تم العثور على ${conflicts.length} تعارض');
      return conflicts;
    } catch (e) {
      AppLogger.error('خطأ في التحقق من تعارض الحصص: $e');
      rethrow;
    }
  }

  /// حذف جدول دراسي
  Future<void> deleteSchedule(String scheduleId) async {
    try {
      await _schedulesCollection.doc(scheduleId).update({
        'isActive': false,
        'updatedAt': Timestamp.now(),
      });

      AppLogger.debug('تم حذف الجدول الدراسي: $scheduleId');
    } catch (e) {
      AppLogger.error('خطأ في حذف الجدول الدراسي: $e');
      rethrow;
    }
  }

  // ==================== مواضيع الدروس ====================

  /// الحصول على مواضيع الدروس للمعلم
  Stream<List<LessonTopicsModel>> getTeacherLessonTopics(String teacherId) {
    try {
      AppLogger.debug('جاري جلب مواضيع دروس المعلم: $teacherId');

      return _lessonTopicsCollection
          .where('teacherId', isEqualTo: teacherId)
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => LessonTopicsModel.fromFirestore(doc))
              .toList());
    } catch (e) {
      AppLogger.error('خطأ في جلب مواضيع الدروس: $e');
      rethrow;
    }
  }

  /// حفظ مواضيع الدروس
  Future<String> saveLessonTopics(LessonTopicsModel lessonTopics) async {
    try {
      AppLogger.debug('جاري حفظ مواضيع الدروس: ${lessonTopics.subjectKey}');

      DocumentReference docRef;
      if (lessonTopics.id.isEmpty) {
        docRef = await _lessonTopicsCollection.add(lessonTopics.toFirestore());
      } else {
        docRef = _lessonTopicsCollection.doc(lessonTopics.id);
        await docRef.set(lessonTopics.toFirestore());
      }

      AppLogger.debug('تم حفظ مواضيع الدروس بنجاح');
      return docRef.id;
    } catch (e) {
      AppLogger.error('خطأ في حفظ مواضيع الدروس: $e');
      rethrow;
    }
  }

  /// الحصول على مواضيع الدروس لمادة معينة (للمعلم المحدد فقط)
  Future<LessonTopicsModel?> getLessonTopicsForSubject(
    String teacherId,
    String educationLevel,
    int grade,
    String section,
    String subject,
  ) async {
    try {
      final query = await _lessonTopicsCollection
          .where('teacherId', isEqualTo: teacherId)
          .where('educationLevel', isEqualTo: educationLevel)
          .where('grade', isEqualTo: grade)
          .where('section', isEqualTo: section)
          .where('subject', isEqualTo: subject)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      return LessonTopicsModel.fromFirestore(query.docs.first);
    } catch (e) {
      AppLogger.error('خطأ في جلب مواضيع الدروس للمادة: $e');
      rethrow;
    }
  }

  /// الحصول على جميع مواضيع الدروس المشتركة لمادة معينة في صف معين
  /// (من جميع المعلمين الذين يدرسون نفس المادة في نفس الصف)
  /// ملاحظة: هذه الدالة لم تعد مستخدمة بعد التحديث لجعل إدخال مواضيع الدروس يدوياً
  @Deprecated('لم تعد مستخدمة - أصبح إدخال مواضيع الدروس يدوياً')
  Future<List<String>> getSharedLessonTopicsForSubject(
    EducationLevel educationLevel,
    int grade,
    String subject,
  ) async {
    try {
      AppLogger.debug(
          'جاري جلب مواضيع الدروس المشتركة للمادة: $subject - ${educationLevel.toString().split('.').last} - الصف $grade');

      final query = await _lessonTopicsCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .where('grade', isEqualTo: grade)
          .where('subject', isEqualTo: subject)
          .where('isActive', isEqualTo: true)
          .get();

      // جمع جميع المواضيع من جميع المعلمين وإزالة المكررات
      final allTopics = <String>{};
      for (final doc in query.docs) {
        try {
          final lessonTopic = LessonTopicsModel.fromFirestore(doc);
          allTopics.addAll(lessonTopic.topics);
        } catch (e) {
          AppLogger.error('خطأ في تحويل موضوع الدرس ${doc.id}: $e');
        }
      }

      final sortedTopics = allTopics.toList()..sort();
      AppLogger.debug(
          'تم جلب ${sortedTopics.length} موضوع مشترك للمادة: $subject');

      return sortedTopics;
    } catch (e) {
      AppLogger.error('خطأ في جلب مواضيع الدروس المشتركة: $e');
      rethrow;
    }
  }

  /// الحصول على جميع مواضيع الدروس المشتركة مع تفاصيل المعلمين
  /// (يعرض من أي معلم جاء كل موضوع)
  /// ملاحظة: هذه الدالة لم تعد مستخدمة بعد التحديث لجعل إدخال مواضيع الدروس يدوياً
  @Deprecated('لم تعد مستخدمة - أصبح إدخال مواضيع الدروس يدوياً')
  Future<Map<String, List<String>>> getDetailedSharedLessonTopics(
    EducationLevel educationLevel,
    int grade,
    String subject,
  ) async {
    try {
      AppLogger.debug(
          'جاري جلب مواضيع الدروس المشتركة مع التفاصيل للمادة: $subject');

      final query = await _lessonTopicsCollection
          .where('educationLevel',
              isEqualTo: educationLevel.toString().split('.').last)
          .where('grade', isEqualTo: grade)
          .where('subject', isEqualTo: subject)
          .where('isActive', isEqualTo: true)
          .get();

      // خريطة تربط كل موضوع بقائمة المعلمين الذين أضافوه
      final topicsWithTeachers = <String, List<String>>{};

      for (final doc in query.docs) {
        try {
          final lessonTopic = LessonTopicsModel.fromFirestore(doc);
          for (final topic in lessonTopic.topics) {
            if (!topicsWithTeachers.containsKey(topic)) {
              topicsWithTeachers[topic] = [];
            }
            if (!topicsWithTeachers[topic]!.contains(lessonTopic.teacherName)) {
              topicsWithTeachers[topic]!.add(lessonTopic.teacherName);
            }
          }
        } catch (e) {
          AppLogger.error('خطأ في تحويل موضوع الدرس ${doc.id}: $e');
        }
      }

      AppLogger.debug(
          'تم جلب ${topicsWithTeachers.length} موضوع مشترك مع التفاصيل');

      return topicsWithTeachers;
    } catch (e) {
      AppLogger.error('خطأ في جلب مواضيع الدروس المشتركة مع التفاصيل: $e');
      rethrow;
    }
  }

  /// حذف مواضيع الدروس
  Future<void> deleteLessonTopics(String lessonTopicsId) async {
    try {
      await _lessonTopicsCollection.doc(lessonTopicsId).update({
        'isActive': false,
        'updatedAt': Timestamp.now(),
      });

      AppLogger.debug('تم حذف مواضيع الدروس: $lessonTopicsId');
    } catch (e) {
      AppLogger.error('خطأ في حذف مواضيع الدروس: $e');
      rethrow;
    }
  }
}

/// معلومات التعارض في الحصص
class ConflictInfo {
  final WeekDay day;
  final int period;
  final String conflictingTeacherId;
  final String conflictingTeacherName;
  final String conflictingSubject;

  ConflictInfo({
    required this.day,
    required this.period,
    required this.conflictingTeacherId,
    required this.conflictingTeacherName,
    required this.conflictingSubject,
  });

  String get displayText {
    return '${day.arabicName} - الحصة $period: $conflictingTeacherName ($conflictingSubject)';
  }
}
