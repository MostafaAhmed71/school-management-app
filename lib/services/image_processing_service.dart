import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import 'web_template_loader.dart';

class ImageProcessingService {
  static ImageProcessingService? _instance;
  static ImageProcessingService get instance =>
      _instance ??= ImageProcessingService._();

  ImageProcessingService._();

  // Create homework template with text overlay
  Future<String> createHomeworkTemplateWithText(
    String templateKey,
    List<HomeworkModel> homeworks,
  ) async {
    try {
      // Load template image
      final Uint8List templateBytes = await WebTemplateLoader.loadTemplateBytes(
        'assets/templates/homework temp.jpeg',
      );

      // Create a widget that overlays text on the template
      final overlayWidget =
          _buildHomeworkOverlay(templateKey, homeworks, templateBytes);

      // For now, save the original template
      // TODO: Implement actual text overlay using image manipulation
      final fileName = 'homework_template_$templateKey';
      final filePath = await _saveImageBytes(templateBytes, fileName);

      return filePath;
    } catch (e) {
      throw Exception('خطأ في إنشاء قالب الواجبات: $e');
    }
  }

  // Create weekly plan template with text overlay
  Future<String> createWeeklyPlanTemplateWithText(WeeklyPlanModel plan) async {
    try {
      // Load template image
      final Uint8List templateBytes = await WebTemplateLoader.loadTemplateBytes(
        'assets/templates/plane temp.jpeg',
      );

      // Create a widget that overlays text on the template
      final overlayWidget = _buildWeeklyPlanOverlay(plan, templateBytes);

      // For now, save the original template
      // TODO: Implement actual text overlay using image manipulation
      final fileName =
          'weekly_plan_${plan.educationLevelArabic}_${plan.grade}${plan.section}_week${plan.weekNumber}';
      final filePath = await _saveImageBytes(templateBytes, fileName);

      return filePath;
    } catch (e) {
      throw Exception('خطأ في إنشاء قالب الخطة الأسبوعية: $e');
    }
  }

  // Build homework overlay widget
  Widget _buildHomeworkOverlay(
    String templateKey,
    List<HomeworkModel> homeworks,
    Uint8List templateBytes,
  ) {
    return Container(
      width: 800,
      height: 1200,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: MemoryImage(templateBytes),
          fit: BoxFit.cover,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header space (adjust based on template)
            const SizedBox(height: 100),

            // Title
            Text(
              'واجبات $templateKey',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 10),

            Text(
              'التاريخ: ${Helpers.formatDate(DateTime.now())}',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 30),

            // Homeworks list
            Expanded(
              child: ListView.builder(
                itemCount: homeworks.length
                    .clamp(0, AppConstants.maxSubjectsPerTemplate),
                itemBuilder: (context, index) {
                  final homework = homeworks[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black54),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${homework.subject}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'الموضوع: ${homework.lessonTopic}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          homework.pageNumber != null
                              ? 'الصفحة: ${homework.pageNumber}'
                              : 'الصفحة: غير محدد',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          homework.homeworkText,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build weekly plan overlay widget
  Widget _buildWeeklyPlanOverlay(
      WeeklyPlanModel plan, Uint8List templateBytes) {
    return Container(
      width: 800,
      height: 1200,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: MemoryImage(templateBytes),
          fit: BoxFit.cover,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header space (adjust based on template)
            const SizedBox(height: 100),

            // Title
            Text(
              'الخطة الأسبوعية - الأسبوع ${plan.weekNumber}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 10),

            Text(
              '${plan.educationLevelArabic} ${plan.grade}${plan.section}',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 30),

            // Weekly plan entries
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black54),
                ),
                child: Column(
                  children: [
                    // Table header
                    Row(
                      children: [
                        Expanded(child: _buildTableHeader('اليوم')),
                        Expanded(child: _buildTableHeader('الحصة')),
                        Expanded(child: _buildTableHeader('المادة')),
                        Expanded(child: _buildTableHeader('الموضوع')),
                      ],
                    ),
                    const Divider(color: Colors.black),

                    // Table rows
                    Expanded(
                      child: ListView.builder(
                        itemCount: plan.entries.length,
                        itemBuilder: (context, index) {
                          final entry = plan.entries[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                    child: _buildTableCell(entry.dayArabic)),
                                Expanded(
                                    child: _buildTableCell('${entry.period}')),
                                Expanded(child: _buildTableCell(entry.subject)),
                                Expanded(
                                    child: _buildTableCell(entry.lessonTopic)),
                              ],
                            ),
                          );
                        },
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

  // Build table header
  Widget _buildTableHeader(String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
          fontFamily: 'Cairo',
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Build table cell
  Widget _buildTableCell(String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black,
          fontFamily: 'Cairo',
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Save image bytes to device
  Future<String> _saveImageBytes(Uint8List imageBytes, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName.jpeg');
    await file.writeAsBytes(imageBytes);
    return file.path;
  }

  // Get template info
  Map<String, dynamic> getTemplateInfo(String templateType) {
    switch (templateType) {
      case 'homework':
        return {
          'path': 'assets/templates/homework temp.jpeg',
          'name': 'قالب الواجبات',
          'description': 'قالب لعرض الواجبات اليومية',
        };
      case 'weekly_plan':
        return {
          'path': 'assets/templates/plane temp.jpeg',
          'name': 'قالب الخطة الأسبوعية',
          'description': 'قالب لعرض الخطة الأسبوعية',
        };
      default:
        return {};
    }
  }

  // Check if template exists
  Future<bool> templateExists(String templateType) async {
    try {
      final info = getTemplateInfo(templateType);
      if (info.isEmpty) return false;

      await rootBundle.load(info['path']);
      return true;
    } catch (e) {
      return false;
    }
  }
}
