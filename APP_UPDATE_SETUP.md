# دليل إعداد نظام التحديثات باستخدام Firebase Remote Config

## الخطوات المطلوبة:

### 1. تثبيت الحزم
```bash
flutter pub get
```

### 2. إعداد Firebase Remote Config

#### أ) الذهاب إلى Firebase Console:
1. افتح [Firebase Console](https://console.firebase.google.com/)
2. اختر مشروعك
3. من القائمة الجانبية، اختر **Remote Config**

#### ب) إضافة المعاملات (Parameters):

أضف المعاملات التالية في Remote Config:

| اسم المعامل | النوع | القيمة الافتراضية | الوصف |
|------------|------|------------------|-------|
| `app_current_version` | String | `1.0.0` | الإصدار الحالي المتاح |
| `app_min_required_version` | String | `1.0.0` | الحد الأدنى المطلوب (للتحديثات الإجبارية) |
| `app_update_download_url` | String | `` | رابط تحميل APK (مثل: رابط GitHub Releases أو Firebase Storage) |
| `app_update_is_mandatory` | Boolean | `false` | هل التحديث إجباري؟ |
| `app_update_message` | String | `يتوفر تحديث جديد للتطبيق` | رسالة للمستخدم |
| `app_update_enabled` | Boolean | `true` | تفعيل/تعطيل نظام التحديثات |

#### ج) مثال على القيم:

**لإصدار جديد اختياري:**
```
app_current_version: 1.2.0
app_min_required_version: 1.0.0
app_update_download_url: https://github.com/username/repo/releases/download/v1.2.0/app-release.apk
app_update_is_mandatory: false
app_update_message: تحديث جديد متاح! يحتوي على تحسينات وإصلاحات
app_update_enabled: true
```

**لإصدار إجباري:**
```
app_current_version: 1.2.0
app_min_required_version: 1.2.0
app_update_download_url: https://github.com/username/repo/releases/download/v1.2.0/app-release.apk
app_update_is_mandatory: true
app_update_message: تحديث إجباري! يرجى التحديث للمتابعة
app_update_enabled: true
```

### 3. رفع APK

#### خيارات رفع APK:

**أ) GitHub Releases (مجاني 100%):**
📖 **راجع الدليل المفصل:** `GITHUB_RELEASES_GUIDE.md`

**ملخص سريع:**
1. بناء APK: `flutter build apk --release`
2. اذهب إلى repository على GitHub
3. اضغط على **Releases** → **Create a new release**
4. اختر/أنشئ tag (مثل: `v1.0.0`)
5. ارفع ملف APK من: `build/app/outputs/flutter-apk/app-release.apk`
6. انسخ رابط التحميل المباشر (مثل: `https://github.com/USERNAME/REPO/releases/download/v1.0.0/app-release.apk`)

**ب) Firebase Storage (مجاني حتى 5GB):**
1. اذهب إلى Firebase Console → Storage
2. ارفع ملف APK
3. انسخ رابط التحميل

**ج) Google Drive (مجاني):**
1. ارفع APK على Google Drive
2. انسخ الرابط
3. حوله إلى رابط مباشر (استخدم أدوات مثل: [Direct Link Generator](https://sites.google.com/site/gdocs2direct/))

### 4. تحديث رقم الإصدار في التطبيق

في ملف `pubspec.yaml`:
```yaml
version: 1.0.0+2
#        ^^^^^ ^
#        |     |
#        |     buildNumber
#        version
```

### 5. كيفية عمل النظام:

1. **عند بدء التطبيق:**
   - يتم التحقق من Remote Config
   - مقارنة إصدار التطبيق الحالي بالإصدار على السيرفر
   - إذا كان هناك تحديث، يتم عرض حوار

2. **الحوار:**
   - إذا كان التحديث **اختياري**: يمكن للمستخدم إغلاق الحوار
   - إذا كان التحديث **إجباري**: لا يمكن إغلاق الحوار حتى يتم التحديث

3. **التحميل:**
   - عند الضغط على "تحميل التحديث"، يتم فتح رابط التحميل في المتصفح
   - المستخدم يقوم بتحميل وتثبيت APK يدوياً

### 6. ملاحظات مهمة:

- ✅ النظام يعمل فقط على **Android** (للموبايل)
- ✅ لا يعمل على **Web**
- ✅ التحديثات يتم جلبها كل **ساعة** (يمكن تغييرها في الكود)
- ✅ يمكن إعادة الجلب يدوياً باستخدام `AppUpdateService.instance.forceFetch()`

### 7. اختبار النظام:

1. ضع إصدار قديم في Remote Config (مثل: `1.0.1` بينما التطبيق `1.0.0`)
2. شغّل التطبيق
3. يجب أن يظهر حوار التحديث

### 8. إيقاف نظام التحديثات مؤقتاً:

في Remote Config، غيّر:
```
app_update_enabled: false
```

---

## مثال على استخدام يدوي:

```dart
// في أي مكان في التطبيق
final updateResult = await AppUpdateService.instance.checkForUpdate();
if (updateResult.hasUpdate) {
  // عرض حوار التحديث
  showDialog(
    context: context,
    builder: (context) => AppUpdateDialog(updateResult: updateResult),
  );
}
```

---

## استكشاف الأخطاء:

- إذا لم يظهر حوار التحديث:
  1. تحقق من أن `app_update_enabled` = `true`
  2. تحقق من أن رقم الإصدار في Remote Config أكبر من رقم التطبيق
  3. تحقق من السجلات (Logs) في AppLogger

- إذا كان الرابط لا يعمل:
  1. تأكد من أن الرابط مباشر (direct link)
  2. تأكد من أن APK متاح للتحميل العام

