import 'package:flutter/material.dart';
import '../models/parent_observation_request_model.dart';
import '../models/user_model.dart';
import '../services/teacher_subject_assignment_service.dart';
import '../services/firebase_service.dart';
import '../utils/app_logger.dart';

/// Dialog that allows the admin to assign teachers to requested subjects
/// for each student in a ParentObservationRequestModel.
class AssignTeachersDialog extends StatefulWidget {
  final ParentObservationRequestModel request;

  const AssignTeachersDialog({super.key, required this.request});

  /// Shows the dialog and returns a map containing:
  /// - 'selections': Map<int, Map<String, String>> where key is student index
  ///   and value is a map from subject -> selectedTeacherId
  /// - 'modifiedStudents': List<StudentRequestInfo> with updated student data
  static Future<Map<String, dynamic>?> show(
    BuildContext context,
    ParentObservationRequestModel request,
  ) async {
    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AssignTeachersDialog(request: request),
    );
  }

  @override
  State<AssignTeachersDialog> createState() => _AssignTeachersDialogState();
}

class _AssignTeachersDialogState extends State<AssignTeachersDialog> {
  final FirebaseService _firebase = FirebaseService.instance;

  // selections[studentIndex][subject] = teacherId
  final Map<int, Map<String, String>> _selections = {};

  // candidates[studentIndex][subject] = list of teacher maps {id,name,phone}
  final Map<int, Map<String, List<Map<String, String?>>>> _candidates = {};

  // بيانات الطلاب المعدلة (الصف والفصل)
  late List<StudentRequestInfo> _modifiedStudents;

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // نسخ بيانات الطلاب الحالية للسماح بالتعديل
    _modifiedStudents = widget.request.students
        .map((s) => StudentRequestInfo(
              studentName: s.studentName,
              educationLevel: s.educationLevel,
              grade: s.grade,
              section: s.section,
              requestedSubjects: List<String>.from(s.requestedSubjects),
            ))
        .toList();

