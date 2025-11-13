import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/teacher_subject_assignment_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import '../utils/app_logger.dart';

class TeacherSubjectAssignmentService {
  static TeacherSubjectAssignmentService? _instance;
  static TeacherSubjectAssignmentService get instance =>
      _instance ??= TeacherSubjectAssignmentService._();

  TeacherSubjectAssignmentService._();

  final FirebaseService _firebase = FirebaseService.instance;

  CollectionReference get _collection =>
      _firebase.firestore.collection('teacher_subject_assignments');

  /// الحصول على جميع الإسنادات
  Future<List<TeacherSubjectAssignmentModel>> getAllAssignments({bool forceRefresh = false}) async {
    try {
      AppLogger.info('بدء جلب إسنادات المواد من Firestore... (forceRefresh: $forceRefresh)');
      
      // استخدام Source.server إذا كان forceRefresh = true لتجاهل الـ cache
      final source = forceRefresh ? Source.server : Source.serverAndCache;
      
      // محاولة الاستعلام مع orderBy أولاً
      try {
        final snapshot = await _collection
            .where('isActive', isEqualTo: true)
            .orderBy('teacherName')
            .get(GetOptions(source: source));

        AppLogger.info('تم جلب ${snapshot.docs.length} إسناد من Firestore');

        final assignments = snapshot.docs
            .map((doc) {
              try {
                return TeacherSubjectAssignmentModel.fromFirestore(doc);
              } catch (e) {
                AppLogger.error('خطأ في تحميل إسناد ${doc.id}: $e');
                return null;
              }
            })
            .whereType<TeacherSubjectAssignmentModel>()
            .toList();

        AppLogger.info('تم تحميل ${assignments.length} إسناد بنجاح');
        return assignments;
      } catch (e) {
        // إذا فشل الاستعلام (مثلاً بسبب عدم وجود فهرس)، جرب بدون orderBy
        AppLogger.debug('فشل الاستعلام مع orderBy، جاري المحاولة بدون ترتيب: $e');
        final snapshot = await _collection
            .where('isActive', isEqualTo: true)
            .get(GetOptions(source: source));

        AppLogger.info('تم جلب ${snapshot.docs.length} إسناد من Firestore (بدون ترتيب)');

        final assignments = snapshot.docs
            .map((doc) {
              try {
                return TeacherSubjectAssignmentModel.fromFirestore(doc);
              } catch (e) {
                AppLogger.error('خطأ في تحميل إسناد ${doc.id}: $e');
                return null;
              }
            })
            .whereType<TeacherSubjectAssignmentModel>()
            .toList();
        
        // ترتيب محلياً
        assignments.sort((a, b) => a.teacherName.compareTo(b.teacherName));
        AppLogger.info('تم تحميل ${assignments.length} إسناد بنجاح (بعد الترتيب)');
        return assignments;
      }
    } catch (e, stackTrace) {
      AppLogger.error('خطأ في جلب إسنادات المواد: $e', error: e, stackTrace: stackTrace);
      return [];
    }
  }

