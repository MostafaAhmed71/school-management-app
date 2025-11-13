# إعداد Firebase للمشروع

## حل مشكلة الفهارس المركبة

### المشكلة
كان التطبيق يواجه خطأ في Firebase يتعلق بالفهارس المركبة:
```
Exception: خطأ في تحميل الواجبات: Exception: خطأ في جمع الواجبات cloud_firestore_failed
```

### الحل المطبق

1. **تبسيط الاستعلامات**: تم تقليل عدد شروط `where` في الاستعلامات لتجنب الحاجة للفهارس المعقدة
2. **التصفية المحلية**: تم نقل تصفية التاريخ من الاستعلام إلى التطبيق محلياً
3. **تحسين الأداء**: تم إضافة الفهارس الأساسية المطلوبة

### الملفات المحدثة

#### 1. `lib/services/homework_aggregation_service.dart`
- تبسيط استعلامات Firestore
- إضافة التصفية المحلية للتاريخ
- إصلاح مشاكل الكود

#### 2. `firestore.rules`
- قواعد الأمان الأساسية لـ Firestore
- السماح بالقراءة والكتابة للمستخدمين المصرح لهم

#### 3. `firestore.indexes.json`
- الفهارس المطلوبة للاستعلامات
- تحسين أداء البحث

#### 4. `firebase.json`
- تكوين Firebase للمشروع
- ربط القواعد والفهارس

### خطوات النشر

1. **تثبيت Firebase CLI**:
```bash
npm install -g firebase-tools
```

2. **تسجيل الدخول**:
```bash
firebase login
```

3. **تهيئة المشروع**:
```bash
firebase init
```

4. **نشر القواعد والفهارس**:
```bash
firebase deploy --only firestore
```

### نصائح مهمة

1. **تجنب الاستعلامات المعقدة**: استخدم أقل عدد ممكن من شروط `where`
2. **استخدم التصفية المحلية**: للبيانات البسيطة، قم بالتصفية في التطبيق
3. **راقب الأداء**: تأكد من أن الاستعلامات سريعة ولا تستهلك موارد كثيرة
4. **اختبر الفهارس**: تأكد من أن جميع الاستعلامات تعمل بشكل صحيح

### استكشاف الأخطاء

إذا واجهت مشاكل مع الفهارس:

1. تحقق من وحدة تحكم Firebase
2. انتظر حتى يتم إنشاء الفهارس (قد يستغرق بضع دقائق)
3. تأكد من أن الاستعلامات تطابق الفهارس المحددة
4. استخدم Firebase Emulator للاختبار المحلي

### الاستعلامات المحسنة

بدلاً من:
```dart
Query query = collection
    .where('field1', isEqualTo: value1)
    .where('field2', isEqualTo: value2)
    .where('date', isGreaterThan: startDate)
    .where('date', isLessThan: endDate);
```

استخدم:
```dart
Query query = collection
    .where('field1', isEqualTo: value1)
    .where('field2', isEqualTo: value2);

// ثم قم بالتصفية محلياً
final filteredResults = results.where((item) => 
    item.date.isAfter(startDate) && 
    item.date.isBefore(endDate)
).toList();
```

هذا النهج يقلل من تعقيد الفهارس ويحسن الأداء.
