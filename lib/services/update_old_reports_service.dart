import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/app_logger.dart';
import 'firebase_service.dart';

/// خدمة لتحديث التقارير القديمة وإضافة البيانات الناقصة
class UpdateOldReportsService {
  final FirebaseService _firebase = FirebaseService.instance;

  /// تحديث جميع التقارير القديمة
  Future<void> updateAllOldReports() async {
    try {
      AppLogger.info('🔄 بدء تحديث التقارير القديمة...');

      final reportsCollection =
          _firebase.firestore.collection('student_observation_reports');

      // جلب جميع التقارير
      final reportsSnapshot = await reportsCollection.get();

      AppLogger.info('📊 عدد التقارير الكلي: ${reportsSnapshot.docs.length}');

      int updatedCount = 0;
      int skippedCount = 0;
      int errorCount = 0;

      for (final reportDoc in reportsSnapshot.docs) {
        try {
          final reportData = reportDoc.data();
          bool needsUpdate = false;
          Map<String, dynamic> updates = {};

          // التحقق من وجود teacherObservations
          final teacherObservations =
              reportData['teacherObservations'] as List<dynamic>?;

          if (teacherObservations == null || teacherObservations.isEmpty) {
            AppLogger.warning(
                '⚠️ التقرير ${reportDoc.id} لا يحتوي على ملاحظات معلمين');
            skippedCount++;
            continue;
          }

          // تحديث أرقام الجوالات للمعلمين
          List<Map<String, dynamic>> updatedObservations = [];
          bool observationsUpdated = false;

          for (final obs in teacherObservations) {
            final obsMap = obs as Map<String, dynamic>;
            final teacherId = obsMap['teacherId'] as String?;

            // إذا كان رقم الجوال مفقوداً
            if (teacherId != null &&
                teacherId.isNotEmpty &&
                (obsMap['phoneNumber'] == null ||
                    obsMap['phoneNumber'] == '')) {
              // جلب رقم الجوال من users collection
              try {
                final userDoc =
                    await _firebase.usersCollection.doc(teacherId).get();
                if (userDoc.exists) {
                  final userData = userDoc.data() as Map<String, dynamic>?;
                  final phoneNumber = userData?['phoneNumber'] as String?;

                  if (phoneNumber != null && phoneNumber.isNotEmpty) {
                    obsMap['phoneNumber'] = phoneNumber;
                    observationsUpdated = true;
                    AppLogger.debug(
                        '✓ تم إضافة رقم الجوال للمعلم ${obsMap['teacherName']}: $phoneNumber');
                  }
                }
              } catch (e) {
                AppLogger.debug('⚠️ فشل جلب رقم الجوال للمعلم $teacherId: $e');
              }
            }

            updatedObservations.add(obsMap);
          }

          if (observationsUpdated) {
            updates['teacherObservations'] = updatedObservations;
            needsUpdate = true;
          }

          // التحقق من وجود معلومات الصف والفصل والمرحلة
          final hasGrade = reportData['grade'] != null;
          final hasSection = reportData['section'] != null;
          final hasEducationLevel = reportData['educationLevel'] != null;

          // إذا كانت البيانات ناقصة، نحاول استنتاجها من المعلمين
          if (!hasGrade || !hasSection || !hasEducationLevel) {
            AppLogger.info(
                '📝 محاولة استنتاج معلومات الصف للتقرير ${reportDoc.id}');

            // جمع معلومات من جميع المعلمين في التقرير
            Map<String, int> educationLevelVotes =
                {}; // تصويت على المرحلة الأكثر شيوعاً
            Map<int, int> gradeVotes = {}; // تصويت على الصف الأكثر شيوعاً
            Map<String, int> sectionVotes = {}; // تصويت على الفصل الأكثر شيوعاً

            for (final obs in updatedObservations) {
              final teacherId = obs['teacherId'] as String?;
              final subject = obs['subject'] as String?;

              if (teacherId != null && teacherId.isNotEmpty) {
                // البحث في lesson_topics أولاً (أكثر دقة)
                try {
                  final topicsQuery = await _firebase.firestore
                      .collection('lesson_topics')
                      .where('teacherId', isEqualTo: teacherId)
                      .where('subject', isEqualTo: subject)
                      .limit(1)
                      .get();

                  if (topicsQuery.docs.isNotEmpty) {
                    final topicData = topicsQuery.docs.first.data();

                    // تسجيل تصويت للمرحلة التعليمية
                    final educationLevel =
                        topicData['educationLevel'] as String?;
                    if (educationLevel != null && educationLevel.isNotEmpty) {
                      educationLevelVotes[educationLevel] =
                          (educationLevelVotes[educationLevel] ?? 0) + 1;
                    }

                    // تسجيل تصويت للصف
                    final grade = topicData['grade'] as int?;
                    if (grade != null) {
                      gradeVotes[grade] = (gradeVotes[grade] ?? 0) + 1;
                    }

                    // تسجيل تصويت للفصل
                    final section = topicData['section'] as String?;
                    if (section != null && section.isNotEmpty) {
                      sectionVotes[section] = (sectionVotes[section] ?? 0) + 1;
                    }
                  }
                } catch (e) {
                  AppLogger.debug('⚠️ فشل جلب معلومات من lesson_topics: $e');
                }
              }
            }

            // اختيار القيم الأكثر شيوعاً
            if (!hasEducationLevel && educationLevelVotes.isNotEmpty) {
              // اختيار المرحلة الأكثر تكراراً
              final mostCommonLevel = educationLevelVotes.entries
                  .reduce((a, b) => a.value > b.value ? a : b)
                  .key;
              updates['educationLevel'] = mostCommonLevel;
              needsUpdate = true;
              AppLogger.debug(
                  '✓ تم إضافة المرحلة التعليمية: $mostCommonLevel (من ${educationLevelVotes[mostCommonLevel]} معلم)');
            }

            if (!hasGrade && gradeVotes.isNotEmpty) {
              // اختيار الصف الأكثر تكراراً
              final mostCommonGrade = gradeVotes.entries
                  .reduce((a, b) => a.value > b.value ? a : b)
                  .key;
              updates['grade'] = mostCommonGrade;
              needsUpdate = true;
              AppLogger.debug(
                  '✓ تم إضافة الصف: $mostCommonGrade (من ${gradeVotes[mostCommonGrade]} معلم)');
            }

            if (!hasSection && sectionVotes.isNotEmpty) {
              // اختيار الفصل الأكثر تكراراً
              final mostCommonSection = sectionVotes.entries
                  .reduce((a, b) => a.value > b.value ? a : b)
                  .key;
              updates['section'] = mostCommonSection;
              needsUpdate = true;
              AppLogger.debug(
                  '✓ تم إضافة الفصل: $mostCommonSection (من ${sectionVotes[mostCommonSection]} معلم)');
            }
          }

          // تحديث التقرير إذا كانت هناك تغييرات
          if (needsUpdate && updates.isNotEmpty) {
            await reportsCollection.doc(reportDoc.id).update(updates);
            updatedCount++;
            AppLogger.success('✅ تم تحديث التقرير ${reportDoc.id}');
          } else {
            skippedCount++;
            AppLogger.debug(
                '⏭️ تم تخطي التقرير ${reportDoc.id} (لا يحتاج تحديث)');
          }
        } catch (e) {
          errorCount++;
          AppLogger.error('❌ خطأ في تحديث التقرير ${reportDoc.id}: $e');
        }
      }

      AppLogger.info('═══════════════════════════════════════════════════════');
      AppLogger.info('📊 ملخص التحديث:');
      AppLogger.info('  ✅ تم التحديث: $updatedCount');
      AppLogger.info('  ⏭️ تم التخطي: $skippedCount');
      AppLogger.info('  ❌ أخطاء: $errorCount');
      AppLogger.info('═══════════════════════════════════════════════════════');
    } catch (e) {
      AppLogger.error('❌ خطأ في تحديث التقارير القديمة: $e');
      rethrow;
    }
  }

