import 'lib/utils/work_days_helper.dart';

void main() {
  print('=== اختبار حساب الأسابيع ===\n');

  final today = DateTime.now();
  print('التاريخ الحالي: ${today.day}/${today.month}/${today.year}');
  print('اليوم: ${_getArabicDayName(today)}');

  final currentWeekNumber = WorkDaysHelper.getWeekNumber(today);
  print('رقم الأسبوع الحالي حسب النظام: $currentWeekNumber');

  final schoolYearStart = WorkDaysHelper.getSchoolYearStart(today);
  print(
      'بداية السنة الدراسية: ${schoolYearStart.day}/${schoolYearStart.month}/${schoolYearStart.year} (${_getArabicDayName(schoolYearStart)})');

  print('\n=== اختبار الأسبوع السادس ===');
  final week6Start = WorkDaysHelper.getWeekStartByNumber(6);
  final week6End = WorkDaysHelper.getWeekEndByNumber(6);
  print('الأسبوع السادس:');
  print(
      'البداية: ${week6Start.day}/${week6Start.month}/${week6Start.year} (${_getArabicDayName(week6Start)})');
  print(
      'النهاية: ${week6End.day}/${week6End.month}/${week6End.year} (${_getArabicDayName(week6End)})');
  print('المتوقع: السبت 20/9/2025 إلى الجمعة 26/9/2025');
  print(
      'صحيح؟ ${week6Start.day == 20 && week6Start.month == 9 && week6End.day == 26 && week6End.month == 9}');

  print('\n=== اختبار الأسبوع السابع ===');
  final week7Start = WorkDaysHelper.getWeekStartByNumber(7);
  final week7End = WorkDaysHelper.getWeekEndByNumber(7);
  print('الأسبوع السابع:');
  print(
      'البداية: ${week7Start.day}/${week7Start.month}/${week7Start.year} (${_getArabicDayName(week7Start)})');
  print(
      'النهاية: ${week7End.day}/${week7End.month}/${week7End.year} (${_getArabicDayName(week7End)})');
  print('المتوقع: السبت 27/9/2025 إلى الجمعة 3/10/2025');

  print('\n=== اختبار أيام العمل للواجبات ===');
  print('أيام العمل في الأسبوع السادس (للواجبات):');
  for (int i = 0; i < 7; i++) {
    final day = week6Start.add(Duration(days: i));
    final isWorkDay = WorkDaysHelper.isWorkDay(day);
    print(
        '${day.day}/${day.month} (${_getArabicDayName(day)}): ${isWorkDay ? "يوم عمل" : "عطلة"}');
  }
}

String _getArabicDayName(DateTime date) {
  const days = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد'
  ];
  return days[date.weekday - 1];
}