    // تهيئة البيانات بدون تحميل المرشحين - سيتم التحميل بعد إدخال الفصل
    setState(() {
      _isLoading = false;
      // تهيئة القوائم الفارغة لكل طالب ومادة
      for (int i = 0; i < _modifiedStudents.length; i++) {
        _selections[i] = {};
        _candidates[i] = {};
        for (final subject in _modifiedStudents[i].requestedSubjects) {
          _candidates[i]![subject] = [];
          _selections[i]![subject] = '';
        }
      }
    });
  }

  /// تحميل المرشحين لطالب محدد
  Future<void> _loadCandidatesForStudent(int studentIndex) async {
    if (studentIndex >= _modifiedStudents.length) return;

    final student = _modifiedStudents[studentIndex];

    // التأكد من وجود الفصل
    if (student.section.trim().isEmpty) {
      return;
    }

    try {
      setState(() => _isLoading = true);
      final assignmentService = TeacherSubjectAssignmentService.instance;

      AppLogger.info(
          'بدء تحميل المرشحين للمعلمين للطالب: ${student.studentName}');
      AppLogger.info('المرحلة: ${student.educationLevelArabic}');
      AppLogger.info('الصف: ${student.grade}');
      AppLogger.info('الفصل: ${student.section}');
      AppLogger.info(
          'المواد المطلوبة: ${student.requestedSubjects.join(", ")}');

      // تهيئة القوائم
      _selections[studentIndex] = {};
      _candidates[studentIndex] = {};

      // لكل مادة مطلوبة، البحث عن المعلمين الذين يدرسونها في هذا الفصل تحديداً
      for (final subject in student.requestedSubjects) {
        // استخدام Map لإزالة التكرار بناءً على teacherId
        final foundMap = <String, Map<String, String?>>{};

        AppLogger.debug(
            'البحث عن معلمين للمادة: $subject - ${student.educationLevelArabic} ${student.grade} ${student.section}');

        // البحث عن المعلمين الذين يدرسون هذه المادة تحديداً في الفصل المحدد
        // استخدام forceRefresh: true لضمان جلب أحدث البيانات من السيرفر
        final assignments = await assignmentService.getTeachersBySubjects(
          [subject], // البحث عن هذه المادة فقط
          educationLevel: student.educationLevel,
          grade: student.grade,
          section: student.section.trim(),
          forceRefresh: true, // إجبار التحديث من السيرفر
        );

        AppLogger.info(
            'تم العثور على ${assignments.length} إسناد للمادة $subject في الفصل ${student.section}');

        // التحقق من أن كل إسناد يطابق الفصل بدقة
        for (final assignment in assignments) {
          // التحقق مرة أخرى من التطابق الكامل
          if (!assignment.matchesClass(
            level: student.educationLevel,
            grade: student.grade,
            section: student.section,
          )) {
            AppLogger.debug(
                'تخطي المعلم ${assignment.teacherId} - لا يطابق الفصل بدقة');
            continue;
          }

          // التحقق من أن المعلم يدرس هذه المادة تحديداً
          if (!assignment.teachesSubject(subject)) {
            AppLogger.debug(
                '  ✗ المعلم ${assignment.teacherId} لا يدرس المادة $subject');
            AppLogger.debug(
                '    المواد المسندة: ${assignment.subjects.join(", ")}');
            continue;
          }

          // إزالة التكرار: إذا كان المعلم موجوداً بالفعل، تخطيه
          if (foundMap.containsKey(assignment.teacherId)) {
            AppLogger.debug(
                'تخطي المعلم ${assignment.teacherId} - موجود بالفعل في القائمة');
            continue;
          }

          AppLogger.debug(
              '✓ المعلم ${assignment.teacherName} يدرس المادة $subject في ${assignment.classInfo}');

          String? phone;
          try {
            final userDoc =
                await _firebase.usersCollection.doc(assignment.teacherId).get();
            if (userDoc.exists) {
              final data = userDoc.data() as Map<String, dynamic>?;
              phone = data?['phoneNumber'] as String?;
            }
          } catch (e) {
            AppLogger.debug(
                'Could not fetch phone for ${assignment.teacherId}: $e');
          }

          foundMap[assignment.teacherId] = {
            'id': assignment.teacherId,
            'name': assignment.teacherName,
            'phone': phone
          };
        }

        // تحويل Map إلى List
        final found = foundMap.values.toList();
        _candidates[studentIndex]![subject] = found;
        // initialize selection empty
        _selections[studentIndex]![subject] = '';

        if (found.isEmpty) {
          AppLogger.warning(
              '═══════════════════════════════════════════════════════');
          AppLogger.warning('⚠️ لم يتم العثور على معلم للمادة: "$subject"');
          AppLogger.warning('  الطالب: ${student.studentName}');
          AppLogger.warning('  المرحلة: ${student.educationLevelArabic}');
          AppLogger.warning('  الصف: ${student.grade}');
          AppLogger.warning('  الفصل: "${student.section}"');
          AppLogger.warning(
              '  عدد الإسنادات التي تم فحصها: ${assignments.length}');
          // البحث عن جميع الإسنادات التي تحتوي على هذه المادة (للمساعدة في التشخيص)
          final allAssignmentsForSubject =
              await assignmentService.getAllAssignments();
          final subjectMatches = allAssignmentsForSubject
              .where((a) => a.isActive && a.teachesSubject(subject))
              .toList();

          if (subjectMatches.isEmpty) {
            AppLogger.warning(
                '  ⚠️ لم يتم العثور على أي إسناد نشط للمادة "$subject" في النظام!');
            AppLogger.warning('  💡 تأكد من:');
            AppLogger.warning(
                '     1. إسناد المادة "$subject" لمعلم في شاشة "إسناد المواد للمعلمين"');
            AppLogger.warning(
                '     2. تطابق اسم المادة تماماً (حتى المسافات والأحرف)');
            AppLogger.warning('     3. أن الإسناد نشط (isActive = true)');
            AppLogger.warning('  📋 جميع المواد المسندة في النظام:');
            final allSubjects = <String>{};
            for (final a in allAssignmentsForSubject) {
              allSubjects.addAll(a.subjects);
            }
            AppLogger.warning('     ${allSubjects.toList().join(", ")}');
          } else {
            AppLogger.warning(
                '  ⚠️ تم العثور على ${subjectMatches.length} إسناد نشط للمادة "$subject" لكن لا يطابقون المعايير!');
            AppLogger.warning('  📋 الإسنادات المتاحة للمادة "$subject":');
            for (var i = 0; i < subjectMatches.length; i++) {
              final a = subjectMatches[i];
              AppLogger.warning(
                  '     ${i + 1}. ${a.teacherName} - ${a.classInfo}');
              if (a.educationLevel != student.educationLevel) {
                AppLogger.warning(
                    '        ⚠️ المرحلة: ${a.educationLevel.toString().split('.').last} != ${student.educationLevelArabic}');
              }
              if (!a.grades.contains(student.grade)) {
                AppLogger.warning(
                    '        ⚠️ الصف: ${a.grades.join(", ")} لا يحتوي على ${student.grade}');
              }
              final normalizedReqSection = student.section.trim().toLowerCase();
              final normalizedAssignmentSections =
                  a.sections.map((s) => s.trim().toLowerCase()).toList();
              if (!normalizedAssignmentSections
                  .contains(normalizedReqSection)) {
                AppLogger.warning(
                    '        ⚠️ الفصل: "${a.sections.join(", ")}" لا يحتوي على "${student.section}"');
              }
            }
            AppLogger.warning('  💡 تحقق من:');
            AppLogger.warning(
                '     1. تطابق المرحلة: ${student.educationLevelArabic}');
            AppLogger.warning('     2. تطابق الصف: ${student.grade}');
            AppLogger.warning('     3. تطابق الفصل: "${student.section}"');
          }
          AppLogger.warning(
              '═══════════════════════════════════════════════════════');
        } else {
          AppLogger.info(
              '✅ تم العثور على ${found.length} معلم للمادة "$subject" في الفصل "${student.section}"');
        }
      }

      if (mounted) setState(() => _isLoading = false);
      AppLogger.info(
          'اكتمل تحميل المرشحين للمعلمين للطالب: ${student.studentName}');
    } catch (e, stackTrace) {
      AppLogger.error('Error loading teacher candidates: $e',
          error: e, stackTrace: stackTrace);
      if (mounted) {
        setState(() {
          _error = 'فشل في جلب المعلمين المتاحين: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// إعادة تحميل المرشحين لجميع الطلاب
  Future<void> _refreshAllCandidates() async {
    for (int i = 0; i < _modifiedStudents.length; i++) {
      if (_modifiedStudents[i].section.trim().isNotEmpty) {
        await _loadCandidatesForStudent(i);
      }
    }
  }

  void _onAssign() {
    // التأكد من تعبئة الصف والفصل
    for (final student in _modifiedStudents) {
      if (student.section.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الرجاء إدخال الفصل لكل طالب قبل المتابعة'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    // إرجاع البيانات المعدلة مع التحديدات
    Navigator.of(context).pop({
      'selections': _selections,
      'modifiedStudents': _modifiedStudents,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Expanded(child: Text('تعيين المعلمين للطلب')),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث البيانات من السيرفر',
            onPressed: _isLoading
                ? null
                : () async {
                    setState(() => _isLoading = true);
                    await _refreshAllCandidates();
                  },
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Text(_error!)
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(_modifiedStudents.length, (i) {
                        final student = _modifiedStudents[i];
                        final subjects = student.requestedSubjects;
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.studentName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                const SizedBox(height: 12),
                                // حقول تعديل الصف والفصل
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<
                                          EducationLevel>(
                                        initialValue: student.educationLevel,
                                        decoration: const InputDecoration(
                                          labelText: 'المرحلة',
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                        ),
                                        items:
                                            EducationLevel.values.map((level) {
                                          return DropdownMenuItem(
                                            value: level,
                                            child: Text(
                                                level == EducationLevel.middle
                                                    ? 'متوسط'
                                                    : 'ثانوي'),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
                                          if (value != null) {
                                            setState(() {
                                              _modifiedStudents[i] =
                                                  student.copyWith(
                                                      educationLevel: value);
                                            });
                                            // إعادة تحميل المرشحين إذا كان الفصل محدداً
                                            if (_modifiedStudents[i]
                                                .section
                                                .trim()
                                                .isNotEmpty) {
                                              _loadCandidatesForStudent(i);
                                            }
                                          }
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        initialValue: student.grade.toString(),
                                        decoration: const InputDecoration(
                                          labelText: 'الصف',
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                        ),
                                        keyboardType: TextInputType.number,
                                        onChanged: (value) {
                                          final grade = int.tryParse(value);
                                          if (grade != null && grade > 0) {
                                            setState(() {
                                              _modifiedStudents[i] = student
                                                  .copyWith(grade: grade);
                                            });
                                            // إعادة تحميل المرشحين إذا كان الفصل محدداً
                                            if (_modifiedStudents[i]
                                                .section
                                                .trim()
                                                .isNotEmpty) {
                                              _loadCandidatesForStudent(i);
                                            }
                                          }
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        initialValue: student.section,
                                        decoration: const InputDecoration(
                                          labelText: 'الفصل (يدخله المدير)',
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                        ),
                                        onChanged: (value) {
                                          if (value.trim().isNotEmpty) {
                                            setState(() {
                                              _modifiedStudents[i] =
                                                  student.copyWith(
                                                      section: value.trim());
                                            });
                                            // البحث عن المعلمين بعد إدخال الفصل
                                            _loadCandidatesForStudent(i);
                                          } else {
                                            // إذا تم مسح الفصل، إفراغ قائمة المعلمين
                                            setState(() {
                                              _modifiedStudents[i] =
                                                  student.copyWith(section: '');
                                              for (final subject in student
                                                  .requestedSubjects) {
                                                _candidates[i]![subject] = [];
                                                _selections[i]![subject] = '';
                                              }
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // رسالة توضيحية إذا لم يتم إدخال الفصل
                                if (student.section.trim().isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      border:
                                          Border.all(color: Colors.blue[300]!),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline,
                                            color: Colors.blue[700], size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'يرجى إدخال الفصل أولاً لعرض المعلمين المتاحين لكل مادة',
                                            style: TextStyle(
                                                color: Colors.blue[900],
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Text(
                                  'المواد المطلوبة:',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700]),
                                ),
                                const SizedBox(height: 8),
                                ...subjects.map((subject) {
                                  final options =
                                      _candidates[i]?[subject] ?? [];
                                  final hasSection =
                                      student.section.trim().isNotEmpty;
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(subject,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 6),
                                        !hasSection
                                            ? Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange[50],
                                                  border: Border.all(
                                                      color:
                                                          Colors.orange[300]!),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.pending,
                                                        color:
                                                            Colors.orange[700],
                                                        size: 20),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        'يرجى إدخال الفصل أولاً لعرض المعلمين لهذه المادة',
                                                        style: TextStyle(
                                                            color: Colors
                                                                .orange[900],
                                                            fontSize: 12),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : options.isEmpty
                                                ? Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red[50],
                                                      border: Border.all(
                                                          color:
                                                              Colors.red[300]!),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Icon(Icons.warning,
                                                                color: Colors
                                                                    .red[700],
                                                                size: 20),
                                                            const SizedBox(
                                                                width: 8),
                                                            Expanded(
                                                              child: Text(
                                                                'لا يوجد معلمين مسند إليهم هذه المادة',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        900],
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  right: 28),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                'التحقق من:',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        900],
                                                                    fontSize:
                                                                        11,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500),
                                                              ),
                                                              const SizedBox(
                                                                  height: 4),
                                                              Text(
                                                                '• تأكد من إسناد المادة "$subject" لمعلم في شاشة "إسناد المواد للمعلمين"',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        800],
                                                                    fontSize:
                                                                        11),
                                                              ),
                                                              Text(
                                                                '• تأكد من تطابق المرحلة: ${student.educationLevelArabic}',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        800],
                                                                    fontSize:
                                                                        11),
                                                              ),
                                                              Text(
                                                                '• تأكد من تطابق الصف: ${student.grade}',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        800],
                                                                    fontSize:
                                                                        11),
                                                              ),
                                                              Text(
                                                                '• تأكد من تطابق الفصل: ${student.section}',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        800],
                                                                    fontSize:
                                                                        11),
                                                              ),
                                                              Text(
                                                                '• تأكد من أن الإسناد نشط (isActive = true)',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                            .red[
                                                                        800],
                                                                    fontSize:
                                                                        11),
                                                              ),
                                                              const SizedBox(
                                                                  height: 8),
                                                              Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(8),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                          .grey[
                                                                      100],
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4),
                                                                ),
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Text(
                                                                      '💡 نصيحة:',
                                                                      style: TextStyle(
                                                                          color: Colors.grey[
                                                                              900],
                                                                          fontSize:
                                                                              11,
                                                                          fontWeight:
                                                                              FontWeight.w600),
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            4),
                                                                    Text(
                                                                      'افتح Console/Logs لرؤية تفاصيل الإسنادات المتاحة في النظام',
                                                                      style: TextStyle(
                                                                          color: Colors.grey[
                                                                              700],
                                                                          fontSize:
                                                                              10),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                : Builder(
                                                    builder: (context) {
                                                      // الحصول على القيمة المحددة
                                                      final selectedValue =
                                                          _selections[i]
                                                                  ?[subject] ??
                                                              '';

                                                      // إزالة التكرار من options بناءً على id
                                                      final uniqueOptions =
                                                          <String,
                                                              Map<String,
                                                                  dynamic>>{};
                                                      for (final t in options) {
                                                        final id =
                                                            (t['id'] ?? '')
                                                                .toString();
                                                        if (id.isNotEmpty &&
                                                            !uniqueOptions
                                                                .containsKey(
                                                                    id)) {
                                                          uniqueOptions[id] = t;
                                                        }
                                                      }
                                                      final uniqueOptionsList =
                                                          uniqueOptions.values
                                                              .toList();

                                                      // إنشاء قائمة items مع التحقق من عدم التكرار
                                                      final itemsMap = <String,
                                                          DropdownMenuItem<
                                                              String>>{};
                                                      itemsMap[''] =
                                                          const DropdownMenuItem(
                                                        value: '',
                                                        child:
                                                            Text('اختر معلم'),
                                                      );

                                                      for (final t
                                                          in uniqueOptionsList) {
                                                        final id =
                                                            (t['id'] ?? '')
                                                                .toString();
                                                        if (id.isNotEmpty &&
                                                            !itemsMap
                                                                .containsKey(
                                                                    id)) {
                                                          final display =
                                                              '${t['name']}${t['phone'] != null ? ' — ${t['phone']}' : ''}';
                                                          itemsMap[id] =
                                                              DropdownMenuItem<
                                                                  String>(
                                                            value: id,
                                                            child:
                                                                Text(display),
                                                          );
                                                        }
                                                      }

                                                      final items = itemsMap
                                                          .values
                                                          .toList();

                                                      // التحقق من أن القيمة المحددة موجودة في items مرة واحدة فقط
                                                      String? validValue;
                                                      if (selectedValue
                                                              .isEmpty ||
                                                          selectedValue == '') {
                                                        validValue = null;
                                                      } else {
                                                        // التحقق من وجود القيمة في itemsMap مباشرة
                                                        if (itemsMap.containsKey(
                                                            selectedValue)) {
                                                          validValue =
                                                              selectedValue;
                                                        } else {
                                                          // إذا لم تكن موجودة، استخدم null
                                                          validValue = null;
                                                        }
                                                      }

                                                      // التحقق النهائي: التأكد من أن validValue موجود في items
                                                      if (validValue != null &&
                                                          !itemsMap.containsKey(
                                                              validValue)) {
                                                        validValue = null;
                                                      }

                                                      return DropdownButtonFormField<
                                                          String>(
                                                        initialValue:
                                                            validValue,
                                                        isExpanded: true,
                                                        items: items,
                                                        onChanged: (val) {
                                                          setState(() {
                                                            _selections[i]![
                                                                    subject] =
                                                                val ?? '';
                                                          });
                                                        },
                                                      );
                                                    },
                                                  ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _onAssign,
          child: const Text('تعيين وإنشاء التقارير'),
        ),
      ],
    );
  }
}
