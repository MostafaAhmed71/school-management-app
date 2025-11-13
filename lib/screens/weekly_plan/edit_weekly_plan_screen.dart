import 'package:flutter/material.dart';
import '../../models/weekly_plan_model.dart';
import '../../services/weekly_plan_service.dart';
import '../../utils/helpers.dart';

class EditWeeklyPlanScreen extends StatefulWidget {
  final WeeklyPlanModel plan;

  const EditWeeklyPlanScreen({super.key, required this.plan});

  @override
  State<EditWeeklyPlanScreen> createState() => _EditWeeklyPlanScreenState();
}

class _EditWeeklyPlanScreenState extends State<EditWeeklyPlanScreen> {
  late List<WeeklyPlanEntry> entries;

  @override
  void initState() {
    super.initState();
    entries = List<WeeklyPlanEntry>.from(widget.plan.entries);
  }

  Future<void> _savePlan() async {
    final updatedPlan = widget.plan.copyWith(
      entries: entries,
      updatedAt: DateTime.now(),
    );
    try {
      await WeeklyPlanService.instance.updateWeeklyPlan(updatedPlan);
      if (mounted) {
        Helpers.showSuccessSnackBar(context, 'تم حفظ التعديلات بنجاح');
        Navigator.of(context).pop(updatedPlan);
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackBar(context, 'حدث خطأ أثناء الحفظ: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // إخفاء الكيبورد عند النقر خارج الحقول
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // إضافة هذا الإعداد لحل مشكلة الكيبورد
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text('تعديل الخطة الأسبوعية'),
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _savePlan,
              tooltip: 'حفظ',
            ),
          ],
        ),
        body: SingleChildScrollView(
          // إعدادات محسنة للتعامل مع الكيبورد
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: List.generate(entries.length, (index) {
              final entry = entries[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('اليوم: ${entry.dayArabic}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'حذف الحصة',
                            onPressed: () {
                              setState(() {
                                entries.removeAt(index);
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text('الحصة:'),
                          const SizedBox(width: 8),
                          DropdownButton<int>(
                            value: entry.period,
                            items: List.generate(6, (i) => i + 1)
                                .map((p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(p.toString()),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  entries[index] = entry.copyWith(period: val);
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 16),
                          const Text('المادة:'),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: entry.subject,
                              decoration:
                                  const InputDecoration(hintText: 'اسم المادة'),
                              // إعدادات محسنة للكيبورد
                              scrollPadding: const EdgeInsets.all(20.0),
                              textInputAction: TextInputAction.next,
                              onChanged: (val) => setState(() =>
                                  entries[index] = entry.copyWith(subject: val)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: entry.lessonTopic,
                        decoration: const InputDecoration(labelText: 'موضوع الدرس'),
                        // إعدادات محسنة للكيبورد
                        scrollPadding: const EdgeInsets.all(20.0),
                        textInputAction: TextInputAction.next,
                        onChanged: (val) => setState(() =>
                            entries[index] = entry.copyWith(lessonTopic: val)),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