  /// تحديث تقرير واحد محدد
  Future<bool> updateSingleReport(String reportId) async {
    try {
      AppLogger.info('🔄 تحديث التقرير: $reportId');

      final reportDoc = await _firebase.firestore
          .collection('student_observation_reports')
          .doc(reportId)
          .get();

      if (!reportDoc.exists) {
        AppLogger.error('❌ التقرير غير موجود: $reportId');
        return false;
      }

      final reportData = reportDoc.data() as Map<String, dynamic>;
      Map<String, dynamic> updates = {};
      bool needsUpdate = false;

      // تحديث أرقام الجوالات
      final teacherObservations =
          reportData['teacherObservations'] as List<dynamic>?;

      if (teacherObservations != null && teacherObservations.isNotEmpty) {
        List<Map<String, dynamic>> updatedObservations = [];
        bool observationsUpdated = false;

        for (final obs in teacherObservations) {
          final obsMap = Map<String, dynamic>.from(obs as Map<String, dynamic>);
          final teacherId = obsMap['teacherId'] as String?;

          if (teacherId != null && teacherId.isNotEmpty) {
            // جلب رقم الجوال
            try {
              final userDoc =
                  await _firebase.usersCollection.doc(teacherId).get();
              if (userDoc.exists) {
                final userData = userDoc.data() as Map<String, dynamic>?;
                final phoneNumber = userData?['phoneNumber'] as String?;

                if (phoneNumber != null && phoneNumber.isNotEmpty) {
                  obsMap['phoneNumber'] = phoneNumber;
                  observationsUpdated = true;
                }
              }
            } catch (e) {
              AppLogger.debug('⚠️ فشل جلب رقم الجوال: $e');
            }
          }

          updatedObservations.add(obsMap);
        }

        if (observationsUpdated) {
          updates['teacherObservations'] = updatedObservations;
          needsUpdate = true;
        }
      }

      // تحديث التقرير
      if (needsUpdate && updates.isNotEmpty) {
        await _firebase.firestore
            .collection('student_observation_reports')
            .doc(reportId)
            .update(updates);

        AppLogger.success('✅ تم تحديث التقرير بنجاح');
        return true;
      }

      AppLogger.info('⏭️ التقرير لا يحتاج تحديث');
      return false;
    } catch (e) {
      AppLogger.error('❌ خطأ في تحديث التقرير: $e');
      return false;
    }
  }

