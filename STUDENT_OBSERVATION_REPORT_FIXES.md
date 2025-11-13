# إصلاح مشاكل تقرير ملاحظة الطالب

## المشاكل التي تم إصلاحها

### 1. مشكلة عرض رقم الصف بدلاً من اسم الصف الكامل ✅

**الوصف:**
- كان يظهر "الصف 1" بدلاً من "أول متوسط" أو "أول ثانوي"
- المستخدم يريد رؤية اسم الصف الكامل مع المرحلة التعليمية

**السبب:**
- التقرير كان يحتوي فقط على رقم الصف (`grade`) بدون المرحلة التعليمية (`educationLevel`)
- لم يكن هناك طريقة لتحويل رقم الصف إلى اسم كامل

**الحل:**
1. إضافة حقل `educationLevel` إلى نموذج `StudentObservationReportModel`
2. تحديث جميع الدوال لحفظ واسترجاع `educationLevel` من قاعدة البيانات
3. استخدام `Helpers.getGradeArabic(grade, educationLevel)` لتحويل رقم الصف إلى اسم كامل
4. تحديث خدمة التصدير لعرض اسم الصف الكامل (مثل "أول متوسط" بدلاً من "1")

**الملفات المعدلة:**
- `lib/models/student_observation_report_model.dart` - إضافة حقل `educationLevel`
- `lib/services/student_observation_report_service.dart` - حفظ `educationLevel` عند إنشاء التقرير
- `lib/services/student_observation_export_service.dart` - استخدام `Helpers.getGradeArabic` لعرض اسم الصف
- `lib/screens/reports/create_student_observation_report_screen.dart` - تمرير `educationLevel` عند إنشاء التقرير
- `lib/providers/student_observation_report_provider.dart` - قبول `educationLevel` كمعامل

---

### 2. مشكلة عدم ظهور رقم جوال المعلم ✅

**الوصف:**
- رقم جوال المعلم لا يظهر في التقرير المصدّر
- كان يظهر "-" بدلاً من رقم الجوال الفعلي

**السبب:**
- في الطريقة الجديدة (اختيار حسب المعلمين)، كان الكود يحاول جلب رقم الجوال من `teacher_setups` collection
- لكن رقم الجوال مخزن في `users` collection

**الحل:**
تم تعديل الدالة `_getTeacherObservationsByIds` في ملف `lib/services/student_observation_report_service.dart`:

```dart
// جلب رقم الجوال من بيانات المستخدم في users collection
String? phoneNumber;
try {
  final userDoc = await _firebase.usersCollection.doc(teacherId).get();
  if (userDoc.exists) {
    final userData = userDoc.data() as Map<String, dynamic>?;
    phoneNumber = userData?['phoneNumber'] as String?;
    AppLogger.debug('تم جلب رقم الجوال للمعلم $teacherName: ${phoneNumber ?? "غير متوفر"}');
  }
} catch (e) {
  AppLogger.warning('لم يتمكن من جلب رقم الجوال للمعلم $teacherId: $e');
}
```

**الملفات المعدلة:**
- `lib/services/student_observation_report_service.dart` (السطور 542-556)

---



---

### 3. مشكلة خروج اسم المادة خارج الإطار ✅

**الوصف:**
- عندما يكون اسم المادة طويلاً جداً (مثل "joihodhoudhouhoiuh")، يخرج خارج إطار الخلية في الجدول
- النص لا يتم تقسيمه إلى أسطر متعددة

**السبب:**
- دالة `_wrapText` كانت تقسم النص بناءً على المسافات (spaces) فقط
- إذا كانت الكلمة طويلة جداً بدون مسافات، لا يتم تقسيمها وتخرج خارج الإطار

**الحل:**
تم تحسين دالة `_wrapText` لتقسيم الكلمات الطويلة جداً حتى لو لم تحتوي على مسافات:

```dart
static List<String> _wrapText(
    html.CanvasRenderingContext2D ctx, String text, double maxWidth) {
  if (text.isEmpty) return [''];

  final words = text.split(' ');
  final lines = <String>[];
  String currentLine = '';

  for (final word in words) {
    // التحقق من أن الكلمة نفسها ليست أطول من العرض المتاح
    final wordMetrics = ctx.measureText(word);

    if (wordMetrics.width! > maxWidth) {
      // إذا كانت الكلمة أطول من العرض المتاح، نقسمها إلى أجزاء
      if (currentLine.isNotEmpty) {
        lines.add(currentLine);
        currentLine = '';
      }

      // تقسيم الكلمة الطويلة إلى أجزاء
      String remainingWord = word;
      while (remainingWord.isNotEmpty) {
        String chunk = '';
        for (int i = 1; i <= remainingWord.length; i++) {
          final testChunk = remainingWord.substring(0, i);
          final chunkMetrics = ctx.measureText(testChunk);
          if (chunkMetrics.width! <= maxWidth) {
            chunk = testChunk;
          } else {
            break;
          }
        }

        if (chunk.isEmpty) {
          // إذا لم نتمكن من وضع حتى حرف واحد، نأخذ حرف واحد على الأقل
          chunk = remainingWord.substring(0, 1);
        }

        lines.add(chunk);
        remainingWord = remainingWord.substring(chunk.length);
      }
    } else {
      // الكلمة عادية، نحاول إضافتها للسطر الحالي
      final testLine = currentLine.isEmpty ? word : '$currentLine $word';
      final metrics = ctx.measureText(testLine);

      if (metrics.width! <= maxWidth) {
        currentLine = testLine;
      } else {
        if (currentLine.isNotEmpty) {
          lines.add(currentLine);
        }
        currentLine = word;
      }
    }
  }

  if (currentLine.isNotEmpty) {
    lines.add(currentLine);
  }

  return lines.isEmpty ? [''] : lines;
}
```

