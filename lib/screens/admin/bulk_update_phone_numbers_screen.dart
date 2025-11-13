import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

/// شاشة تحديث أرقام الجوالات بشكل جماعي
class BulkUpdatePhoneNumbersScreen extends StatefulWidget {
  const BulkUpdatePhoneNumbersScreen({super.key});

  @override
  State<BulkUpdatePhoneNumbersScreen> createState() =>
      _BulkUpdatePhoneNumbersScreenState();
}

class _BulkUpdatePhoneNumbersScreenState
    extends State<BulkUpdatePhoneNumbersScreen> {
  final _formKey = GlobalKey<FormState>();
  List<UserModel> _users = [];
  Map<String, TextEditingController> _phoneControllers = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    // تنظيف الـ controllers
    for (var controller in _phoneControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // جلب جميع المستخدمين وتصفية المعلمين محليًا
      // لتجنب مشاكل نوع البيانات في Firestore
      final snapshot =
          await FirebaseFirestore.instance.collection('users').get();

      // تحويل البيانات وتصفية المعلمين فقط
      final allUsers =
          snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();

      // تصفية المعلمين فقط
      final users =
          allUsers.where((user) => user.role == UserRole.teacher).toList();

      // ترتيب المعلمين حسب الاسم محليًا
      users.sort((a, b) => a.name.compareTo(b.name));

      // إنشاء controller لكل مستخدم
      final controllers = <String, TextEditingController>{};
      for (var user in users) {
        controllers[user.id] = TextEditingController(
          text: user.phoneNumber ?? '',
        );
      }

      setState(() {
        _users = users;
        _phoneControllers = controllers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحميل المعلمين: $e');
      }
    }
  }

  Future<void> _savePhoneNumbers() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final batch = FirebaseFirestore.instance.batch();
      int updatedCount = 0;

      for (var user in _users) {
        final phoneNumber = _phoneControllers[user.id]?.text.trim();

        // تحديث فقط إذا كان هناك تغيير
        if (phoneNumber != null && phoneNumber.isNotEmpty) {
          if (phoneNumber != user.phoneNumber) {
            final docRef =
                FirebaseFirestore.instance.collection('users').doc(user.id);

            batch.update(docRef, {
              'phoneNumber': phoneNumber,
              'updatedAt': Timestamp.now(),
            });

            updatedCount++;
          }
        } else if (user.phoneNumber != null) {
          // حذف رقم الجوال إذا تم مسح الحقل
          final docRef =
              FirebaseFirestore.instance.collection('users').doc(user.id);

          batch.update(docRef, {
            'phoneNumber': null,
            'updatedAt': Timestamp.now(),
          });

          updatedCount++;
        }
      }

      if (updatedCount > 0) {
        await batch.commit();

        if (mounted) {
          Helpers.showSuccessSnackBar(
            context,
            'تم تحديث $updatedCount رقم جوال بنجاح',
          );
          Navigator.of(context).pop();
        }
      } else {
        if (mounted) {
          Helpers.showInfoSnackBar(context, 'لا توجد تغييرات للحفظ');
        }
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في حفظ البيانات: $e');
      }
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تحديث أرقام الجوالات'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(
                  child: Text(
                    'لا يوجد معلمين في النظام',
                    style: AppTheme.bodyStyle,
                  ),
                )
              : Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // معلومات توضيحية
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline,
                                    color: Colors.blue.shade700),
                                const SizedBox(width: 8),
                                Text(
                                  'تعليمات',
                                  style: AppTheme.subHeadingStyle.copyWith(
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '• أدخل رقم الجوال لكل معلم (يجب أن يبدأ بـ 05 ويتكون من 10 أرقام)',
                              style: AppTheme.bodyStyle,
                            ),
                            const Text(
                              '• يمكنك ترك الحقل فارغًا إذا لم يكن لديك رقم الجوال',
                              style: AppTheme.bodyStyle,
                            ),
                            const Text(
                              '• اضغط "حفظ الكل" لحفظ جميع التغييرات دفعة واحدة',
                              style: AppTheme.bodyStyle,
                            ),
                          ],
                        ),
                      ),

                      // قائمة المعلمين
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _users.length,
                          itemBuilder: (context, index) {
                            final user = _users[index];
                            final controller = _phoneControllers[user.id]!;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // اسم المعلم
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor:
                                              AppTheme.primaryColor,
                                          child: Text(
                                            user.name.substring(0, 1),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                user.name,
                                                style: AppTheme.subHeadingStyle,
                                              ),
                                              Text(
                                                user.email,
                                                style: AppTheme.captionStyle,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // حقل رقم الجوال
                                    TextFormField(
                                      controller: controller,
                                      decoration: const InputDecoration(
                                        labelText: 'رقم الجوال',
                                        prefixIcon: Icon(Icons.phone),
                                        border: OutlineInputBorder(),
                                        hintText: '05xxxxxxxx',
                                      ),
                                      keyboardType: TextInputType.phone,
                                      validator: (value) {
                                        if (value != null &&
                                            value.trim().isNotEmpty) {
                                          final phoneRegex =
                                              RegExp(r'^05\d{8}$');
                                          if (!phoneRegex
                                              .hasMatch(value.trim())) {
                                            return 'رقم جوال غير صحيح (05xxxxxxxx)';
                                          }
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // زر الحفظ
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSaving ? null : _savePhoneNumbers,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label:
                                Text(_isSaving ? 'جاري الحفظ...' : 'حفظ الكل'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
