import 'package:flutter/material.dart';
import '../../services/hostinger_upload_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class HostingerSettingsScreen extends StatefulWidget {
  const HostingerSettingsScreen({super.key});

  @override
  State<HostingerSettingsScreen> createState() =>
      _HostingerSettingsScreenState();
}

class _HostingerSettingsScreenState extends State<HostingerSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uploadUrlController = TextEditingController();
  final _baseUrlController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final uploadService = HostingerUploadService.instance;
      final uploadUrl = await uploadService.getUploadUrl();
      final baseUrl = await uploadService.getBaseUrl();

      _uploadUrlController.text = uploadUrl ?? '';
      _baseUrlController.text = baseUrl ?? '';
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل الإعدادات: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uploadService = HostingerUploadService.instance;
      await uploadService.setUploadUrl(_uploadUrlController.text.trim());
      await uploadService.setBaseUrl(_baseUrlController.text.trim());

      if (mounted) {
        Helpers.showSnackBar(context, 'تم حفظ الإعدادات بنجاح');
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في حفظ الإعدادات: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _uploadUrlController.dispose();
    _baseUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات Hostinger'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading && _uploadUrlController.text.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppTheme.primaryColor,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'معلومات الإعداد',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Text(
                              'لإعداد رفع الملفات إلى Hostinger:',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '1. ارفع ملف upload.php إلى مجلد sa داخل public_html',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '   المسار: public_html/sa/upload.php',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '2. أنشئ مجلد uploads في نفس المكان',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '   المسار: public_html/sa/uploads/',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '3. تأكد من أن مجلد uploads قابل للكتابة (chmod 755)',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '4. أدخل رابط الرفع والرابط الأساسي أدناه',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _uploadUrlController,
                      decoration: InputDecoration(
                        labelText: 'رابط الرفع (Upload URL)',
                        hintText: 'https://sa.northelite0.com/upload.php',
                        prefixIcon: const Icon(Icons.upload_file),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'الرجاء إدخال رابط الرفع';
                        }
                        if (!Uri.tryParse(value.trim())!.hasScheme) {
                          return 'الرجاء إدخال رابط صحيح (يبدأ بـ http:// أو https://)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _baseUrlController,
                      decoration: InputDecoration(
                        labelText: 'الرابط الأساسي (Base URL)',
                        hintText: 'https://sa.northelite0.com',
                        prefixIcon: const Icon(Icons.link),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'الرجاء إدخال الرابط الأساسي';
                        }
                        if (!Uri.tryParse(value.trim())!.hasScheme) {
                          return 'الرجاء إدخال رابط صحيح (يبدأ بـ http:// أو https://)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveSettings,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Text(
                                'حفظ الإعدادات',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