  /// الحصول على إسناد معلم محدد (للمرحلة والصفوف والفصول)
  Future<TeacherSubjectAssignmentModel?> getAssignmentByTeacherId(
      String teacherId, {
    EducationLevel? educationLevel,
    Map<int, List<String>>? gradesWithSections,
    // دعم الإصدار القديم
    List<int>? grades,
    List<String>? sections,
    int? grade,
    String? section,
  }) async {
    try {
      Query query = _collection
          .where('teacherId', isEqualTo: teacherId)
          .where('isActive', isEqualTo: true);

      if (educationLevel != null) {
        query = query.where('educationLevel',
            isEqualTo: educationLevel.toString().split('.').last);
      }

      // جلب جميع الإسنادات ثم التصفية محلياً (لأن Firestore لا يدعم البحث في القوائم مباشرة)
      final snapshot = await query.get();

      for (final doc in snapshot.docs) {
        final assignment = TeacherSubjectAssignmentModel.fromFirestore(doc);
        
        // التحقق من التطابق
        bool matches = true;
        
        if (gradesWithSections != null) {
          // التحقق من التطابق الكامل للـ Map
          if (assignment.gradesWithSections.length != gradesWithSections.length) {
            matches = false;
          } else {
            for (final entry in gradesWithSections.entries) {
              final grade = entry.key;
              final sections = entry.value;
              if (!assignment.gradesWithSections.containsKey(grade)) {
                matches = false;
                break;
              }
              final assignmentSections = assignment.gradesWithSections[grade] ?? [];
              final normalizedTargetSections = sections.map((s) => s.trim().toLowerCase()).toList();
              final normalizedAssignmentSections = assignmentSections.map((s) => s.trim().toLowerCase()).toList();
              if (!normalizedTargetSections.every((s) => normalizedAssignmentSections.contains(s))) {
                matches = false;
                break;
              }
            }
          }
        } else {
          // دعم الإصدار القديم
          final targetGrades = grades ?? (grade != null ? [grade] : null);
          final targetSections = sections ?? (section != null ? [section] : null);
          
          if (targetGrades != null) {
            // التحقق من أن جميع الصفوف المطلوبة موجودة في الإسناد
            if (!targetGrades.every((g) => assignment.grades.contains(g))) {
              matches = false;
            }
          }
          
          if (targetSections != null && matches) {
            // التحقق من أن جميع الفصول المطلوبة موجودة في الإسناد
            final normalizedTargetSections = targetSections.map((s) => s.trim().toLowerCase()).toList();
            final normalizedAssignmentSections = assignment.sections.map((s) => s.trim().toLowerCase()).toList();
            if (!normalizedTargetSections.every((s) => normalizedAssignmentSections.contains(s))) {
              matches = false;
            }
          }
        }
        
        if (matches) {
          return assignment;
        }
      }
      
      return null;
    } catch (e) {
      AppLogger.error('خطأ في جلب إسناد المعلم: $e');
      return null;
    }
  }

  /// الحصول على المعلمين الذين يدرسون مادة معينة
  Future<List<TeacherSubjectAssignmentModel>> getTeachersBySubject(
      String subject) async {
    try {
      final allAssignments = await getAllAssignments();
      return allAssignments
          .where((assignment) => assignment.teachesSubject(subject))
          .toList();
    } catch (e) {
      AppLogger.error('خطأ في جلب المعلمين للمادة: $e');
      return [];
    }
  }

