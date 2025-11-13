import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../utils/app_logger.dart';

class SubjectsManagementProvider with ChangeNotifier {
  final FirebaseService _firebase = FirebaseService.instance;

  List<SubjectModel> _subjects = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SubjectModel> get subjects => _subjects;
  List<SubjectModel> get activeSubjects =>
      _subjects.where((s) => s.isActive).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all subjects with caching
  Future<void> loadSubjects() async {
    try {
      _setLoading(true);
      _clearError();

      AppLogger.debug('🔄 بدء تحميل المواد...');

      // Check if user is authenticated
      if (!_firebase.isAuthenticated) {
        AppLogger.error('❌ المستخدم غير مسجل الدخول');
        throw Exception('المستخدم غير مسجل الدخول');
      }

      AppLogger.debug(
          '✅ المستخدم مسجل الدخول، جاري الاتصال بقاعدة البيانات...');

      // Try to get subjects with limit for better performance
      final QuerySnapshot querySnapshot = await _firebase.firestore
          .collection('subjects')
          .where('isActive', isEqualTo: true)
          .limit(100) // تحديد عدد النتائج لتحسين الأداء
          .get();

      AppLogger.debug(
          '📚 عدد المواد الموجودة في قاعدة البيانات: ${querySnapshot.docs.length}');

      // Log each document ID for debugging
      for (final doc in querySnapshot.docs) {
        AppLogger.debug('📄 وثيقة موجودة: ${doc.id}');
      }

      if (querySnapshot.docs.isEmpty) {
        // No subjects at all
        AppLogger.warning('لا توجد مواد في قاعدة البيانات');
        _setError(
            'لا توجد مواد في قاعدة البيانات. يرجى إضافة المواد من لوحة الإدارة.');
        _setLoading(false);
        return;
      }

      // Convert documents to SubjectModel
      AppLogger.debug('🔄 بدء تحويل الوثائق إلى نماذج المواد...');
      final allSubjects = <SubjectModel>[];
      for (final doc in querySnapshot.docs) {
        try {
          AppLogger.debug('🔄 تحويل الوثيقة: ${doc.id}');
          final data = doc.data() as Map<String, dynamic>;
          AppLogger.debug('📊 بيانات الوثيقة: $data');

          final subject = SubjectModel.fromFirestore(doc);
          allSubjects.add(subject);
          AppLogger.debug(
              '✅ تم تحميل المادة: ${subject.name} - ${subject.educationLevelArabic} - نشطة: ${subject.isActive}');
        } catch (e) {
          AppLogger.error('❌ خطأ في تحويل المادة ${doc.id}: $e');
          // Log the document data for debugging
          try {
            final data = doc.data() as Map<String, dynamic>;
            AppLogger.error('📊 بيانات الوثيقة التي فشلت: $data');
          } catch (dataError) {
            AppLogger.error('❌ خطأ في قراءة بيانات الوثيقة: $dataError');
          }
        }
      }

      // Filter active subjects
      _subjects = allSubjects.where((s) => s.isActive).toList();

      AppLogger.debug('📊 عدد المواد النشطة: ${_subjects.length}');

      if (_subjects.isEmpty) {
        if (allSubjects.isNotEmpty) {
          AppLogger.warning('جميع المواد غير نشطة');
          _setError(
              'جميع المواد في قاعدة البيانات غير نشطة. يرجى تفعيل المواد من لوحة الإدارة.');
        } else {
          AppLogger.warning('لا توجد مواد صالحة');
          _setError('لا توجد مواد صالحة في قاعدة البيانات.');
        }
        _setLoading(false);
        return;
      }

      _sortSubjects();
      _setLoading(false);
    } catch (e) {
      AppLogger.error('خطأ في تحميل المواد: $e');
      _setError('فشل في تحميل المواد: ${e.toString()}');
    }
  }

