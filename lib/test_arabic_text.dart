import 'package:flutter/material.dart';
import 'utils/arabic_text_config.dart';

/// شاشة اختبار لعرض النص العربي
class TestArabicTextScreen extends StatelessWidget {
  const TestArabicTextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختبار النص العربي'),
        backgroundColor: const Color(0xFF124586),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // اختبار النص العادي
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'النص العادي:',
                      style: ArabicTextConfig.titleStyle.copyWith(
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ArabicTextConfig.buildArabicText(
                      'منصة إدارة الواجبات والخطط الأسبوعية',
                      style: ArabicTextConfig.bodyStyle,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // اختبار النص مع خط Cairo مباشرة
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'النص مع خط Cairo:',
                      style: ArabicTextConfig.titleStyle.copyWith(
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'منصة إدارة الواجبات والخطط الأسبوعية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18,
                        color: Colors.black,
                        fontFamilyFallback: ['Arial', 'sans-serif'],
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // اختبار النص بدون خط Cairo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'النص بدون خط Cairo:',
                      style: ArabicTextConfig.titleStyle.copyWith(
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'منصة إدارة الواجبات والخطط الأسبوعية',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // اختبار النص مع خطوط مختلفة
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اختبار الخطوط المختلفة:',
                      style: ArabicTextConfig.titleStyle.copyWith(
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Cairo Regular
                    const Text(
                      'منصة - Cairo Regular',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),

                    const SizedBox(height: 4),

                    // Cairo Bold
                    const Text(
                      'منصة - Cairo Bold',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),

                    const SizedBox(height: 4),

                    // Arial fallback
                    const Text(
                      'منصة - Arial Fallback',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // معلومات الخط
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معلومات الخط:',
                      style: ArabicTextConfig.titleStyle.copyWith(
                        color: Colors.blue[800],
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'الخط المستخدم: Cairo',
                      style: ArabicTextConfig.bodyStyle.copyWith(
                        color: Colors.blue[700],
                      ),
                    ),
                    Text(
                      'الخطوط الاحتياطية: Arial, sans-serif',
                      style: ArabicTextConfig.bodyStyle.copyWith(
                        color: Colors.blue[700],
                      ),
                    ),
                    Text(
                      'اتجاه النص: من اليمين إلى اليسار',
                      style: ArabicTextConfig.bodyStyle.copyWith(
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