  /// الحصول على المعلمين الذين يدرسون أي من المواد المحددة
  /// مع إمكانية التصفية حسب المرحلة والصف والفصل
  Future<List<TeacherSubjectAssignmentModel>> getTeachersBySubjects(
    List<String> subjects, {
    EducationLevel? educationLevel,
    int? grade,
    String? section,
    bool forceRefresh = false, // إضافة معامل forceRefresh
  }) async {
    try {
      if (subjects.isEmpty) {
        AppLogger.debug('قائمة المواد فارغة');
        return [];
      }

      AppLogger.info('البحث عن معلمين للمواد: ${subjects.join(", ")}');
      if (educationLevel != null) {
        AppLogger.info('المرحلة: ${educationLevel.toString().split('.').last}');
      }
      if (grade != null) {
        AppLogger.info('الصف: $grade');
      }
      if (section != null && section.isNotEmpty) {
        AppLogger.info('الفصل: $section');
      }
      
      // استخدام forceRefresh لضمان جلب أحدث البيانات
      final allAssignments = await getAllAssignments(forceRefresh: forceRefresh);
      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('📊 إحصائيات الإسنادات:');
      AppLogger.info('  - إجمالي الإسنادات النشطة: ${allAssignments.length}');
      AppLogger.info('  - forceRefresh: $forceRefresh');
      
      // البحث عن جميع الإسنادات التي تحتوي على أي من المواد المطلوبة (للمساعدة في التشخيص)
      final allSubjectMatches = allAssignments.where((a) => a.isActive && a.teachesAnySubject(subjects)).toList();
      AppLogger.info('  - الإسنادات التي تحتوي على المواد المطلوبة (بغض النظر عن الفصل): ${allSubjectMatches.length}');
      
      if (allSubjectMatches.isNotEmpty) {
        AppLogger.info('  - قائمة الإسنادات المتاحة للمواد المطلوبة:');
        for (var i = 0; i < allSubjectMatches.length; i++) {
          final a = allSubjectMatches[i];
          final matchingSubjects = a.subjects.where((s) {
            final normalizedS = s.trim().toLowerCase();
            return subjects.any((req) => req.trim().toLowerCase() == normalizedS);
          }).toList();
          AppLogger.info('    ${i + 1}. ${a.teacherName}');
          AppLogger.info('       الفصل: ${a.classInfo}');
          AppLogger.info('       المواد المتطابقة: ${matchingSubjects.join(", ")}');
          AppLogger.info('       جميع المواد: ${a.subjects.join(", ")}');
          
          // التحقق من التطابق
          if (educationLevel != null && a.educationLevel != educationLevel) {
            AppLogger.info('       ⚠️ المرحلة غير متطابقة: ${a.educationLevel.toString().split('.').last} != ${educationLevel.toString().split('.').last}');
          }
          if (grade != null && !a.grades.contains(grade)) {
            AppLogger.info('       ⚠️ الصف غير متطابق: ${a.grades.join(", ")} لا يحتوي على $grade');
          }
          if (section != null && section.isNotEmpty) {
            final normalizedReqSection = section.trim().toLowerCase();
            final normalizedAssignmentSections = a.sections.map((s) => s.trim().toLowerCase()).toList();
            if (!normalizedAssignmentSections.contains(normalizedReqSection)) {
              AppLogger.info('       ⚠️ الفصل غير متطابق: "${a.sections.join(", ")}" لا يحتوي على "$section"');
            }
          }
        }
      } else {
        AppLogger.warning('  ⚠️ لا يوجد أي إسناد نشط يحتوي على المواد المطلوبة: ${subjects.join(", ")}');
        AppLogger.warning('  💡 تحقق من:');
        AppLogger.warning('     1. أن المادة مسندة لمعلم في شاشة "إسناد المواد للمعلمين"');
        AppLogger.warning('     2. تطابق اسم المادة تماماً (حتى المسافات والأحرف)');
        AppLogger.warning('     3. أن الإسناد نشط (isActive = true)');
      }
      AppLogger.info('═══════════════════════════════════════════════════════');
      
      final matchingAssignments = allAssignments
          .where((assignment) {
            AppLogger.debug('─────────────────────────────────────────────');
            AppLogger.debug('فحص إسناد: ${assignment.teacherName}');
            AppLogger.debug('  الفصل: ${assignment.classInfo}');
            AppLogger.debug('  المواد المسندة: ${assignment.subjects.join(", ")}');
            AppLogger.debug('  المواد المطلوبة: ${subjects.join(", ")}');
            AppLogger.debug('  isActive: ${assignment.isActive}');
            
            // التحقق من أن الإسناد نشط
            if (!assignment.isActive) {
              AppLogger.debug('  ✗ الإسناد غير نشط');
              return false;
            }
            
            // التحقق من المواد أولاً
            final teachesAny = assignment.teachesAnySubject(subjects);
            if (!teachesAny) {
              AppLogger.debug('  ✗ المعلم لا يدرس أي من المواد المطلوبة');
              // عرض تفصيلي للمقارنة
              for (final reqSubject in subjects) {
                final normalizedReq = reqSubject.trim().toLowerCase();
                final found = assignment.subjects.any((assignedSubject) {
                  final normalizedAssigned = assignedSubject.trim().toLowerCase();
                  final matches = normalizedAssigned == normalizedReq;
                  if (!matches) {
                    AppLogger.debug('      "$normalizedAssigned" != "$normalizedReq"');
                  }
                  return matches;
                });
                if (!found) {
                  AppLogger.debug('    المادة المطلوبة "$reqSubject" غير موجودة في: ${assignment.subjects.join(", ")}');
                }
              }
              return false;
            }
            AppLogger.debug('  ✓ المعلم يدرس أحد المواد المطلوبة');

            // التحقق من المرحلة والصف والفصل إذا تم تحديدها
            if (educationLevel != null) {
              if (assignment.educationLevel != educationLevel) {
                AppLogger.debug('  ✗ المرحلة غير متطابقة: ${assignment.educationLevel.toString().split('.').last} != ${educationLevel.toString().split('.').last}');
                return false;
              }
              AppLogger.debug('  ✓ المرحلة متطابقة: ${assignment.educationLevel.toString().split('.').last}');
            }
            
            // استخدام matchesClass للتحقق من التطابق الصحيح
            if (grade != null && section != null && section.isNotEmpty) {
              if (!assignment.matchesClass(
                level: educationLevel ?? assignment.educationLevel,
                grade: grade,
                section: section,
              )) {
                AppLogger.debug('  ✗ الصف والفصل غير متطابقين: الصف $grade والفصل "$section"');
                AppLogger.debug('      الإسناد يحتوي على: ${assignment.classInfo}');
                return false;
              }
              AppLogger.debug('  ✓ الصف والفصل متطابقان: الصف $grade والفصل "$section"');
            } else if (grade != null) {
              if (!assignment.grades.contains(grade)) {
                AppLogger.debug('  ✗ الصف غير متطابق: ${assignment.grades.join(", ")} لا يحتوي على $grade');
                return false;
              }
              AppLogger.debug('  ✓ الصف متطابق: ${assignment.grades.join(", ")} يحتوي على $grade');
            } else if (section != null && section.isNotEmpty) {
              final normalizedRequestedSection = section.trim().toLowerCase();
              final normalizedAssignmentSections = assignment.sections.map((s) => s.trim().toLowerCase()).toList();
              if (!normalizedAssignmentSections.contains(normalizedRequestedSection)) {
                AppLogger.debug('  ✗ الفصل غير متطابق: "${assignment.sections.join(", ")}" لا يحتوي على "$section"');
                return false;
              }
              AppLogger.debug('  ✓ الفصل متطابق: "${assignment.sections.join(", ")}" يحتوي على "$section"');
            }

            AppLogger.info('✅ تم العثور على معلم: ${assignment.teacherName} - ${assignment.classInfo} - المواد: ${assignment.subjects.join(", ")}');
            return true;
          })
          .toList();
      
      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('📊 النتيجة النهائية:');
      AppLogger.info('  - تم العثور على ${matchingAssignments.length} معلم يدرسون المواد المطلوبة');
      if (matchingAssignments.isEmpty && allAssignments.isNotEmpty) {
        AppLogger.warning('  ⚠️ يوجد ${allAssignments.length} إسناد نشط لكن لا يوجد تطابق!');
        AppLogger.warning('  تحقق من:');
        AppLogger.warning('    1. تطابق أسماء المواد (حتى المسافات)');
        AppLogger.warning('    2. تطابق المرحلة والصف والفصل');
        AppLogger.warning('    3. أن الإسنادات نشطة (isActive = true)');
      }
      AppLogger.info('═══════════════════════════════════════════════════════');
      return matchingAssignments;
    } catch (e) {
      AppLogger.error('خطأ في جلب المعلمين للمواد: $e');
      return [];
    }
  }

