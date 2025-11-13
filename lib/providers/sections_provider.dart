import 'package:flutter/foundation.dart';
import '../models/section_model.dart';
import '../services/firebase_service.dart';
import '../utils/constants.dart';
import '../utils/app_logger.dart';

class SectionsProvider with ChangeNotifier {
  final FirebaseService _firebase = FirebaseService.instance;

  List<SectionModel> _sections = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SectionModel> get sections => _sections;
  List<SectionModel> get activeSections =>
      _sections.where((s) => s.isActive).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all sections
  Future<void> loadSections() async {
    try {
      _setLoading(true);
      _clearError();

      // Check if user is authenticated
      if (!_firebase.isAuthenticated) {
        throw Exception('المستخدم غير مسجل الدخول');
      }

      final querySnapshot = await _firebase.firestore
          .collection('sections')
          .orderBy('name')
          .get();

      if (querySnapshot.docs.isEmpty) {
        AppLogger.warning('لم يتم العثور على فصول، سيتم إنشاء الفصول الافتراضية');
        // Initialize with default sections if none exist
        await _initializeDefaultSections();
      } else {
        final allSections = querySnapshot.docs
            .map((doc) => SectionModel.fromFirestore(doc))
            .toList();

        // إزالة التكرار بناءً على اسم الفصل
        final uniqueSections = <String, SectionModel>{};
        for (final section in allSections) {
          if (!uniqueSections.containsKey(section.name) ||
              (uniqueSections[section.name]!.isActive == false &&
                  section.isActive)) {
            uniqueSections[section.name] = section;
          }
        }

        _sections = uniqueSections.values.toList();
        _sections.sort((a, b) => a.name.compareTo(b.name));
      }

      _setLoading(false);
      AppLogger.success('تم تحميل ${_sections.length} فصل بنجاح');
    } catch (e) {
      AppLogger.error('خطأ في تحميل الفصول: $e');
      _setError('فشل في تحميل الفصول: ${e.toString()}');

      // Use default sections locally if loading fails
      _sections = _getDefaultSectionsLocally();
      _setLoading(false);
    }
  }