**الملفات المعدلة:**
- `lib/services/student_observation_export_service.dart` (السطور 417-479)

---

## ملخص التغييرات

### الملفات المعدلة:

1. **lib/models/student_observation_report_model.dart**
   - إضافة حقل `educationLevel` إلى النموذج
   - تحديث دوال `fromFirestore` و `toFirestore` و `copyWith` لدعم `educationLevel`

2. **lib/services/student_observation_report_service.dart**
   - إصلاح جلب رقم الجوال من `users` collection بدلاً من `teacher_setups`
   - حفظ `educationLevel` عند إنشاء التقرير
   - إضافة سجلات تتبع (logging) لتسهيل تتبع المشاكل

3. **lib/services/student_observation_export_service.dart**
   - استخدام `Helpers.getGradeArabic` لعرض اسم الصف الكامل (مثل "أول متوسط")
   - تحسين عرض الصف والفصل في التقرير المصدّر
   - عرض "متعدد" بدلاً من "غير محدد" عندما لا يكون هناك صف محدد
   - تحسين دالة `_wrapText` لتقسيم الكلمات الطويلة جداً التي تخرج خارج الإطار

4. **lib/screens/reports/create_student_observation_report_screen.dart**
   - تمرير `educationLevel` عند إنشاء التقرير
   - تحسين اختيار الصف والمرحلة التعليمية في الطريقة الجديدة

5. **lib/providers/student_observation_report_provider.dart**
   - قبول `educationLevel` كمعامل في `createReportByTeachers`

---

## النتيجة المتوقعة

بعد هذه التعديلات:

✅ **اسم الصف:**
- سيظهر اسم الصف الكامل مثل "أول متوسط" أو "ثاني ثانوي"
- إذا كان هناك فصل، سيظهر "أول متوسط - أ"
- إذا لم يكن هناك صف محدد (معلمين من صفوف متعددة)، سيظهر "متعدد"

✅ **رقم الجوال:**
- سيظهر رقم جوال المعلم بشكل صحيح في التقرير المصدّر
- إذا لم يكن هناك رقم جوال، سيظهر "-"

✅ **اسم المادة:**
- سيتم تقسيم أسماء المواد الطويلة جداً إلى أسطر متعددة
- لن يخرج النص خارج إطار الخلية مهما كان طويلاً
- يتم التقسيم بذكاء بناءً على عرض الخلية المتاح

---

## ⚠️ ملاحظة مهمة جداً

**التقارير القديمة التي تم إنشاؤها قبل هذه التعديلات لن تظهر فيها التحسينات!**

السبب: التقارير القديمة محفوظة في قاعدة البيانات بدون رقم الجوال أو الصف، لأنها تم إنشاؤها قبل التعديلات.

**الحل:**
1. **احذف التقرير القديم** (أو اتركه كما هو)
2. **أنشئ تقرير جديد** بعد التعديلات
3. التقرير الجديد سيحتوي على رقم الجوال والصف بشكل صحيح

---

## اختبار التغييرات

للتأكد من أن التغييرات تعمل بشكل صحيح:

### الخطوة 1: التحقق من أرقام الجوال
- افتح Firebase Console
- اذهب إلى `users` collection
- تأكد من أن المعلمين لديهم حقل `phoneNumber` مملوء

### الخطوة 2: إنشاء تقرير جديد
1. افتح التطبيق
2. اذهب إلى صفحة إنشاء تقرير ملاحظة الطالب
3. أنشئ تقرير جديد (باستخدام أي من الطريقتين)
4. **افتح Console في المتصفح** (F12) وشاهد السجلات (logs)
5. يجب أن ترى رسائل مثل:
   ```
   📝 معلومات التقرير قبل الحفظ:
     - اسم الطالب: ...
     - الصف: 1 (أو null)
     - الفصل: أ (أو null)
     - عدد ملاحظات المعلمين: ...
     - معلم 1: ..., مادة: ..., جوال: 05xxxxxxxx
   ```

### الخطوة 3: تصدير التقرير
1. بعد أن يكمل المعلمون ملاحظاتهم
2. اذهب إلى صفحة تفاصيل التقرير
3. اضغط على زر "تصدير"
4. **افتح Console في المتصفح** (F12) وشاهد السجلات
5. يجب أن ترى رسائل مثل:
   ```
   📤 تصدير تقرير ملاحظة الطالب:
     - اسم الطالب: ...
     - الصف: 1 (أو null)
     - الفصل: أ (أو null)
     - عدد الملاحظات المكتملة: ...
     - معلم 1: ..., مادة: ..., جوال: 05xxxxxxxx
   ```
6. تحقق من التقرير المصدّر:
   - يجب أن يظهر رقم الجوال في عمود "رقم الجوال"
   - يجب أن يظهر الصف (أو "متعدد" إذا لم يكن محدداً)

---

## ملاحظات إضافية

### تحسينات مستقبلية محتملة:

1. **إضافة حقل اختيار الصف والفصل في الطريقة الجديدة:**
   - حالياً، الطريقة الجديدة تسمح باختيار معلمين من صفوف متعددة
   - يمكن إضافة خيار لتحديد صف وفصل محدد للتقرير

2. **تحسين عرض المعلومات في التقرير:**
   - إضافة معلومات إضافية مثل المرحلة التعليمية
   - تحسين تنسيق التقرير

3. **التحقق من صحة البيانات:**
   - إضافة تحقق من أن المعلم لديه رقم جوال قبل إنشاء التقرير
   - عرض تحذير إذا كان هناك معلمين بدون أرقام جوال

---

## تاريخ الإصلاح

- **التاريخ:** 2025-10-26
- **المطور:** Augment Agent
- **الإصدار:** 1.0.0+2