  // Initialize default subjects if none exist
  Future<void> _initializeDefaultSubjects() async {
    try {
      final defaultSubjects = DefaultSubjects.getDefaultSubjects();
      final batch = _firebase.firestore.batch();

      for (final subject in defaultSubjects) {
        final docRef =
            _firebase.firestore.collection('subjects').doc(subject.id);
        batch.set(docRef, subject.toFirestore());
      }

      await batch.commit();
      _subjects = defaultSubjects;
      AppLogger.success('تم إنشاء المواد الافتراضية بنجاح');
    } catch (e) {
      AppLogger.error('فشل في إنشاء المواد الافتراضية: $e');
      // Use default subjects locally even if we can't save them
      _subjects = DefaultSubjects.getDefaultSubjects();
    }
  }

  // Add new subject
  Future<void> addSubject(SubjectModel subject) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.firestore
          .collection('subjects')
          .doc(subject.id)
          .set(subject.toFirestore());

      _subjects.add(subject);
      _sortSubjects();

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Update subject
  Future<void> updateSubject(SubjectModel subject) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.firestore
          .collection('subjects')
          .doc(subject.id)
          .update(subject.toFirestore());

      final index = _subjects.indexWhere((s) => s.id == subject.id);
      if (index != -1) {
        _subjects[index] = subject;
        _sortSubjects();
      }

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Toggle subject active status
  Future<void> toggleSubjectActive(String subjectId) async {
    try {
      _setLoading(true);
      _clearError();

      final subjectIndex = _subjects.indexWhere((s) => s.id == subjectId);
      if (subjectIndex == -1) throw Exception('المادة غير موجودة');

      final subject = _subjects[subjectIndex];
      final updatedSubject = subject.copyWith(
        isActive: !subject.isActive,
        updatedAt: DateTime.now(),
      );

      await _firebase.firestore
          .collection('subjects')
          .doc(subjectId)
          .update(updatedSubject.toFirestore());

      _subjects[subjectIndex] = updatedSubject;

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Delete subject
  Future<void> deleteSubject(String subjectId) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.firestore.collection('subjects').doc(subjectId).delete();

      _subjects.removeWhere((s) => s.id == subjectId);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Get subjects by education level
  List<SubjectModel> getSubjectsByLevel(EducationLevel level) {
    return _subjects
        .where((s) => s.educationLevel == level && s.isActive)
        .toList();
  }

  // Get subjects by grade
  List<SubjectModel> getSubjectsByGrade(EducationLevel level, int grade) {
    return _subjects
        .where((s) =>
            s.educationLevel == level && s.grades.contains(grade) && s.isActive)
        .toList();
  }

  // Get subject names for dropdowns
  List<String> getSubjectNames(
      {EducationLevel? level, bool activeOnly = true}) {
    List<SubjectModel> filteredSubjects =
        activeOnly ? activeSubjects : _subjects;

    if (level != null) {
      filteredSubjects =
          filteredSubjects.where((s) => s.educationLevel == level).toList();
    }

    return filteredSubjects.map((s) => s.name).toSet().toList()..sort();
  }

  // Check if subject exists
  bool subjectExists(String name, EducationLevel level) {
    return _subjects.any((s) =>
        s.name.toLowerCase() == name.toLowerCase() &&
        s.educationLevel == level);
  }

  // Get statistics
  Map<String, int> getSubjectStatistics() {
    final total = _subjects.length;
    final active = activeSubjects.length;
    final inactive = _subjects.where((s) => !s.isActive).length;
    final middle = _subjects
        .where((s) => s.educationLevel == EducationLevel.middle)
        .length;
    final high =
        _subjects.where((s) => s.educationLevel == EducationLevel.high).length;

    return {
      'total': total,
      'active': active,
      'inactive': inactive,
      'middle': middle,
      'high': high,
    };
  }

  // Sort subjects
  void _sortSubjects() {
    _subjects.sort((a, b) {
      final levelComparison =
          a.educationLevel.index.compareTo(b.educationLevel.index);
      if (levelComparison != 0) return levelComparison;
      return a.name.compareTo(b.name);
    });
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _isLoading = false;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Manually initialize default subjects
  Future<void> initializeDefaultSubjects() async {
    try {
      _setLoading(true);
      _clearError();
      await _initializeDefaultSubjects();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError('فشل في إنشاء المواد الافتراضية: ${e.toString()}');
    }
  }

  // Clear all data
  void clear() {
    _subjects.clear();
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
