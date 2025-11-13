import 'dart:async';
import 'package:flutter/material.dart';
import '../models/teacher_setup_model.dart';
import '../models/teacher_schedule_model.dart';
import '../models/lesson_topics_model.dart';
import '../services/teacher_setup_service.dart';
import '../utils/app_logger.dart';

class TeacherSetupProvider with ChangeNotifier {
  final TeacherSetupService _setupService = TeacherSetupService.instance;

  // حالة التحميل
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // إعدادات المعلم
  TeacherSetupModel? _teacherSetup;
  TeacherSetupModel? get teacherSetup => _teacherSetup;

  // الجداول الدراسية
  List<TeacherScheduleModel> _schedules = [];
  List<TeacherScheduleModel> get schedules => _schedules;

  // مواضيع الدروس
  List<LessonTopicsModel> _lessonTopics = [];
  List<LessonTopicsModel> get lessonTopics => _lessonTopics;

  // الاشتراكات
  StreamSubscription<List<TeacherScheduleModel>>? _schedulesSubscription;
  StreamSubscription<List<LessonTopicsModel>>? _lessonTopicsSubscription;

  @override
  void dispose() {
    _schedulesSubscription?.cancel();
    _lessonTopicsSubscription?.cancel();
    super.dispose();
  }

  // ==================== إعدادات المعلم ====================

