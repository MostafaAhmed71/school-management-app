# دليل مفصل: رفع التطبيق على GitHub Releases

## الخطوات الكاملة خطوة بخطوة:

---

## الجزء الأول: إعداد المشروع على GitHub

### 1. إنشاء Repository جديد (إذا لم يكن موجوداً)

#### أ) من خلال موقع GitHub:
1. اذهب إلى [GitHub.com](https://github.com)
2. اضغط على زر **"+"** في الأعلى → **"New repository"**
3. املأ البيانات:
   - **Repository name**: `school-management-app` (أو أي اسم تريده)
   - **Description**: تطبيق إدارة المدرسة
   - **Visibility**: اختر **Private** (خاص) أو **Public** (عام)
   - **لا** تضع علامة على "Initialize this repository with a README"
4. اضغط **"Create repository"**

#### ب) ربط المشروع المحلي بـ GitHub:

افتح Terminal في مجلد المشروع (`E:\school_management_new`) وقم بتنفيذ:

```bash
# إذا كان المشروع ليس git repository بعد
git init

# إضافة جميع الملفات
git add .

# عمل commit أولي
git commit -m "Initial commit"

# إضافة remote (استبدل USERNAME و REPO_NAME بالقيم الصحيحة)
git remote add origin git remote add origin https://github.com/MostafaAhmed71/school-management-app.git

# رفع الملفات
git branch -M main
git push -u origin main
```

**مثال:**
```bash
git remote add origin https://github.com/ahmed123/school-management-app.git
```

---

## الجزء الثاني: بناء APK للتطبيق

### 1. فتح Terminal في مجلد المشروع

### 2. بناء APK للإصدار النهائي:

```bash
# بناء APK للإصدار النهائي (Release)
flutter build apk --release
```

### 3. موقع ملف APK:

بعد اكتمال البناء، ستجد ملف APK في:
```
build/app/outputs/flutter-apk/app-release.apk
```

**ملاحظة:** إذا كان حجم APK كبير، يمكنك بناء APK مقسم (Split APK):

```bash
# بناء APK مقسم (أصغر حجماً)
flutter build apk --split-per-abi --release
```

هذا سينشئ 3 ملفات:
- `app-armeabi-v7a-release.apk` (لأجهزة 32-bit)
- `app-arm64-v8a-release.apk` (لأجهزة 64-bit)
- `app-x86_64-release.apk` (للمحاكيات)

**استخدم:** `app-arm64-v8a-release.apk` (الأكثر شيوعاً)

---

## الجزء الثالث: رفع APK على GitHub Releases

### الطريقة الأولى: من خلال موقع GitHub (الأسهل)

#### 1. إنشاء Release جديد:

1. اذهب إلى repository على GitHub
2. اضغط على **"Releases"** (في الجانب الأيمن)
3. اضغط على **"Create a new release"**

#### 2. ملء بيانات Release:

**أ) Tag version:**
- اضغط على **"Choose a tag"**
- اكتب رقم الإصدار (مثل: `v1.0.0`)
- اضغط **"Create new tag: v1.0.0 on publish"**

**ب) Release title:**
```
الإصدار 1.0.0 - تحديثات وتحسينات
```

**ج) Description (وصف الإصدار):**
```
## ما الجديد في هذا الإصدار:

✅ إصلاح مشاكل الإشعارات
✅ تحسين واجهة المستخدم
✅ إضافة نظام التحديثات التلقائي

## كيفية التثبيت:

1. قم بتحميل ملف APK
2. افتح الملف على هاتفك
3. اتبع التعليمات للتثبيت

**ملاحظة:** قد تحتاج إلى تفعيل "السماح بتثبيت التطبيقات من مصادر غير معروفة" في إعدادات الأمان
```

**د) رفع APK:**
- اسحب ملف APK إلى منطقة **"Attach binaries"**
- أو اضغط **"select your files"** واختر ملف APK

**هـ) خيارات:**
- ✅ **"Set as the latest release"** (ضع علامة)
- ❌ **"Set as a pre-release"** (لا تضع علامة إلا إذا كان تجريبي)

#### 3. نشر Release:

- اضغط **"Publish release"**

---

### الطريقة الثانية: من خلال Git Commands (للمستخدمين المتقدمين)

#### 1. إنشاء Tag:

```bash
# إنشاء tag محلي
git tag -a v1.0.0 -m "الإصدار 1.0.0"

# رفع tag إلى GitHub
git push origin v1.0.0
```

#### 2. رفع APK:

```bash
# تثبيت GitHub CLI (إذا لم يكن مثبتاً)
# Windows: winget install GitHub.cli
# أو من: https://cli.github.com/

# رفع ملف APK إلى Release
gh release create v1.0.0 app-release.apk --title "الإصدار 1.0.0" --notes "تحديثات وتحسينات"
```