  /// إنشاء أو تحديث إسناد مواد للمعلم
  Future<bool> assignSubjectsToTeacher({
    required String teacherId,
    required String teacherName,
    required List<String> subjects,
    required EducationLevel educationLevel,
    required Map<int, List<String>> gradesWithSections,
  }) async {
    try {
      if (subjects.isEmpty) {
        throw Exception('يجب تحديد مادة واحدة على الأقل');
      }
      if (gradesWithSections.isEmpty) {
        throw Exception('يجب تحديد صف واحد على الأقل');
      }
      // التحقق من أن كل صف له فصول
      for (final entry in gradesWithSections.entries) {
        if (entry.value.isEmpty) {
          throw Exception('يجب تحديد فصل واحد على الأقل لكل صف');
        }
      }

      // التحقق من وجود إسناد سابق لنفس المعلم والمرحلة والصفوف والفصول
      // نبحث عن إسناد يتطابق تماماً (نفس الصفوف والفصول)
      final existingAssignment = await getAssignmentByTeacherId(
        teacherId,
        educationLevel: educationLevel,
        gradesWithSections: gradesWithSections,
      );

      final now = DateTime.now();

      if (existingAssignment != null) {
        // تحديث الإسناد الموجود
        await _collection.doc(existingAssignment.id).update({
          'subjects': subjects,
          'teacherName': teacherName,
          'updatedAt': Timestamp.fromDate(now),
          'isActive': true,
        });
        final gradesInfo = gradesWithSections.entries.map((e) => 'الصف ${e.key} (${e.value.join(", ")})').join(" | ");
        AppLogger.info('تم تحديث إسناد المواد للمعلم: $teacherName - ${educationLevel.toString().split('.').last} $gradesInfo');
      } else {
        // إنشاء إسناد جديد
        final assignment = TeacherSubjectAssignmentModel(
          id: '',
          teacherId: teacherId,
          teacherName: teacherName,
          subjects: subjects,
          educationLevel: educationLevel,
          gradesWithSections: gradesWithSections,
          createdAt: now,
          updatedAt: now,
          isActive: true,
        );

        await _collection.add(assignment.toFirestore());
        final gradesInfo = gradesWithSections.entries.map((e) => 'الصف ${e.key} (${e.value.join(", ")})').join(" | ");
        AppLogger.info('تم إنشاء إسناد مواد جديد للمعلم: $teacherName - ${educationLevel.toString().split('.').last} $gradesInfo');
      }

      return true;
    } catch (e) {
      AppLogger.error('خطأ في إسناد المواد للمعلم: $e');
      return false;
    }
  }

