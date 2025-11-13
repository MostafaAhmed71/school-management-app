import 'package:flutter/material.dart';
import '../services/export_service.dart';
import '../utils/app_theme.dart';

class TemplatePreview extends StatefulWidget {
  const TemplatePreview({super.key});

  @override
  State<TemplatePreview> createState() => _TemplatePreviewState();
}

class _TemplatePreviewState extends State<TemplatePreview> {
  final ExportService _exportService = ExportService.instance;
  Map<String, bool> _templateAvailability = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkTemplateAvailability();
  }

  Future<void> _checkTemplateAvailability() async {
    try {
      final availability = await _exportService.checkTemplateAvailability();
      setState(() {
        _templateAvailability = availability;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(
                Icons.preview,
                color: AppTheme.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'معاينة القوالب',
                style: AppTheme.subHeadingStyle,
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            )
          else ...[
            // Template Cards
            _TemplateCard(
              title: 'قالب الواجبات',
              description: 'قالب لعرض الواجبات اليومية',
              imagePath: 'assets/templates/homework temp.jpeg',
              isAvailable: _templateAvailability['homework_template'] ?? false,
              onPreview: () => _showTemplatePreview('homework'),
            ),
            const SizedBox(height: 16),
            _TemplateCard(
              title: 'قالب الخطة الأسبوعية',
              description: 'قالب لعرض الخطة الأسبوعية',
              imagePath: 'assets/templates/plane temp.jpeg',
              isAvailable:
                  _templateAvailability['weekly_plan_template'] ?? false,
              onPreview: () => _showTemplatePreview('weekly_plan'),
            ),
          ],

          const SizedBox(height: 24),

          // Close Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق'),
            ),
          ),

          // Add bottom padding for safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  void _showTemplatePreview(String templateType) {
    final templateInfo = _exportService.getTemplateInfo(templateType);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(templateInfo['name'] ?? 'معاينة القالب'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: templateInfo['path'] != null
                    ? Image.asset(
                        templateInfo['path'],
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text('خطأ في تحميل القالب'),
                              ],
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Text('القالب غير متوفر'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final bool isAvailable;
  final VoidCallback onPreview;

  const _TemplateCard({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.isAvailable,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Template thumbnail
            Container(
              width: 60,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: isAvailable
                    ? Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),

            // Template info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.subHeadingStyle.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTheme.captionStyle,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        isAvailable ? Icons.check_circle : Icons.error,
                        color: isAvailable
                            ? AppTheme.successColor
                            : AppTheme.errorColor,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isAvailable ? 'متوفر' : 'غير متوفر',
                        style: AppTheme.captionStyle.copyWith(
                          color: isAvailable
                              ? AppTheme.successColor
                              : AppTheme.errorColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Preview button
            if (isAvailable)
              IconButton(
                onPressed: onPreview,
                icon: const Icon(Icons.visibility),
                tooltip: 'معاينة',
              ),
          ],
        ),
      ),
    );
  }
}