---

## الجزء الرابع: الحصول على رابط التحميل المباشر

### بعد إنشاء Release:

1. اذهب إلى صفحة Release على GitHub
2. اضغط على ملف APK
3. اضغط **"Download"** (أو انقر بزر الماوس الأيمن → Copy link address)
4. الرابط سيكون مثل:
   ```
   https://github.com/USERNAME/REPO_NAME/releases/download/v1.0.0/app-release.apk
   ```

### استخدام الرابط في Firebase Remote Config:

في Firebase Remote Config، ضع الرابط في:
```
app_update_download_url: https://github.com/USERNAME/REPO_NAME/releases/download/v1.0.0/app-release.apk
```

---

## الجزء الخامس: إعدادات الأمان (للمستخدمين)

### عند تثبيت APK من GitHub:

1. **Android 8.0+ (Oreo):**
   - اذهب إلى **الإعدادات** → **الأمان**
   - فعّل **"السماح بتثبيت التطبيقات من مصادر غير معروفة"**

2. **Android 9.0+ (Pie):**
   - عند فتح APK، اضغط **"الإعدادات"**
   - فعّل **"السماح من هذا المصدر"**

---

## أمثلة عملية:

### مثال 1: أول إصدار

```bash
# 1. بناء APK
flutter build apk --release

# 2. إنشاء tag
git tag -a v1.0.0 -m "الإصدار الأول"
git push origin v1.0.0

# 3. اذهب إلى GitHub → Releases → Create new release
# 4. اختر tag: v1.0.0
# 5. ارفع ملف: build/app/outputs/flutter-apk/app-release.apk
# 6. انسخ رابط التحميل
```

### مثال 2: تحديث جديد

```bash
# 1. تحديث رقم الإصدار في pubspec.yaml
# version: 1.0.1+3

# 2. بناء APK جديد
flutter build apk --release

# 3. إنشاء tag جديد
git tag -a v1.0.1 -m "تحديث 1.0.1"
git push origin v1.0.1

# 4. اذهب إلى GitHub → Releases → Create new release
# 5. اختر tag: v1.0.1
# 6. ارفع ملف APK الجديد
```

---

## نصائح مهمة:

### 1. تسمية الملفات:
- استخدم أسماء واضحة: `school-management-v1.0.0.apk`
- أو اترك الاسم الافتراضي: `app-release.apk`

### 2. حجم الملف:
- إذا كان APK أكبر من 100MB، استخدم **Split APK**
- أو استخدم **App Bundle** (AAB) بدلاً من APK

### 3. الأمان:
- إذا كان Repository **Private**، المستخدمون سيحتاجون تسجيل الدخول لتحميل APK
- للحصول على رابط عام، استخدم Repository **Public** أو **Firebase Storage**

### 4. تحديث Firebase Remote Config:

بعد كل إصدار جديد:
1. ارفع APK على GitHub Releases
2. انسخ رابط التحميل
3. اذهب إلى Firebase Console → Remote Config
4. حدّث القيم:
   - `app_current_version`: `1.0.1`
   - `app_update_download_url`: رابط GitHub الجديد

---

## استكشاف الأخطاء:

### المشكلة: لا يمكن رفع ملف APK
**الحل:** تأكد من:
- حجم الملف أقل من 100MB (للملفات المجانية)
- الملف بصيغة `.apk`
- لديك صلاحيات الكتابة على Repository

### المشكلة: الرابط لا يعمل
**الحل:** 
- تأكد من أن Release **منشور** (Published) وليس مسودة
- تأكد من أن Repository **Public** أو لديك صلاحيات الوصول

### المشكلة: المستخدمون لا يستطيعون التحميل
**الحل:**
- إذا كان Repository **Private**، المستخدمون يحتاجون حساب GitHub
- استخدم **Firebase Storage** بدلاً من ذلك للحصول على رابط عام

---

## بدائل GitHub Releases:

### 1. Firebase Storage (موصى به للخصوصية):
- ارفع APK على Firebase Storage
- احصل على رابط عام
- أضعه في Remote Config

### 2. Google Drive:
- ارفع APK على Google Drive
- انسخ الرابط
- حوّله إلى رابط مباشر

---

## ملخص سريع:

```
1. بناء APK: flutter build apk --release
2. اذهب إلى GitHub → Releases → Create new release
3. اختر/أنشئ tag (مثل: v1.0.0)
4. ارفع ملف APK
5. انسخ رابط التحميل
6. ضعه في Firebase Remote Config
```

---

## فيديو توضيحي (إن أردت):

يمكنك البحث على YouTube عن:
- "How to create GitHub Release"
- "Upload APK to GitHub Releases"
- "GitHub Releases tutorial"

---

**ملاحظة:** إذا واجهت أي مشكلة، أخبرني وسأساعدك خطوة بخطوة! 🚀

