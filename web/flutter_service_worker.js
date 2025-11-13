// تخصيص service worker لضمان تحميل القوالب
const CACHE_NAME = 'school-management-v1';
const TEMPLATE_CACHE = 'templates-cache-v1';

// قائمة الملفات المطلوب تخزينها مؤقتاً
const CORE_FILES = [
  '/',
  '/main.dart.js',
  '/flutter.js',
  '/assets/AssetManifest.json',
  '/assets/FontManifest.json',
];

// قائمة القوالب المطلوب تخزينها مؤقتاً
const TEMPLATE_FILES = [
  '/assets/templates/homework%20temp.jpeg',
  '/assets/templates/plane%20temp.jpeg',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    Promise.all([
      // تخزين الملفات الأساسية
      caches.open(CACHE_NAME).then((cache) => {
        return cache.addAll(CORE_FILES);
      }),
      // تخزين القوالب
      caches.open(TEMPLATE_CACHE).then((cache) => {
        return cache.addAll(TEMPLATE_FILES);
      })
    ])
  );
});

self.addEventListener('fetch', (event) => {
  // التعامل مع طلبات القوالب بشكل خاص
  if (event.request.url.includes('/assets/templates/')) {
    event.respondWith(
      caches.open(TEMPLATE_CACHE).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response) {
            return response;
          }
          // إذا لم يكن في التخزين المؤقت، جلب من الشبكة
          return fetch(event.request).then((networkResponse) => {
            // حفظ في التخزين المؤقت للمرة القادمة
            cache.put(event.request, networkResponse.clone());
            return networkResponse;
          });
        });
      })
    );
    return;
  }

  // التعامل مع باقي الطلبات
  event.respondWith(
    caches.match(event.request).then((response) => {
      return response || fetch(event.request);
    })
  );
});
