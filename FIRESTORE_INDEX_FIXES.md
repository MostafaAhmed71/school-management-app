# إصلاح مشاكل الفهارس المركبة في Firestore

## المشكلة
كان التطبيق يواجه خطأ في قاعدة البيانات يتطلب إنشاء فهرس مركب (composite index) عند محاولة الاستعلام باستخدام عدة حقول في نفس الوقت.

## الحلول المطبقة

### 1. تعديل استعلامات الخطط الأسبوعية

#### الملفات المعدلة:
- `lib/services/weekly_plan_service.dart`
- `lib/services/weekly_plan_aggregation_service.dart`

#### التغييرات:

**قبل الإصلاح:**
```dart
final snapshot = await _firebase.weeklyPlansCollection
    .where('educationLevel', isEqualTo: educationLevel.toString().split('.').last)
    .where('grade', isEqualTo: grade)
    .where('section', isEqualTo: section)
    .where('weekNumber', isEqualTo: weekNumber)
    .get();
```

**بعد الإصلاح:**
```dart
// استخدام التصفية المحلية لتجنب مشكلة الفهرس المركب
final snapshot = await _firebase.weeklyPlansCollection
    .where('educationLevel', isEqualTo: educationLevel.toString().split('.').last)
    .get();

final plans = snapshot.docs
    .map((doc) => WeeklyPlanModel.fromFirestore(doc))
    .where((plan) => 
        plan.grade == grade && 
        plan.section == section && 
        plan.weekNumber == weekNumber)
    .toList();
```

### 2. الدوال المصلحة:

1. **`_checkPeriodConflict()`** - فحص تعارض الحصص
2. **`getAvailablePeriods()`** - الحصول على الحصص المتاحة
3. **`getWeeklyPlansForClass()`** - جلب خطط فصل محدد
4. **`aggregateWeeklyPlanForClass()`** - تجميع خطة لفصل محدد

### 3. الاستراتيجية المستخدمة

بدلاً من الاعتماد على فهارس مركبة معقدة، تم تطبيق:

1. **استعلام أولي بسيط**: استخدام شرط واحد أو شرطين فقط
2. **تصفية محلية**: تطبيق باقي الشروط في الكود بدلاً من قاعدة البيانات
3. **أداء محسن**: تقليل عدد الاستعلامات المعقدة

### 4. الفوائد

- ✅ تجنب الحاجة لإنشاء فهارس مركبة معقدة
- ✅ مرونة أكبر في التصفية
- ✅ سهولة الصيانة والتطوير
- ✅ تقليل التعقيد في قاعدة البيانات

### 5. الفهارس الموجودة

الفهارس المطلوبة والموجودة في `firestore.weekly-plans.indexes.json`:

```json
{
  "indexes": [
    {
      "collectionGroup": "weeklyPlans",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "teacherId", "order": "ASCENDING"},
        {"fieldPath": "weekNumber", "order": "ASCENDING"}
      ]
    },
    {
      "collectionGroup": "weeklyPlans",
      "queryScope": "COLLECTION", 
      "fields": [
        {"fieldPath": "educationLevel", "order": "ASCENDING"},
        {"fieldPath": "weekNumber", "order": "ASCENDING"}
      ]
    }
  ]
}
```

## التحديث الأخير - إصلاح جميع استعلامات orderBy

### الاستعلامات المصلحة الإضافية:

#### في WeeklyPlanService:
1. **`getTeacherWeeklyPlans()`** - إزالة `orderBy` واستخدام ترتيب محلي
2. **`getWeeklyPlansByEducationLevel()`** - إزالة `orderBy` واستخدام ترتيب محلي

#### في HomeworkService:
1. **`getTeacherHomeworks()`** - إزالة `orderBy` واستخدام ترتيب محلي
2. **`getHomeworksByDateRange()`** - إزالة `orderBy` واستخدام ترتيب محلي
3. **`getHomeworksByEducationLevel()`** - إزالة `orderBy` واستخدام ترتيب محلي
4. **`getHomeworksForExport()`** - إزالة `orderBy` واستخدام ترتيب محلي

### الاستراتيجية المحدثة:

```dart
// بدلاً من:
.where('field', isEqualTo: value)
.orderBy('date', descending: true)

// استخدم:
.where('field', isEqualTo: value)
// ثم في الكود:
results.sort((a, b) => b.date.compareTo(a.date));
```

## النتيجة

تم حل جميع مشاكل الفهارس المركبة بنجاح، والآن يمكن للتطبيق العمل بدون أخطاء في قاعدة البيانات.
