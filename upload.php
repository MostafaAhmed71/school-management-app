<?php
/**
 * ملف رفع الملفات لـ Hostinger
 * 
 * ضع هذا الملف في مجلد sa داخل public_html على Hostinger
 * 
 * الاستخدام:
 * 1. ضع هذا الملف في: public_html/sa/upload.php
 * 2. أنشئ مجلد uploads في نفس المكان: public_html/sa/uploads/
 * 3. تأكد من أن مجلد uploads قابل للكتابة (chmod 755)
 * 4. في التطبيق، استخدم الرابط: https://sa.northelite0.com/upload.php
 * 5. الرابط الأساسي: https://sa.northelite0.com
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

// التحقق من أن الطلب POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed']);
    exit;
}

// التحقق من وجود الملف
if (!isset($_FILES['file']) || $_FILES['file']['error'] !== UPLOAD_ERR_OK) {
    http_response_code(400);
    echo json_encode(['error' => 'No file uploaded or upload error']);
    exit;
}

$file = $_FILES['file'];
// استخدام المسار النسبي للمجلد sa
$uploadDir = __DIR__ . '/uploads/';

// إنشاء مجلد uploads إذا لم يكن موجوداً
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

// التحقق من نوع الملف (PNG فقط في هذا المثال)
$allowedTypes = ['image/png', 'image/jpeg', 'image/jpg'];
$fileType = mime_content_type($file['tmp_name']);

if (!in_array($fileType, $allowedTypes)) {
    http_response_code(400);
    echo json_encode(['error' => 'Invalid file type. Only PNG and JPEG allowed.']);
    exit;
}

// التحقق من حجم الملف (10MB كحد أقصى)
$maxSize = 10 * 1024 * 1024; // 10MB
if ($file['size'] > $maxSize) {
    http_response_code(400);
    echo json_encode(['error' => 'File size exceeds 10MB limit']);
    exit;
}

// تنظيف اسم الملف (استخدام الاسم المرسل من التطبيق)
$filename = basename($file['name']);
// تنظيف اسم الملف من الأحرف غير الآمنة فقط (الحفاظ على الأحرف العربية والأرقام)
$filename = preg_replace('/[^a-zA-Z0-9._\x{0600}-\x{06FF}-]/u', '_', $filename);
// إزالة الشرطات السفلية المكررة
$filename = preg_replace('/_+/', '_', $filename);
// إذا كان الاسم فارغاً بعد التنظيف، استخدم timestamp
if (empty(trim($filename))) {
    $filename = 'report_' . time() . '.png';
}

$targetPath = $uploadDir . $filename;

// رفع الملف
if (move_uploaded_file($file['tmp_name'], $targetPath)) {
    // الحصول على الرابط الكامل
    $protocol = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? 'https' : 'http';
    $host = $_SERVER['HTTP_HOST'];
    $baseUrl = $protocol . '://' . $host;
    // استخدام المسار النسبي للمجلد sa
    $fileUrl = $baseUrl . '/uploads/' . $filename;
    
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'url' => $fileUrl,
        'filename' => $filename,
        'message' => 'File uploaded successfully'
    ]);
} else {
    http_response_code(500);
    echo json_encode(['error' => 'Failed to move uploaded file']);
}
?>

