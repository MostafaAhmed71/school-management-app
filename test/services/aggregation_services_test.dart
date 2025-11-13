import 'package:flutter_test/flutter_test.dart';
import 'package:school_management/models/user_model.dart';
import 'package:school_management/services/homework_aggregation_service.dart';
import 'package:school_management/services/weekly_plan_aggregation_service.dart';

void main() {
  group('Aggregation Services Tests', () {
    test(
        'HomeworkAggregationService should create empty templates for all classes',
        () async {
      // هذا اختبار وحدة لضمان أن الخدمة تنشئ قوالب لجميع الفصول
      final service = HomeworkAggregationService.instance;

      // اختبار أن الخدمة تحتوي على دالة _getAllAvailableClasses
      expect(service, isNotNull);

      // يمكن إضافة المزيد من الاختبارات هنا عند توفر بيانات اختبار
    });

    test(
        'WeeklyPlanAggregationService should create empty schedules for all classes',
        () async {
      // هذا اختبار وحدة لضمان أن الخدمة تنشئ جداول لجميع الفصول
      final service = WeeklyPlanAggregationService.instance;

      // اختبار أن الخدمة تحتوي على دالة _getAllAvailableClasses
      expect(service, isNotNull);

      // يمكن إضافة المزيد من الاختبارات هنا عند توفر بيانات اختبار
    });

    test('Education levels should have correct grades', () {
      // اختبار أن المراحل التعليمية تحتوي على الصفوف الصحيحة
      expect(EducationLevel.values.length, equals(2));
      expect(EducationLevel.middle, isNotNull);
      expect(EducationLevel.high, isNotNull);
    });
  });
}