  /// تعديل صف وفصل ومرحلة طالب في تقرير محدد
  Future<bool> updateStudentClassInfo({
    required String studentName,
    required String educationLevel, // 'middle' أو 'high'
    required int grade,
    required String section,
  }) async {
    try {
      AppLogger.info('🔄 البحث عن تقرير الطالب: $studentName');

      // البحث عن التقرير بناءً على اسم الطالب
      final reportsQuery = await _firebase.firestore
          .collection('student_observation_reports')
          .where('studentName', isEqualTo: studentName)
          .limit(1)
          .get();

      if (reportsQuery.docs.isEmpty) {
        AppLogger.error('❌ لم يتم العثور على تقرير للطالب: $studentName');
        return false;
      }

      final reportDoc = reportsQuery.docs.first;
      AppLogger.info('✓ تم العثور على التقرير: ${reportDoc.id}');

      // تحديث البيانات
      await _firebase.firestore
          .collection('student_observation_reports')
          .doc(reportDoc.id)
          .update({
        'educationLevel': educationLevel,
        'grade': grade,
        'section': section,
        'updatedAt': Timestamp.now(),
      });

      AppLogger.success('✅ تم تحديث معلومات الطالب بنجاح');
      AppLogger.info('  - المرحلة: $educationLevel');
      AppLogger.info('  - الصف: $grade');
      AppLogger.info('  - الفصل: $section');

      return true;
    } catch (e) {
      AppLogger.error('❌ خطأ في تحديث معلومات الطالب: $e');
      return false;
    }
  }
}