  /// تحميل إعدادات المعلم
  Future<void> loadTeacherSetup(String teacherId) async {
    try {
      _setLoading(true);
      AppLogger.debug('تحميل إعدادات المعلم: $teacherId');

      _teacherSetup = await _setupService.getTeacherSetup(teacherId);

      if (_teacherSetup != null) {
        // تحميل البيانات المرتبطة
        await _loadRelatedData(teacherId);
      }

      AppLogger.debug('تم تحميل إعدادات المعلم بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في تحميل إعدادات المعلم: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// تحميل البيانات المرتبطة (الجداول ومواضيع الدروس)
  Future<void> _loadRelatedData(String teacherId) async {
    // تحميل الجداول الدراسية
    _schedulesSubscription?.cancel();
    _schedulesSubscription =
        _setupService.getTeacherSchedules(teacherId).listen(
      (schedules) {
        _schedules = schedules;
        notifyListeners();
      },
      onError: (error) {
        AppLogger.error('خطأ في تحميل الجداول الدراسية: $error');
      },
    );

    // تحميل مواضيع الدروس
    _lessonTopicsSubscription?.cancel();
    _lessonTopicsSubscription =
        _setupService.getTeacherLessonTopics(teacherId).listen(
      (topics) {
        _lessonTopics = topics;
        notifyListeners();
      },
      onError: (error) {
        AppLogger.error('خطأ في تحميل مواضيع الدروس: $error');
      },
    );
  }

  /// حفظ إعدادات المعلم
  Future<void> saveTeacherSetup(TeacherSetupModel setup) async {
    try {
      _setLoading(true);
      AppLogger.debug('حفظ إعدادات المعلم: ${setup.teacherId}');

      await _setupService.saveTeacherSetup(setup);
      _teacherSetup = setup;

      AppLogger.debug('تم حفظ إعدادات المعلم بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في حفظ إعدادات المعلم: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// تحديث حالة إكمال الإعداد
  Future<void> markSetupComplete(String teacherId) async {
    try {
      await _setupService.markSetupComplete(teacherId);

      if (_teacherSetup != null) {
        _teacherSetup = _teacherSetup!.copyWith(isSetupComplete: true);
        notifyListeners();
      }

      AppLogger.debug('تم تحديث حالة إكمال الإعداد');
    } catch (e) {
      AppLogger.error('خطأ في تحديث حالة الإعداد: $e');
      rethrow;
    }
  }

  // ==================== الجداول الدراسية ====================

  /// حفظ جدول دراسي
  Future<String> saveSchedule(TeacherScheduleModel schedule) async {
    try {
      _setLoading(true);
      AppLogger.debug('حفظ الجدول الدراسي: ${schedule.classKey}');

      final scheduleId = await _setupService.saveSchedule(schedule);

      AppLogger.debug('تم حفظ الجدول الدراسي بنجاح');
      return scheduleId;
    } catch (e) {
      AppLogger.error('خطأ في حفظ الجدول الدراسي: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// التحقق من تعارض الحصص
  Future<List<ConflictInfo>> checkScheduleConflicts(
      TeacherScheduleModel schedule) async {
    try {
      AppLogger.debug('التحقق من تعارض الحصص: ${schedule.classKey}');

      final conflicts = await _setupService.checkScheduleConflicts(schedule);

      AppLogger.debug('تم العثور على ${conflicts.length} تعارض');
      return conflicts;
    } catch (e) {
      AppLogger.error('خطأ في التحقق من التعارض: $e');
      rethrow;
    }
  }

  /// حذف جدول دراسي
  Future<void> deleteSchedule(String scheduleId) async {
    try {
      _setLoading(true);
      AppLogger.debug('حذف الجدول الدراسي: $scheduleId');

      await _setupService.deleteSchedule(scheduleId);

      AppLogger.debug('تم حذف الجدول الدراسي بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في حذف الجدول الدراسي: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// الحصول على جدول لفصل معين
  TeacherScheduleModel? getScheduleForClass(String classKey) {
    try {
      return _schedules.firstWhere((s) => s.classKey == classKey);
    } catch (e) {
      return null;
    }
  }

  /// الحصول على جميع المواد في الجداول
  List<String> get allScheduleSubjects {
    final subjects = <String>{};
    for (final schedule in _schedules) {
      subjects.addAll(schedule.allSubjects);
    }
    return subjects.toList()..sort();
  }

  // ==================== مواضيع الدروس ====================

  /// حفظ مواضيع الدروس
  Future<String> saveLessonTopics(LessonTopicsModel lessonTopics) async {
    try {
      _setLoading(true);
      AppLogger.debug('حفظ مواضيع الدروس: ${lessonTopics.subjectKey}');

      final topicsId = await _setupService.saveLessonTopics(lessonTopics);

      AppLogger.debug('تم حفظ مواضيع الدروس بنجاح');
      return topicsId;
    } catch (e) {
      AppLogger.error('خطأ في حفظ مواضيع الدروس: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// الحصول على مواضيع الدروس لمادة معينة
  Future<LessonTopicsModel?> getLessonTopicsForSubject(
    String teacherId,
    String educationLevel,
    int grade,
    String section,
    String subject,
  ) async {
    try {
      AppLogger.debug('جلب مواضيع الدروس للمادة: $subject');

      return await _setupService.getLessonTopicsForSubject(
        teacherId,
        educationLevel,
        grade,
        section,
        subject,
      );
    } catch (e) {
      AppLogger.error('خطأ في جلب مواضيع الدروس: $e');
      rethrow;
    }
  }

  /// حذف مواضيع الدروس
  Future<void> deleteLessonTopics(String lessonTopicsId) async {
    try {
      _setLoading(true);
      AppLogger.debug('حذف مواضيع الدروس: $lessonTopicsId');

      await _setupService.deleteLessonTopics(lessonTopicsId);

      AppLogger.debug('تم حذف مواضيع الدروس بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في حذف مواضيع الدروس: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // تم إزالة الدوال المتعلقة بمواضيع الدروس المحددة مسبقاً
  // حيث أصبح إدخال مواضيع الدروس يتم يدوياً في شاشة إنشاء الخطة الأسبوعية

  // تم إزالة دالة getDetailedSharedLessonTopics لأنها لم تعد مستخدمة

  /// الحصول على جميع المواد في مواضيع الدروس
  List<String> get allLessonTopicsSubjects {
    final subjects = <String>{};
    for (final lessonTopic in _lessonTopics) {
      subjects.add(lessonTopic.subject);
    }
    return subjects.toList()..sort();
  }

  // ==================== مساعدات ====================

  /// تعيين حالة التحميل
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  /// التحقق من إكمال الإعداد
  bool get isSetupComplete => _teacherSetup?.isSetupComplete ?? false;

  /// التحقق من وجود إعدادات
  bool get hasSetup => _teacherSetup != null;

  /// إعادة تحميل البيانات
  Future<void> refresh(String teacherId) async {
    await loadTeacherSetup(teacherId);
  }

  /// مسح البيانات
  void clear() {
    _schedulesSubscription?.cancel();
    _lessonTopicsSubscription?.cancel();

    _teacherSetup = null;
    _schedules.clear();
    _lessonTopics.clear();

    notifyListeners();
  }
}