  /// إضافة مواد إضافية للمعلم (لإسناد محدد)
  Future<bool> addSubjectsToTeacher({
    required String teacherId,
    required List<String> newSubjects,
    required EducationLevel educationLevel,
    required int grade,
    required String section,
  }) async {
    try {
      final assignment = await getAssignmentByTeacherId(
        teacherId,
        educationLevel: educationLevel,
        grade: grade,
        section: section,
      );
      if (assignment == null) {
        throw Exception('لا يوجد إسناد للمعلم في هذه المرحلة والصف والفصل');
      }

      final updatedSubjects = <String>{...assignment.subjects};
      updatedSubjects.addAll(newSubjects);

      await _collection.doc(assignment.id).update({
        'subjects': updatedSubjects.toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      AppLogger.info('تم إضافة مواد للمعلم: ${assignment.teacherName}');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في إضافة المواد للمعلم: $e');
      return false;
    }
  }

  /// إزالة مواد من المعلم (من إسناد محدد)
  Future<bool> removeSubjectsFromTeacher({
    required String teacherId,
    required List<String> subjectsToRemove,
    required EducationLevel educationLevel,
    required int grade,
    required String section,
  }) async {
    try {
      final assignment = await getAssignmentByTeacherId(
        teacherId,
        educationLevel: educationLevel,
        grade: grade,
        section: section,
      );
      if (assignment == null) {
        throw Exception('لا يوجد إسناد للمعلم في هذه المرحلة والصف والفصل');
      }

      final updatedSubjects = assignment.subjects
          .where((subject) => !subjectsToRemove.contains(subject))
          .toList();

      await _collection.doc(assignment.id).update({
        'subjects': updatedSubjects,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      AppLogger.info('تم إزالة مواد من المعلم: ${assignment.teacherName}');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في إزالة المواد من المعلم: $e');
      return false;
    }
  }

  /// حذف إسناد المعلم (تعطيل)
  Future<bool> deleteAssignment(String assignmentId) async {
    try {
      await _collection.doc(assignmentId).update({
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      AppLogger.info('تم حذف إسناد المواد: $assignmentId');
      return true;
    } catch (e) {
      AppLogger.error('خطأ في حذف إسناد المواد: $e');
      return false;
    }
  }

  /// Stream للحصول على جميع الإسنادات
  Stream<List<TeacherSubjectAssignmentModel>> streamAllAssignments() {
    return _collection
        .where('isActive', isEqualTo: true)
        .orderBy('teacherName')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TeacherSubjectAssignmentModel.fromFirestore(doc))
            .toList());
  }
}
