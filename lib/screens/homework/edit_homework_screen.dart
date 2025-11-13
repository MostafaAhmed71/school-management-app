import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/homework_model.dart';
import '../../providers/homework_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class EditHomeworkScreen extends StatefulWidget {
  final HomeworkModel homework;

  const EditHomeworkScreen({
    super.key,
    required this.homework,
  });

  @override
  State<EditHomeworkScreen> createState() => _EditHomeworkScreenState();
}

class _EditHomeworkScreenState extends State<EditHomeworkScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _lessonTopicController;
  late TextEditingController _pageNumberController;
  late TextEditingController _homeworkTextController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _lessonTopicController =
        TextEditingController(text: widget.homework.lessonTopic);
    _pageNumberController = TextEditingController(
        text: widget.homework.pageNumber?.toString() ?? '');
    _homeworkTextController =
        TextEditingController(text: widget.homework.homeworkText);
  }

  @override
  void dispose() {
    _lessonTopicController.dispose();
    _pageNumberController.dispose();
    _homeworkTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل الواجب'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'معلومات الواجب',
                        style: AppTheme.subHeadingStyle,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.school, size: 16),
                          const SizedBox(width: 8),
                          Text(
                              '${Helpers.getGradeArabic(widget.homework.grade, widget.homework.educationLevel)} ${widget.homework.sectionsText}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.book, size: 16),
                          const SizedBox(width: 8),
                          Text(widget.homework.subject),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 8),
                          Text(Helpers.formatDate(widget.homework.date)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Lesson Topic
              const Text(
                'موضوع الدرس',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lessonTopicController,
                decoration: const InputDecoration(
                  hintText: 'أدخل موضوع الدرس',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال موضوع الدرس';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Page Number (Optional)
              const Text(
                'رقم الصفحة (اختياري)',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _pageNumberController,
                decoration: const InputDecoration(
                  hintText: 'أدخل رقم الصفحة (إذا كان متوفراً)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: Helpers.validatePageNumber,
              ),
              const SizedBox(height: 16),

              // Homework Text
              const Text(
                'نص الواجب',
                style: AppTheme.subHeadingStyle,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _homeworkTextController,
                decoration: const InputDecoration(
                  hintText: 'أدخل تفاصيل الواجب',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال نص الواجب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateHomework,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('حفظ التعديلات'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateHomework() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final homeworkProvider =
          Provider.of<HomeworkProvider>(context, listen: false);

      final updatedHomework = widget.homework.copyWith(
        lessonTopic: _lessonTopicController.text.trim(),
        pageNumber: _pageNumberController.text.trim().isEmpty
            ? null
            : int.tryParse(_pageNumberController.text.trim()),
        homeworkText: _homeworkTextController.text.trim(),
      );

      await homeworkProvider.updateHomework(updatedHomework);

      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم تحديث الواجب بنجاح');
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'خطأ في تحديث الواجب: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