  // Get default sections locally without saving to database
  List<SectionModel> _getDefaultSectionsLocally() {
    return AppConstants.defaultSections.map((sectionName) {
      return SectionModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}_$sectionName',
        name: sectionName,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }).toList();
  }

  // Initialize default sections
  Future<void> _initializeDefaultSections() async {
    try {
      final batch = _firebase.firestore.batch();
      _sections.clear();

      for (final sectionName in AppConstants.defaultSections) {
        final section = SectionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString() + sectionName,
          name: sectionName,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final docRef =
            _firebase.firestore.collection('sections').doc(section.id);
        batch.set(docRef, section.toMap());
        _sections.add(section);
      }

      await batch.commit();
      notifyListeners();
    } catch (e) {
      throw Exception('فشل في إنشاء الفصول الافتراضية: $e');
    }
  }

  // Add new section
  Future<void> addSection(SectionModel section) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.firestore
          .collection('sections')
          .doc(section.id)
          .set(section.toMap());

      _sections.add(section);
      _sections.sort((a, b) => a.name.compareTo(b.name));

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Update section
  Future<void> updateSection(SectionModel section) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.firestore
          .collection('sections')
          .doc(section.id)
          .update(section.toMap());

      final index = _sections.indexWhere((s) => s.id == section.id);
      if (index != -1) {
        _sections[index] = section;
        _sections.sort((a, b) => a.name.compareTo(b.name));
      }

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Toggle section active status
  Future<void> toggleSectionActive(String sectionId) async {
    try {
      _setLoading(true);
      _clearError();

      final sectionIndex = _sections.indexWhere((s) => s.id == sectionId);
      if (sectionIndex == -1) throw Exception('الفصل غير موجود');

      final section = _sections[sectionIndex];
      final updatedSection = section.copyWith(
        isActive: !section.isActive,
        updatedAt: DateTime.now(),
      );

      await _firebase.firestore
          .collection('sections')
          .doc(sectionId)
          .update(updatedSection.toMap());

      _sections[sectionIndex] = updatedSection;

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Delete section
  Future<void> deleteSection(String sectionId) async {
    try {
      _setLoading(true);
      _clearError();

      await _firebase.firestore.collection('sections').doc(sectionId).delete();

      _sections.removeWhere((s) => s.id == sectionId);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Reset to default sections
  Future<void> resetToDefaultSections() async {
    try {
      _setLoading(true);
      _clearError();

      // Delete all existing sections
      final batch = _firebase.firestore.batch();

      for (final section in _sections) {
        final docRef =
            _firebase.firestore.collection('sections').doc(section.id);
        batch.delete(docRef);
      }

      await batch.commit();
      _sections.clear();

      // Add default sections
      await _initializeDefaultSections();

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Get section by ID
  SectionModel? getSectionById(String sectionId) {
    try {
      return _sections.firstWhere((section) => section.id == sectionId);
    } catch (e) {
      return null;
    }
  }

  // Get section by name
  SectionModel? getSectionByName(String name) {
    try {
      return _sections.firstWhere((section) => section.name == name);
    } catch (e) {
      return null;
    }
  }

  // Get section names for dropdowns
  List<String> getSectionNames({bool activeOnly = true}) {
    final sectionsToUse = activeOnly ? activeSections : _sections;
    // إزالة التكرار وترتيب الفصول
    final uniqueNames = sectionsToUse.map((s) => s.name).toSet().toList();
    uniqueNames.sort(); // ترتيب أبجدي
    return uniqueNames;
  }

  // Check if section exists
  bool sectionExists(String name) {
    return _sections.any((s) => s.name.toLowerCase() == name.toLowerCase());
  }

  // Clean duplicate sections from database
  Future<void> cleanDuplicateSections() async {
    try {
      _setLoading(true);

      final querySnapshot =
          await _firebase.firestore.collection('sections').get();

      if (querySnapshot.docs.isEmpty) return;

      final allSections = querySnapshot.docs
          .map((doc) => SectionModel.fromFirestore(doc))
          .toList();

      // تجميع الفصول حسب الاسم
      final sectionGroups = <String, List<SectionModel>>{};
      for (final section in allSections) {
        sectionGroups.putIfAbsent(section.name, () => []).add(section);
      }

      final batch = _firebase.firestore.batch();
      int deletedCount = 0;

      // حذف الفصول المكررة (الاحتفاظ بالأحدث أو النشط)
      for (final entry in sectionGroups.entries) {
        final sections = entry.value;
        if (sections.length > 1) {
          // ترتيب حسب النشاط أولاً ثم التاريخ
          sections.sort((a, b) {
            if (a.isActive != b.isActive) {
              return b.isActive ? 1 : -1; // النشط أولاً
            }
            return b.createdAt.compareTo(a.createdAt); // الأحدث أولاً
          });

          // حذف الفصول المكررة (الاحتفاظ بالأول)
          for (int i = 1; i < sections.length; i++) {
            final docRef =
                _firebase.firestore.collection('sections').doc(sections[i].id);
            batch.delete(docRef);
            deletedCount++;
          }
        }
      }

      if (deletedCount > 0) {
        await batch.commit();
        AppLogger.debug('تم حذف $deletedCount فصل مكرر');

        // إعادة تحميل الفصول
        await loadSections();
      }

      _setLoading(false);
    } catch (e) {
      _setError('خطأ في تنظيف الفصول المكررة: $e');
    }
  }

  // Get sections count
  int get totalSections => _sections.length;
  int get activeSectionsCount => activeSections.length;
  int get inactiveSectionsCount => _sections.where((s) => !s.isActive).length;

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

  // Manually initialize default sections
  Future<void> initializeDefaultSections() async {
    try {
      _setLoading(true);
      _clearError();
      await _initializeDefaultSections();
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError('فشل في إنشاء الفصول الافتراضية: ${e.toString()}');
    }
  }

  // Clear all data
  void clear() {
    _sections.clear();
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
