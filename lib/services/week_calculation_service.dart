import 'package:flutter/foundation.dart';

/// خدمة حساب الأسابيع الدراسية
class WeekCalculationService {
  static WeekCalculationService? _instance;
  static WeekCalculationService get instance =>
      _instance ??= WeekCalculationService._();

  WeekCalculationService._();

  // تاريخ بداية السنة الدراسية (يمكن تخصيصه)
  static DateTime _academicYearStart = DateTime(2025, 8, 24); // 24 أغسطس 2025

  /// تحديد تاريخ بداية السنة الدراسية
  static void setAcademicYearStart(DateTime startDate) {
    _academicYearStart = startDate;
  }

  /// الحصول على تاريخ بداية السنة الدراسية
  static DateTime get academicYearStart => _academicYearStart;

  /// حساب رقم الأسبوع الحالي بناءً على التاريخ والوقت
  /// مع تطبيق قاعدة بداية الأسبوع الجديد: السبت 5:00 مساءً
  int getCurrentWeekNumber([DateTime? customDate]) {
    final now = customDate ?? DateTime.now();

    // حساب عدد الأيام منذ بداية السنة الدراسية
    final daysSinceStart = now.difference(_academicYearStart).inDays;

    // حساب رقم الأسبوع الأساسي
    int weekNumber = (daysSinceStart / 7).floor() + 1;

    // التحقق من توقيت بداية الأسبوع الجديد (السبت 5:00 مساءً)
    if (_isNewWeekStarted(now)) {
      weekNumber += 1; // الانتقال للأسبوع التالي
    }

    // التأكد من أن رقم الأسبوع لا يقل عن 1 ولا يزيد عن 16
    if (weekNumber < 1) return 1;
    if (weekNumber > 16) return 16;

    return weekNumber;
  }

  /// التحقق من بداية الأسبوع الجديد (السبت 5:00 مساءً)
  bool _isNewWeekStarted(DateTime dateTime) {
    // السبت = 6 في Dart (الأحد = 7)
    if (dateTime.weekday == DateTime.saturday) {
      // إذا كان السبت والوقت بعد أو يساوي 5:00 مساءً (17:00)
      if (dateTime.hour >= 17) {
        return true;
      }
    }
    // إذا كان الأحد أو أي يوم بعد السبت
    else if (dateTime.weekday == DateTime.sunday) {
      return true;
    }

    return false;
  }

  /// التحقق من انتهاء الأسبوع الحالي (السبت 5:00 مساءً)
  /// هذه الدالة للتوافق مع الكود القديم
  bool _hasWeekEnded(DateTime dateTime) {
    return _isNewWeekStarted(dateTime);
  }

  /// الحصول على رقم الأسبوع المسموح للإدخال
  int getAllowedWeekForInput([DateTime? customDate]) {
    return getCurrentWeekNumber(customDate);
  }

  /// التحقق من إمكانية إدخال خطة لأسبوع معين
  bool canCreatePlanForWeek(int weekNumber, [DateTime? customDate]) {
    final allowedWeek = getAllowedWeekForInput(customDate);

    // يمكن إنشاء خطط للأسبوع الحالي والأسابيع القادمة فقط
    return weekNumber >= allowedWeek;
  }

  /// التحقق من إمكانية تعديل خطة لأسبوع معين
  bool canEditPlanForWeek(int weekNumber, [DateTime? customDate]) {
    // نفس قواعد الإنشاء - لا يمكن تعديل الأسابيع المنتهية
    return canCreatePlanForWeek(weekNumber, customDate);
  }

  /// الحصول على قائمة الأسابيع المتاحة للإدخال
  /// يعرض فقط الأسبوع الحالي والأسابيع المستقبلية
  List<int> getAvailableWeeksForInput(
      [DateTime? customDate, int maxWeeks = 20]) {
    final startWeek = getAllowedWeekForInput(customDate);
    final availableWeeks = <int>[];

    // إضافة الأسابيع المتاحة بدءاً من الأسبوع الحالي
    for (int i = 0; i < maxWeeks; i++) {
      final weekNumber = startWeek + i;
      // التأكد من عدم تجاوز الحد الأقصى للأسابيع الدراسية
      if (weekNumber <= 16) {
        availableWeeks.add(weekNumber);
      } else {
        break;
      }
    }

    return availableWeeks;
  }

  /// الحصول على تاريخ بداية أسبوع معين
  DateTime getWeekStartDate(int weekNumber) {
    // حساب عدد الأيام من بداية السنة الدراسية
    final daysToAdd = (weekNumber - 1) * 7;
    return _academicYearStart.add(Duration(days: daysToAdd));
  }

