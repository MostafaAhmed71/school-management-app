import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import '../services/subject_service.dart';
import '../utils/app_logger.dart';

class SubjectProvider extends ChangeNotifier {
  final SubjectService _subjectService = SubjectService.instance;

  List<SubjectModel> _subjects = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  // Getters
  List<SubjectModel> get subjects => _subjects;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Create subject
  Future<bool> createSubject(SubjectModel subject) async {
    try {
      _setLoading(true);
      _clearError();

      // Check if subject name already exists
      final exists = await _subjectService.subjectNameExists(
        subject.name,
        subject.educationLevel,
      );

      if (exists) {
        _setError('اسم المادة موجود بالفعل في هذه المرحلة');
        return false;
      }

      await _subjectService.createSubject(subject);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update subject
  Future<bool> updateSubject(SubjectModel subject) async {
    try {
      _setLoading(true);
      _clearError();

      // Check if subject name already exists (excluding current one)
      final exists = await _subjectService.subjectNameExists(
        subject.name,
        subject.educationLevel,
        excludeId: subject.id,
      );

      if (exists) {
        _setError('اسم المادة موجود بالفعل في هذه المرحلة');
        return false;
      }

      await _subjectService.updateSubject(subject);

      // Update local list
      final index = _subjects.indexWhere((s) => s.id == subject.id);
      if (index != -1) {
        _subjects[index] = subject;
        _safeNotifyListeners();
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete subject
  Future<bool> deleteSubject(String subjectId) async {
    try {
      _setLoading(true);
      _clearError();

      await _subjectService.deleteSubject(subjectId);

      // Remove from local list
      _subjects.removeWhere((s) => s.id == subjectId);
      _safeNotifyListeners();

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load all subjects
  void loadAllSubjects() {
    if (_disposed) return;

    _setLoading(true);
    _clearError();

    _subjectService.getAllSubjects().listen(
      (subjects) {
        if (!_disposed) {
          _subjects = subjects;
          _setLoading(false);
          _safeNotifyListeners();
        }
      },
      onError: (error) {
        if (!_disposed) {
          _setError(error.toString());
          _setLoading(false);
        }
      },
    );
  }

  // Load subjects by education level
  void loadSubjectsByEducationLevel(EducationLevel educationLevel) {
    _subjectService.getSubjectsByEducationLevel(educationLevel).listen(
      (subjects) {
        if (!_disposed) {
          _subjects = subjects;
          _safeNotifyListeners();
        }
      },
      onError: (error) {
        if (!_disposed) {
          _setError(error.toString());
        }
      },
    );
  }

  // Get subjects by education level and grade
  Future<List<SubjectModel>> getSubjectsByEducationLevelAndGrade(
    EducationLevel educationLevel,
    int grade,
  ) async {
    try {
      _setLoading(true);
      _clearError();

      return await _subjectService.getSubjectsByEducationLevelAndGrade(
        educationLevel,
        grade,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Get subjects for teacher
  Future<List<SubjectModel>> getSubjectsForTeacher(
      List<String> subjectIds) async {
    try {
      _setLoading(true);
      _clearError();

      return await _subjectService.getSubjectsForTeacher(subjectIds);
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Get subjects statistics
  Future<Map<String, int>> getSubjectsStatistics() async {
    try {
      _setLoading(true);
      _clearError();

      return await _subjectService.getSubjectsStatistics();
    } catch (e) {
      _setError(e.toString());
      return {};
    } finally {
      _setLoading(false);
    }
  }

  // Bulk update subjects
  Future<bool> bulkUpdateSubjects(List<SubjectModel> subjects) async {
    try {
      _setLoading(true);
      _clearError();

      await _subjectService.bulkUpdateSubjects(subjects);

      // Update local list
      for (final subject in subjects) {
        final index = _subjects.indexWhere((s) => s.id == subject.id);
        if (index != -1) {
          _subjects[index] = subject;
        }
      }
      _safeNotifyListeners();

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Filter subjects by education level
  List<SubjectModel> filterSubjectsByEducationLevel(
      EducationLevel educationLevel) {
    return _subjects
        .where((subject) => subject.educationLevel == educationLevel)
        .toList();
  }

  // Filter subjects by grade
  List<SubjectModel> filterSubjectsByGrade(int grade) {
    return _subjects
        .where((subject) => subject.isAvailableForGrade(grade))
        .toList();
  }

  // Get subject by ID
  SubjectModel? getSubjectById(String subjectId) {
    try {
      return _subjects.firstWhere((subject) => subject.id == subjectId);
    } catch (e) {
      return null;
    }
  }

  // Get subject by name and education level
  SubjectModel? getSubjectByNameAndLevel(
      String name, EducationLevel educationLevel) {
    try {
      return _subjects.firstWhere((subject) =>
          subject.name == name && subject.educationLevel == educationLevel);
    } catch (e) {
      return null;
    }
  }

  // Get subjects grouped by education level
  Map<EducationLevel, List<SubjectModel>> getSubjectsGroupedByLevel() {
    final grouped = <EducationLevel, List<SubjectModel>>{
      EducationLevel.middle: [],
      EducationLevel.high: [],
    };

    for (final subject in _subjects) {
      grouped[subject.educationLevel]!.add(subject);
    }

    return grouped;
  }

  // Validate subject data
  List<String> validateSubject(SubjectModel subject) {
    final errors = <String>[];

    if (subject.name.trim().isEmpty) {
      errors.add('يجب إدخال اسم المادة');
    }

    if (subject.name.trim().length < 2) {
      errors.add('اسم المادة يجب أن يكون أكثر من حرف واحد');
    }

    if (subject.grades.isEmpty) {
      errors.add('يجب اختيار صف واحد على الأقل');
    }

    // Validate grades based on education level
    final validGrades = _getValidGradesForLevel(subject.educationLevel);
    for (final grade in subject.grades) {
      if (!validGrades.contains(grade)) {
        errors
            .add('الصف $grade غير صحيح لمرحلة ${subject.educationLevelArabic}');
      }
    }

    return errors;
  }

  // Get valid grades for education level
  List<int> _getValidGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  // Get available grades for education level
  List<int> getAvailableGrades(EducationLevel educationLevel) {
    return _getValidGradesForLevel(educationLevel);
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (!_disposed) {
      _isLoading = loading;
      _safeNotifyListeners();
    }
  }

  void _setError(String error) {
    if (!_disposed) {
      _errorMessage = error;
      _safeNotifyListeners();
    }
  }

  void _clearError() {
    if (!_disposed) {
      _errorMessage = null;
      _safeNotifyListeners();
    }
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      try {
        notifyListeners();
      } catch (e) {
        // Widget is disposed, ignore the error
        AppLogger.debug(
            '⚠️ SubjectProvider: Attempted to notify listeners after disposal');
      }
    }
  }

  void clearError() {
    _clearError();
  }

  // Load subjects from Firestore
  Future<void> loadSubjects() async {
    if (_disposed) {
      print('⚠️ SubjectProvider: تم التخلص من Provider، إلغاء التحميل');
      return;
    }
    
    try {
      print('🔄 SubjectProvider: بدء تحميل المواد...');
      print('   - Provider disposed: $_disposed');
      _setLoading(true);
      _clearError();

      // استخدام getAllSubjectsFuture للشاشات العامة (يعمل بدون مصادقة)
      print('   - استدعاء getAllSubjectsFuture...');
      final allSubjects = await _subjectService.getAllSubjectsFuture();
      print('   - تم استلام ${allSubjects.length} مادة من Service');

      if (_disposed) {
        print('⚠️ SubjectProvider: تم التخلص من Provider أثناء التحميل');
        return;
      }

      print('✅ SubjectProvider: تم تحميل ${allSubjects.length} مادة');
      _subjects = allSubjects;
      _setLoading(false);
      
      print('   - إشعار المستمعين...');
      _safeNotifyListeners();
      print('✅ SubjectProvider: تم إشعار المستمعين - المواد: ${_subjects.length}');
      
      // طباعة تفاصيل المواد المحملة للتشخيص
      if (_subjects.isNotEmpty) {
        print('📋 المواد المحملة:');
        for (final s in _subjects) {
          print('   - ${s.name} | ${s.educationLevel} | نشطة: ${s.isActive} | متاحة لولي الأمر: ${s.isAvailableForParents}');
        }
      }
    } catch (e, stackTrace) {
      print('❌ SubjectProvider: خطأ في تحميل المواد: $e');
      print('📚 Stack trace: $stackTrace');
      if (!_disposed) {
        _setError(e.toString());
        _setLoading(false);
        _safeNotifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
