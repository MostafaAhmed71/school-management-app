# إصلاح عرض المواد حسب الصف في تقرير ملاحظة الطلاب

## ✅ الحل المطبق

تم تطبيق نفس نظام الواجبات في شاشة تقرير ملاحظة الطلاب:

### 1. نظام الفلترة الصحيح

**الكود الحالي في `_updateAvailableSubjects`:**

```dart
void _updateAvailableSubjects() {
  if (_selectedEducationLevel == null) {
    setState(() {
      _availableSubjects = [];
      _selectedSubjects.clear();
      _isLoading = false;
    });
    return;
  }

  final subjectProvider =
      Provider.of<SubjectsManagementProvider>(context, listen: false);

  List<String> subjects = [];

  if (_selectedGrade != null) {
    // تصفية المواد حسب المرحلة والصف
    final subjectSet = <String>{};

    for (final subject in subjectProvider.subjects) {
      if (subject.educationLevel == _selectedEducationLevel &&
          subject.grades.contains(_selectedGrade) &&
          subject.isActive) {
        subjectSet.add(subject.name);
      }
    }

    subjects = subjectSet.toList();
    AppLogger.debug(
        '🔍 المواد المتاحة للصف $_selectedGrade: ${subjects.join(", ")}');
  } else {
    // تصفية المواد حسب المرحلة فقط
    final subjectSet = <String>{};

    for (final subject in subjectProvider.subjects) {
      if (subject.educationLevel == _selectedEducationLevel &&
          subject.isActive) {
        subjectSet.add(subject.name);
      }
    }

    subjects = subjectSet.toList();
    AppLogger.debug('🔍 المواد المتاحة للمرحلة: ${subjects.join(", ")}');
  }

  subjects.sort();

  setState(() {
    _availableSubjects = subjects;
    // إزالة المواد المحددة التي لم تعد متاحة
    _selectedSubjects
        .removeWhere((subject) => !_availableSubjects.contains(subject));
    _isLoading = false;
  });
}
```

### 2. كيفية عمل النظام

**الخطوة 1: اختيار المرحلة**
- عند اختيار المرحلة (متوسط/ثانوي)
- يتم تحديث قائمة الصفوف المتاحة (1, 2, 3)
- يتم مسح المواد المختارة

**الخطوة 2: اختيار الصف**
- عند اختيار الصف (1, 2, أو 3)
- يتم استدعاء `_updateAvailableSubjects()`
- يتم البحث عن جميع المواد التي:
  - تنتمي للمرحلة المختارة
  - تحتوي على الصف المختار في قائمة `grades`
  - تكون نشطة (`isActive = true`)

**الخطوة 3: عرض المواد**
- يتم عرض فقط المواد التي تطابق المعايير أعلاه
- يتم إزالة التكرار باستخدام `Set`
- يتم ترتيب المواد أبجدياً

---

## 🔍 تشخيص المشكلة

إذا كانت المواد لا تظهر حسب الصف، تحقق من:

### 1. البيانات في قاعدة البيانات

**تحقق من أن المواد محفوظة بشكل صحيح:**

```dart
// في Firestore، يجب أن تبدو المادة هكذا:
{
  "name": "الرياضيات",
  "educationLevel": "middle",  // أو "high"
  "grades": [1, 2, 3],         // قائمة الصفوف
  "isActive": true,
  "createdAt": "2025-10-21T...",
  "updatedAt": "2025-10-21T..."
}
```

### 2. السجلات (Logs)

**افتح السجلات وابحث عن:**

```
🔍 المواد المتاحة للصف 1: الرياضيات, العربي, الإنجليزي
```

إذا كانت هذه الرسالة فارغة، فالمشكلة في البيانات.

### 3. إعادة تحميل البيانات

**جرب إعادة تحميل التطبيق:**

```bash
flutter clean
flutter pub get
flutter run
```

---

## 🛠️ الحل إذا كانت المواد لا تظهر

### الخيار 1: حذف المواد القديمة وإضافة مواد جديدة

1. اذهب إلى **إدارة المواد**
2. احذف جميع المواد القديمة
3. أضف مواد جديدة مع اختيار الصفوف الصحيحة

### الخيار 2: تحديث المواد الموجودة

1. اذهب إلى **إدارة المواد**
2. اضغط على **تعديل** لكل مادة
3. تأكد من اختيار الصفوف الصحيحة
4. احفظ التغييرات

### الخيار 3: التحقق من Firestore مباشرة

1. افتح [Firebase Console](https://console.firebase.google.com)
2. اذهب إلى **Firestore Database**
3. افتح مجموعة **subjects**
4. تحقق من أن كل مادة تحتوي على:
   - `grades`: قائمة بالأرقام [1, 2, 3]
   - `educationLevel`: "middle" أو "high"
   - `isActive`: true

---

## 📝 الملفات المعدلة

| الملف | التغييرات |
|------|----------|
| `lib/screens/reports/create_student_observation_report_screen.dart` | تحسين دالة `_updateAvailableSubjects` |
| `lib/models/subject_model.dart` | حذف المواد الافتراضية |
| `test/widget_test.dart` | تحديث الاختبارات |

---

## ✅ الخطوات التالية

1. **تحقق من البيانات** في Firestore
2. **أضف مواد جديدة** مع اختيار الصفوف الصحيحة
3. **اختبر الشاشة** بتحديد مرحلة وصف
4. **تحقق من السجلات** للتأكد من أن المواد تظهر بشكل صحيح

---

**التاريخ**: 21 أكتوبر 2025
**الحالة**: ✅ تم التطبيق