  /// الحصول على تاريخ نهاية أسبوع معين (السبت 5:00 مساءً)
  DateTime getWeekEndDate(int weekNumber) {
    final startDate = getWeekStartDate(weekNumber);

    // البحث عن السبت التالي
    int daysUntilSaturday = (DateTime.saturday - startDate.weekday) % 7;
    if (daysUntilSaturday == 0 && startDate.weekday != DateTime.saturday) {
      daysUntilSaturday = 7;
    }

    final saturdayDate = startDate.add(Duration(days: daysUntilSaturday));

    // تحديد الوقت إلى 5:00 مساءً
    return DateTime(
      saturdayDate.year,
      saturdayDate.month,
      saturdayDate.day,
      17, // 5:00 مساءً
      0,
      0,
    );
  }

  /// الحصول على معلومات مفصلة عن أسبوع معين
  WeekInfo getWeekInfo(int weekNumber, [DateTime? currentDate]) {
    final now = currentDate ?? DateTime.now();
    final startDate = getWeekStartDate(weekNumber);
    final endDate = getWeekEndDate(weekNumber);
    final currentWeek = getCurrentWeekNumber(now);

    WeekStatus status;
    if (weekNumber < currentWeek) {
      status = WeekStatus.ended;
    } else if (weekNumber == currentWeek) {
      status = WeekStatus.current;
    } else {
      status = WeekStatus.upcoming;
    }

    return WeekInfo(
      weekNumber: weekNumber,
      startDate: startDate,
      endDate: endDate,
      status: status,
      canEdit: canEditPlanForWeek(weekNumber, now),
      canCreate: canCreatePlanForWeek(weekNumber, now),
    );
  }

  /// الحصول على رسالة خطأ عند محاولة إدخال أسبوع غير مسموح
  String getErrorMessageForWeek(int weekNumber, [DateTime? currentDate]) {
    final currentWeek = getCurrentWeekNumber(currentDate);

    if (weekNumber < 1) {
      return 'رقم الأسبوع يجب أن يكون أكبر من صفر';
    }

    if (weekNumber > 16) {
      return 'رقم الأسبوع لا يمكن أن يتجاوز 16 أسبوع';
    }

    if (weekNumber < currentWeek) {
      final weekInfo = getWeekInfo(weekNumber, currentDate);
      return 'لا يمكن إنشاء أو تعديل خطة للأسبوع $weekNumber لأنه انتهى في ${_formatDate(weekInfo.endDate)}.\n'
          'الأسبوع الحالي المتاح هو: $currentWeek';
    }

    return 'رقم الأسبوع غير صحيح';
  }

  /// تنسيق التاريخ للعرض
  String _formatDate(DateTime date) {
    final weekdays = [
      '',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد'
    ];
    final months = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];

    return '${weekdays[date.weekday]} ${date.day} ${months[date.month]} ${date.year} الساعة ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// الحصول على نص وصفي للأسبوع
  String getWeekDisplayText(int weekNumber, [DateTime? currentDate]) {
    final weekInfo = getWeekInfo(weekNumber, currentDate);

    switch (weekInfo.status) {
      case WeekStatus.ended:
        return 'الأسبوع $weekNumber (منتهي)';
      case WeekStatus.current:
        return 'الأسبوع $weekNumber (الحالي)';
      case WeekStatus.upcoming:
        return 'الأسبوع $weekNumber (قادم)';
    }
  }

  /// طباعة معلومات تشخيصية (للتطوير فقط)
  void debugPrintWeekInfo([DateTime? customDate]) {
    if (kDebugMode) {
      // تم إزالة عبارات print لتحسين الأداء
      // يمكن إعادة تفعيلها عند الحاجة للتشخيص
    }
  }
}

/// معلومات الأسبوع
class WeekInfo {
  final int weekNumber;
  final DateTime startDate;
  final DateTime endDate;
  final WeekStatus status;
  final bool canEdit;
  final bool canCreate;

  WeekInfo({
    required this.weekNumber,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.canEdit,
    required this.canCreate,
  });

  @override
  String toString() {
    return 'WeekInfo(weekNumber: $weekNumber, status: $status, canEdit: $canEdit, canCreate: $canCreate)';
  }
}

/// حالة الأسبوع
enum WeekStatus {
  ended, // انتهى
  current, // حالي
  upcoming, // قادم
}
