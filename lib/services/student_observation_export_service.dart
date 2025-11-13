// Re-export the web implementation of the export service
export 'student_observation_export_service_impl.dart';

import 'package:url_launcher/url_launcher.dart';

/// فتح الواتساب لإرسال التقرير
Future<void> openWhatsApp(String phoneNumber, String message) async {
  try {
    // تنسيق الرقم (إزالة 0 وإضافة كود الدولة)
    String formattedNumber = phoneNumber.startsWith('0')
        ? '966${phoneNumber.substring(1)}'
        : phoneNumber;

    // إزالة أي أحرف غير رقمية
    formattedNumber = formattedNumber.replaceAll(RegExp(r'[^0-9]'), '');

    final String encodedMessage = Uri.encodeComponent(message);
    final String url = 'https://wa.me/$formattedNumber?text=$encodedMessage';

    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // فتح التطبيق بدلاً من المتصفح
      );
    } else {
      throw 'لا يمكن فتح الواتساب';
    }
  } catch (e) {
    throw 'خطأ في فتح الواتساب: $e';
  }
}
