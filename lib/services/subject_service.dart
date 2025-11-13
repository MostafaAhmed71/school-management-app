import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class SubjectService {
  static SubjectService? _instance;
  static SubjectService get instance => _instance ??= SubjectService._();

  SubjectService._();

  final FirebaseService _firebase = FirebaseService.instance;

  // Initialize default subjects
  Future<void> initializeDefaultSubjects() async {
    try {
      final snapshot = await _firebase.subjectsCollection.limit(1).get();

      // Only initialize if no subjects exist
      if (snapshot.docs.isEmpty) {
        final defaultSubjects = DefaultSubjects.getDefaultSubjects();

        final batch = _firebase.firestore.batch();

        for (final subject in defaultSubjects) {
          final docRef = _firebase.subjectsCollection.doc(subject.id);
          batch.set(docRef, subject.toFirestore());
        }

        await batch.commit();
      }
    } catch (e) {
      throw Exception('خطأ في تهيئة المواد الافتراضية: $e');
    }
  }

  // Create subject
  Future<String> createSubject(SubjectModel subject) async {
    try {
      final docRef =
          await _firebase.subjectsCollection.add(subject.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في إنشاء المادة: $e');
    }
  }

  // Update subject
  Future<void> updateSubject(SubjectModel subject) async {
    try {
      await _firebase.subjectsCollection
          .doc(subject.id)
          .update(subject.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث المادة: $e');
    }
  }

  // Delete subject
  Future<void> deleteSubject(String subjectId) async {
    try {
      // Soft delete by setting isActive to false
      await _firebase.subjectsCollection.doc(subjectId).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('خطأ في حذف المادة: $e');
    }
  }

  // Get subject by ID
  Future<SubjectModel?> getSubjectById(String subjectId) async {
    try {
      final doc = await _firebase.subjectsCollection.doc(subjectId).get();
      if (doc.exists) {
        return SubjectModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب المادة: $e');
    }
  }

  // Get all subjects
  Stream<List<SubjectModel>> getAllSubjects() {
    // Load all subjects and filter client-side for isActive (handles missing field or varied formats)
    // استخدام snapshots() بدون orderBy لتجنب مشاكل الفهرس
    return _firebase.subjectsCollection.snapshots().map(
      (snapshot) {
        final all = snapshot.docs
            .map((doc) {
              try {
                return SubjectModel.fromFirestore(doc);
              } catch (e) {
                // تجاهل الوثائق التي لا يمكن تحويلها
                return null;
              }
            })
            .where((s) => s != null)
            .cast<SubjectModel>()
            .toList();
        // Treat missing isActive as true (SubjectModel defaults to true)
        final active = all.where((s) => s.isActive).toList();
        // ترتيب حسب الاسم بعد التصفية
        active.sort((a, b) => a.name.compareTo(b.name));
        return active;
      },
    );
  }

  // Get all subjects as Future (for public screens without auth)
  Future<List<SubjectModel>> getAllSubjectsFuture() async {
    try {
      print('🔄 بدء تحميل المواد من Firestore...');
      print('📚 Collection: subjects');
      print('🔐 Firebase initialized: ${Firebase.apps.isNotEmpty}');
      print('🔐 Firestore instance: ${_firebase.firestore.app.name}');
      
      // محاولة قراءة مباشرة من Firestore
      try {
        final testSnapshot = await _firebase.firestore.collection('subjects').limit(1).get();
        print('✅ اختبار القراءة نجح: ${testSnapshot.docs.length} وثيقة');
      } catch (testError) {
        print('❌ اختبار القراءة فشل: $testError');
        throw Exception('لا يمكن قراءة المواد من Firestore. قد تكون قواعد الأمان تمنع القراءة بدون مصادقة: $testError');
      }
      
      final snapshot = await _firebase.subjectsCollection.get();
      print('✅ تم جلب ${snapshot.docs.length} وثيقة من Firestore');
      
      if (snapshot.docs.isEmpty) {
        print('⚠️ لا توجد وثائق في collection subjects');
        return [];
      }
      
      final all = <SubjectModel>[];
      for (final doc in snapshot.docs) {
        try {
          print('📄 معالجة الوثيقة: ${doc.id}');
          final data = doc.data();
          print('📊 بيانات الوثيقة: $data');
          
          final subject = SubjectModel.fromFirestore(doc);
          print('✅ تم تحويل المادة: ${subject.name} - نشطة: ${subject.isActive} - متاحة لولي الأمر: ${subject.isAvailableForParents}');
          all.add(subject);
        } catch (e) {
          print('❌ خطأ في تحويل الوثيقة ${doc.id}: $e');
          final data = doc.data();
          print('📊 بيانات الوثيقة التالفة: $data');
        }
      }
      
      print('📚 إجمالي المواد المحملة: ${all.length}');
      final active = all.where((s) => s.isActive).toList();
      print('✅ المواد النشطة: ${active.length}');
      active.sort((a, b) => a.name.compareTo(b.name));
      return active;
    } catch (e, stackTrace) {
      print('❌ خطأ في تحميل المواد: $e');
      print('📚 Stack trace: $stackTrace');
      throw Exception('خطأ في تحميل المواد: $e');
    }
  }

  // Get subjects by education level
  Stream<List<SubjectModel>> getSubjectsByEducationLevel(
    EducationLevel educationLevel,
  ) {
    // Use getAllSubjects stream and filter by parsed education level - this copes with different storage formats
    return getAllSubjects().map((list) =>
        list.where((s) => s.educationLevel == educationLevel).toList());
  }

  // Get subjects by education level and grade
  Future<List<SubjectModel>> getSubjectsByEducationLevelAndGrade(
    EducationLevel educationLevel,
    int grade,
  ) async {
    try {
      // Use getAllSubjects to ensure consistent parsing and isActive handling
      final all = await getAllSubjects().first;
      final list = all
          .where((subject) =>
              subject.educationLevel == educationLevel &&
              subject.isAvailableForGrade(grade))
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    } catch (e) {
      throw Exception('خطأ في جلب المواد: $e');
    }
  }

  // Get subjects for teacher
  Future<List<SubjectModel>> getSubjectsForTeacher(
      List<String> subjectIds) async {
    try {
      if (subjectIds.isEmpty) return [];

      final subjects = <SubjectModel>[];

      // Firestore has a limit of 10 items in 'in' queries
      const batchSize = 10;

      for (int i = 0; i < subjectIds.length; i += batchSize) {
        final batch = subjectIds.skip(i).take(batchSize).toList();

        final snapshot = await _firebase.subjectsCollection
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        subjects.addAll(
            snapshot.docs.map((doc) => SubjectModel.fromFirestore(doc)));
      }

      subjects.sort((a, b) => a.name.compareTo(b.name));
      return subjects;
    } catch (e) {
      throw Exception('خطأ في جلب مواد المعلم: $e');
    }
  }

  // Check if subject name exists
  Future<bool> subjectNameExists(String name, EducationLevel educationLevel,
      {String? excludeId}) async {
    try {
      // Query by name then verify education level and active flag in code to tolerate format differences
      final snapshot = await _firebase.subjectsCollection
          .where('name', isEqualTo: name)
          .get();
      final matches = snapshot.docs
          .map((d) => SubjectModel.fromFirestore(d))
          .where((s) => s.educationLevel == educationLevel && s.isActive)
          .toList();
      if (excludeId != null) return matches.any((s) => s.id != excludeId);
      return matches.isNotEmpty;
    } catch (e) {
      throw Exception('خطأ في التحقق من اسم المادة: $e');
    }
  }

  // Get subjects statistics
  Future<Map<String, int>> getSubjectsStatistics() async {
    try {
      final all = await _firebase.subjectsCollection.get();
      final subjects = all.docs
          .map((d) => SubjectModel.fromFirestore(d))
          .where((s) => s.isActive)
          .toList();
      final stats = <String, int>{
        'total': subjects.length,
        'middle': 0,
        'high': 0
      };
      for (final subject in subjects) {
        switch (subject.educationLevel) {
          case EducationLevel.middle:
            stats['middle'] = stats['middle']! + 1;
            break;
          case EducationLevel.high:
            stats['high'] = stats['high']! + 1;
            break;
        }
      }
      return stats;
    } catch (e) {
      throw Exception('خطأ في جلب إحصائيات المواد: $e');
    }
  }

  // Bulk update subjects
  Future<void> bulkUpdateSubjects(List<SubjectModel> subjects) async {
    try {
      final batch = _firebase.firestore.batch();

      for (final subject in subjects) {
        final docRef = _firebase.subjectsCollection.doc(subject.id);
        batch.update(docRef, subject.toFirestore());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('خطأ في التحديث المجمع للمواد: $e');
    }
  }
}
