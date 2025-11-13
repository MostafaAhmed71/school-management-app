# إعداد فهارس Firebase Firestore

## المشكلة الحالية
```
[cloud_firestore/failed-precondition] The query requires an index.
```

## الحل: إنشاء الفهرس المطلوب

### الطريقة الأولى: استخدام الرابط المباشر

1. **انسخ الرابط من رسالة الخطأ**:
   ```
   https://console.firebase.google.com/v1/r/project/plan-fd4d9/firestore/indexes?create_composite=...
   ```

2. **افتح الرابط في المتصفح**
3. **اضغط على "Create Index"**
4. **انتظر حتى يكتمل بناء الفهرس**

### الطريقة الثانية: إنشاء الفهرس يدوياً

#### 1. انتقل إلى Firebase Console
- افتح [Firebase Console](https://console.firebase.google.com)
- اختر مشروع `plan-fd4d9`
- انتقل إلى **Firestore Database**
- اضغط على تبويب **Indexes**

#### 2. إنشاء فهرس جديد
- اضغط على **"Create Index"**
- أدخل المعلومات التالية:

```
Collection ID: homeworks
Fields:
  - educationLevel (Ascending)
  - date (Ascending)
Query scope: Collection
```

#### 3. انتظار اكتمال البناء
- قد يستغرق بناء الفهرس من دقائق إلى ساعات حسب حجم البيانات
- ستظهر حالة "Building" ثم "Enabled" عند الانتهاء

### الطريقة الثالثة: استخدام Firebase CLI

```bash
# تثبيت Firebase CLI (إذا لم يكن مثبتاً)
npm install -g firebase-tools

# تسجيل الدخول
firebase login

# انتقل إلى مجلد المشروع
cd /path/to/your/project

# إنشاء ملف firestore.indexes.json
```

**محتوى ملف `firestore.indexes.json`:**
```json
{
  "indexes": [
    {
      "collectionGroup": "homeworks",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "educationLevel",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "date",
          "order": "ASCENDING"
        }
      ]
    }
  ],
  "fieldOverrides": []
}
```

```bash
# نشر الفهارس
firebase deploy --only firestore:indexes
```

## الفهارس الإضافية المقترحة

لتحسين الأداء، يُنصح بإنشاء الفهارس التالية أيضاً:

### 1. فهرس للواجبات حسب المعلم والتاريخ
```
Collection: homeworks
Fields:
  - teacherId (Ascending)
  - date (Ascending)
```

### 2. فهرس للواجبات حسب المستوى والصف
```
Collection: homeworks
Fields:
  - educationLevel (Ascending)
  - grade (Ascending)
```

### 3. فهرس للخطط الأسبوعية
```
Collection: weeklyPlans
Fields:
  - educationLevel (Ascending)
  - weekNumber (Ascending)
```

### 4. فهرس للخطط حسب الفصل
```
Collection: weeklyPlans
Fields:
  - educationLevel (Ascending)
  - grade (Ascending)
  - section (Ascending)
```

## ملف firestore.indexes.json الكامل

```json
{
  "indexes": [
    {
      "collectionGroup": "homeworks",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "educationLevel",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "date",
          "order": "ASCENDING"
        }
      ]
    },
    {
      "collectionGroup": "homeworks",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "teacherId",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "date",
          "order": "ASCENDING"
        }
      ]
    },
    {
      "collectionGroup": "homeworks",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "educationLevel",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "grade",
          "order": "ASCENDING"
        }
      ]
    },
    {
      "collectionGroup": "weeklyPlans",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "educationLevel",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "weekNumber",
          "order": "ASCENDING"
        }
      ]
    },
    {
      "collectionGroup": "weeklyPlans",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "educationLevel",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "grade",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "section",
          "order": "ASCENDING"
        }
      ]
    }
  ],
  "fieldOverrides": []
}
```

## التحقق من حالة الفهارس

### في Firebase Console:
1. انتقل إلى **Firestore Database > Indexes**
2. تحقق من أن جميع الفهارس تظهر بحالة **"Enabled"**

### في الكود:
```dart
// سيعمل الكود الحالي تلقائياً بعد إنشاء الفهرس
// أو سيستخدم الطريقة البديلة إذا لم يكن الفهرس متاحاً
```

## ملاحظات مهمة

1. **الوقت**: قد يستغرق بناء الفهرس وقتاً طويلاً للمجموعات الكبيرة
2. **التكلفة**: الفهارس تستهلك مساحة تخزين إضافية
3. **الصيانة**: يتم تحديث الفهارس تلقائياً عند إضافة/تعديل/حذف البيانات
4. **الحد الأقصى**: يمكن إنشاء حتى 200 فهرس مركب لكل قاعدة بيانات

## استكشاف الأخطاء

### إذا فشل إنشاء الفهرس:
1. تحقق من صحة أسماء الحقول
2. تأكد من وجود البيانات في المجموعة
3. تحقق من صلاحيات المشروع

### إذا استمرت مشكلة الاستعلام:
1. تأكد من أن الفهرس في حالة "Enabled"
2. جرب إعادة تشغيل التطبيق
3. تحقق من تطابق أسماء الحقول في الاستعلام مع الفهرس
