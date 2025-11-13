import '../models/weekly_plan_model.dart';
import '../models/admin_monitoring_model.dart';
import '../models/teacher_schedule_model.dart' as schedule;

/// مساعد حساب أيام العمل
/// يأخذ في الاعتبار أن أيام العمل من الأحد إلى الخميس
/// والعطلة الأسبوعية هي الجمعة والسبت
class WorkDaysHelper {
  /// أيام العمل (الأحد = 7، الاثنين = 1، الثلاثاء = 2، الأربعاء = 3، الخميس = 4)
  static const List<int> workDays = [7, 1, 2, 3, 4]; // الأحد إلى الخميس

  /// أيام العطلة (الجمعة = 5، السبت = 6)
  static const List<int> weekendDays = [5, 6]; // الجمعة والسبت

  /// التحقق من أن اليوم هو يوم عمل
  static bool isWorkDay(DateTime date) {
    return workDays.contains(date.weekday);
  }

  /// التحقق من أن اليوم هو يوم عطلة
  static bool isWeekend(DateTime date) {
    return weekendDays.contains(date.weekday);
  }

  /// الحصول على آخر يوم عمل قبل التاريخ المحدد
  static DateTime getLastWorkDay(DateTime date) {
    DateTime current = date;

    // إذا كان اليوم الحالي يوم عمل، أرجعه
    if (isWorkDay(current)) {
      return current;
    }

    // البحث عن آخر يوم عمل
    while (!isWorkDay(current)) {
      current = current.subtract(const Duration(days: 1));
    }

    return current;
  }

  /// الحصول على أول يوم عمل بعد التاريخ المحدد
  static DateTime getNextWorkDay(DateTime date) {
    DateTime current = date;

    // إذا كان اليوم الحالي يوم عمل، أرجعه
    if (isWorkDay(current)) {
      return current;
    }

    // البحث عن أول يوم عمل
    while (!isWorkDay(current)) {
      current = current.add(const Duration(days: 1));
    }

    return current;
  }

  /// حساب عدد أيام العمل بين تاريخين
  static int getWorkDaysBetween(DateTime startDate, DateTime endDate) {
    if (startDate.isAfter(endDate)) {
      return 0;
    }

    int workDaysCount = 0;
    DateTime current = startDate;

    while (current.isBefore(endDate) || current.isAtSameMomentAs(endDate)) {
      if (isWorkDay(current)) {
        workDaysCount++;
      }
      current = current.add(const Duration(days: 1));
    }

    return workDaysCount;
  }

  /// التحقق من أن المعلم متأخر في الواجبات
  /// يعتبر متأخر إذا لم يضع واجب لأكثر من 3 أيام عمل
  static bool isLateWithHomework(DateTime? lastHomeworkDate) {
    if (lastHomeworkDate == null) {
      return true; // لم يضع أي واجب
    }

    final now = DateTime.now();
    final lastWorkDay = getLastWorkDay(now);

    // حساب عدد أيام العمل منذ آخر واجب
    final workDaysSinceLastHomework =
        getWorkDaysBetween(lastHomeworkDate, lastWorkDay);

    // يعتبر متأخر إذا مر أكثر من 3 أيام عمل
    return workDaysSinceLastHomework > 3;
  }

  /// التحقق من أن المعلم متأخر في الخطط الأسبوعية
  /// يعتبر متأخر إذا لم يضع خطة لأكثر من أسبوع عمل (5 أيام)
  static bool isLateWithWeeklyPlan(DateTime? lastWeeklyPlanDate) {
    if (lastWeeklyPlanDate == null) {
      return true; // لم يضع أي خطة
    }

    final now = DateTime.now();
    final lastWorkDay = getLastWorkDay(now);

    // حساب عدد أيام العمل منذ آخر خطة
    final workDaysSinceLastPlan =
        getWorkDaysBetween(lastWeeklyPlanDate, lastWorkDay);

    // يعتبر متأخر إذا مر أكثر من 5 أيام عمل (أسبوع عمل)
    return workDaysSinceLastPlan > 5;
  }

  /// الحصول على رسالة حالة التأخير للواجبات
  static String getHomeworkDelayMessage(DateTime? lastHomeworkDate) {
    if (lastHomeworkDate == null) {
      return 'لم يضع أي واجب';
    }

    final now = DateTime.now();
    final lastWorkDay = getLastWorkDay(now);
    final workDaysSinceLastHomework =
        getWorkDaysBetween(lastHomeworkDate, lastWorkDay);

    if (workDaysSinceLastHomework == 0) {
      return 'محدث اليوم';
    } else if (workDaysSinceLastHomework == 1) {
      return 'آخر واجب أمس';
    } else if (workDaysSinceLastHomework <= 3) {
      return 'آخر واجب منذ $workDaysSinceLastHomework أيام عمل';
    } else {
      return 'متأخر $workDaysSinceLastHomework أيام عمل';
    }
  }

  /// الحصول على رسالة حالة التأخير للخطط الأسبوعية
  static String getWeeklyPlanDelayMessage(DateTime? lastWeeklyPlanDate) {
    if (lastWeeklyPlanDate == null) {
      return 'لم يضع أي خطة';
    }

    final now = DateTime.now();
    final lastWorkDay = getLastWorkDay(now);
    final workDaysSinceLastPlan =
        getWorkDaysBetween(lastWeeklyPlanDate, lastWorkDay);

    if (workDaysSinceLastPlan == 0) {
      return 'محدث اليوم';
    } else if (workDaysSinceLastPlan <= 2) {
      return 'آخر خطة منذ $workDaysSinceLastPlan أيام عمل';
    } else if (workDaysSinceLastPlan <= 5) {
      return 'آخر خطة منذ $workDaysSinceLastPlan أيام عمل';
    } else {
      final weeks = (workDaysSinceLastPlan / 5).floor();
      final remainingDays = workDaysSinceLastPlan % 5;
      if (weeks == 1 && remainingDays == 0) {
        return 'متأخر أسبوع عمل';
      } else if (remainingDays == 0) {
        return 'متأخر $weeks أسابيع عمل';
      } else {
        return 'متأخر $weeks أسابيع و $remainingDays أيام عمل';
      }
    }
  }

  /// التحقق من أن اليوم الحالي يتطلب واجبات جديدة
  /// (أي أنه يوم عمل وليس عطلة)
  static bool shouldHaveNewHomeworkToday() {
    return isWorkDay(DateTime.now());
  }

  /// التحقق من أن الأسبوع الحالي يتطلب خطة جديدة
  /// (أي أننا في بداية أسبوع عمل جديد)
  static bool shouldHaveNewWeeklyPlanThisWeek() {
    final now = DateTime.now();

    // إذا كان اليوم الأحد (بداية أسبوع العمل)
    if (now.weekday == 7) {
      return true;
    }

    // إذا كان يوم عمل في بداية الأسبوع
    return isWorkDay(now) && now.weekday <= 2; // الأحد والاثنين والثلاثاء
  }

  /// الحصول على تاريخ بداية أسبوع العمل الحالي (الأحد)
  static DateTime getCurrentWorkWeekStart() {
    final now = DateTime.now();
    final daysFromSunday = now.weekday == 7 ? 0 : now.weekday;
    return now.subtract(Duration(days: daysFromSunday));
  }

  /// الحصول على تاريخ نهاية أسبوع العمل الحالي (الخميس)
  static DateTime getCurrentWorkWeekEnd() {
    final workWeekStart = getCurrentWorkWeekStart();
    return workWeekStart
        .add(const Duration(days: 4)); // الأحد + 4 أيام = الخميس
  }

  /// تنسيق اسم اليوم بالعربية
  static String getArabicDayName(DateTime date) {
    const dayNames = {
      1: 'الاثنين',
      2: 'الثلاثاء',
      3: 'الأربعاء',
      4: 'الخميس',
      5: 'الجمعة',
      6: 'السبت',
      7: 'الأحد',
    };

    return dayNames[date.weekday] ?? 'غير معروف';
  }

  /// الحصول على رسالة توضيحية عن أيام العمل
  static String getWorkDaysInfo() {
    return 'أيام العمل: الأحد إلى الخميس\nأيام العطلة: الجمعة والسبت';
  }

  // ==================== المراقبة اليومية ====================

  /// الحصول على بداية يوم العمل الحالي (00:00)
  static DateTime getCurrentWorkDayStart() {
    final now = DateTime.now();
    if (isWorkDay(now)) {
      return DateTime(now.year, now.month, now.day, 0, 0, 0);
    } else {
      // إذا كان اليوم عطلة، أرجع آخر يوم عمل
      final lastWorkDay = getLastWorkDay(now);
      return DateTime(
          lastWorkDay.year, lastWorkDay.month, lastWorkDay.day, 0, 0, 0);
    }
  }

  /// الحصول على نهاية يوم العمل الحالي (23:59)
  static DateTime getCurrentWorkDayEnd() {
    final workDayStart = getCurrentWorkDayStart();
    return DateTime(
        workDayStart.year, workDayStart.month, workDayStart.day, 23, 59, 59);
  }

  /// التحقق من أن الواجب تم وضعه اليوم
  static bool isHomeworkAddedToday(DateTime homeworkDate) {
    final todayStart = getCurrentWorkDayStart();
    final todayEnd = getCurrentWorkDayEnd();
    return homeworkDate.isAfter(todayStart) && homeworkDate.isBefore(todayEnd);
  }

  /// الحصول على جميع الواجبات المضافة اليوم
  static List<T> getItemsAddedToday<T>(
      List<T> items, DateTime Function(T) getDate) {
    final todayStart = getCurrentWorkDayStart();
    final todayEnd = getCurrentWorkDayEnd();

    return items.where((item) {
      final date = getDate(item);
      return date.isAfter(todayStart) && date.isBefore(todayEnd);
    }).toList();
  }

  /// حساب الوقت المتبقي في يوم العمل الحالي
  static Duration getTimeRemainingInWorkDay() {
    final now = DateTime.now();
    if (!isWorkDay(now)) {
      return Duration.zero; // لا يوجد وقت متبقي في العطلة
    }

    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return endOfDay.difference(now);
  }

  /// رسالة الوقت المتبقي في يوم العمل
  static String getTimeRemainingMessage() {
    final remaining = getTimeRemainingInWorkDay();
    if (remaining == Duration.zero) {
      return 'انتهى يوم العمل';
    }

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;

    if (hours > 0) {
      return 'متبقي $hours ساعة و $minutes دقيقة';
    } else {
      return 'متبقي $minutes دقيقة';
    }
  }

  // ==================== المراقبة الأسبوعية ====================

  /// الحصول على بداية الأسبوع الحالي (الجمعة الماضية)
  static DateTime getCurrentWeekStart() {
    final now = DateTime.now();
    int daysFromFriday;

    if (now.weekday == 5) {
      // الجمعة
      daysFromFriday = 0;
    } else if (now.weekday == 6) {
      // السبت
      daysFromFriday = 1;
    } else if (now.weekday == 7) {
      // الأحد
      daysFromFriday = 2;
    } else {
      // الاثنين إلى الخميس
      daysFromFriday = now.weekday + 2;
    }

    final fridayStart = now.subtract(Duration(days: daysFromFriday));
    return DateTime(
        fridayStart.year, fridayStart.month, fridayStart.day, 0, 0, 0);
  }

  /// الحصول على نهاية الأسبوع الحالي (الخميس القادم)
  static DateTime getCurrentWeekEnd() {
    final weekStart = getCurrentWeekStart();
    return weekStart
        .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
  }

  /// التحقق من أن الخطة تم وضعها هذا الأسبوع
  static bool isWeeklyPlanAddedThisWeek(DateTime planDate) {
    final weekStart = getCurrentWeekStart();
    final weekEnd = getCurrentWeekEnd();
    return planDate.isAfter(weekStart) && planDate.isBefore(weekEnd);
  }

  /// الحصول على جميع الخطط المضافة هذا الأسبوع
  static List<T> getItemsAddedThisWeek<T>(
      List<T> items, DateTime Function(T) getDate) {
    final weekStart = getCurrentWeekStart();
    final weekEnd = getCurrentWeekEnd();

    return items.where((item) {
      final date = getDate(item);
      return date.isAfter(weekStart) && date.isBefore(weekEnd);
    }).toList();
  }

  /// حساب الأيام المتبقية في الأسبوع الحالي
  static int getDaysRemainingInWeek() {
    final now = DateTime.now();
    final weekEnd = getCurrentWeekEnd();
    final difference = weekEnd.difference(now).inDays;
    return difference > 0 ? difference : 0;
  }

  /// رسالة الأيام المتبقية في الأسبوع
  static String getDaysRemainingInWeekMessage() {
    final remaining = getDaysRemainingInWeek();
    if (remaining == 0) {
      return 'انتهى الأسبوع';
    } else if (remaining == 1) {
      return 'متبقي يوم واحد';
    } else {
      return 'متبقي $remaining أيام';
    }
  }

  // ==================== وظائف التنسيق ====================

  /// تنسيق الوقت بالعربية (ساعة:دقيقة)
  static String formatTimeArabic(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final period = hour >= 12 ? 'مساءً' : 'صباحاً';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  /// تنسيق التاريخ والوقت بالعربية
  static String formatDateTimeArabic(DateTime dateTime) {
    final dayName = getArabicDayName(dateTime);
    final date = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    final time = formatTimeArabic(dateTime);

    return '$dayName $date - $time';
  }

  /// تنسيق التاريخ فقط بالعربية
  static String formatDateArabic(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  /// الحصول على رسالة حالة المعلم اليومية
  static String getDailyStatusMessage(bool hasHomeworkToday, bool isWorkDay) {
    if (!isWorkDay) {
      return 'يوم عطلة';
    } else if (hasHomeworkToday) {
      return 'وضع واجب اليوم';
    } else {
      return 'لم يضع واجب اليوم';
    }
  }

  /// الحصول على رسالة حالة المعلم الأسبوعية
  static String getWeeklyStatusMessage(bool hasWeeklyPlanThisWeek) {
    if (hasWeeklyPlanThisWeek) {
      return 'وضع خطة هذا الأسبوع';
    } else {
      return 'لم يضع خطة هذا الأسبوع';
    }
  }

  // ==================== وظائف الأسابيع المحددة ====================

  /// الحصول على رقم الأسبوع من التاريخ
  static int getWeekNumber(DateTime date) {
    // حساب رقم الأسبوع من بداية السنة الدراسية الفعلية
    final schoolYearStart = getSchoolYearStart(date);
    final difference = date.difference(schoolYearStart).inDays;
    return (difference / 7).floor() + 1;
  }

  /// الحصول على تاريخ بداية السنة الدراسية الفعلية
  static DateTime getSchoolYearStart(DateTime referenceDate) {
    // بناءً على المعلومات المقدمة:
    // الأسبوع السادس: من السبت 20-9-2025 إلى الجمعة 26-9-2025
    // إذن الأسبوع الأول بدأ في السبت 9-8-2025

    // حساب بداية الأسبوع السادس (السبت 20-9-2025)
    final week6Start = DateTime(2025, 9, 20); // السبت 20-9-2025

    // الأسبوع الأول بدأ قبل 5 أسابيع من الأسبوع السادس
    final schoolYearStart = week6Start.subtract(const Duration(days: 5 * 7));

    return schoolYearStart;
  }

  /// الحصول على تاريخ بداية الأسبوع لرقم أسبوع محدد (يبدأ يوم السبت)
  static DateTime getWeekStartByNumber(int weekNumber, {int? year}) {
    final referenceDate = DateTime.now();
    final schoolYearStart = getSchoolYearStart(referenceDate);

    // الأسابيع تبدأ يوم السبت، لذا نحتاج للعثور على أول سبت
    // السبت = weekday 6
    int daysToFirstSaturday = 0;
    if (schoolYearStart.weekday != 6) {
      daysToFirstSaturday = (6 - schoolYearStart.weekday + 7) % 7;
    }

    final firstSaturday =
        schoolYearStart.add(Duration(days: daysToFirstSaturday));

    // حساب بداية الأسبوع المطلوب (السبت)
    return firstSaturday.add(Duration(days: (weekNumber - 1) * 7));
  }

  /// الحصول على تاريخ نهاية الأسبوع لرقم أسبوع محدد (ينتهي يوم الجمعة)
  static DateTime getWeekEndByNumber(int weekNumber, {int? year}) {
    final weekStart = getWeekStartByNumber(weekNumber, year: year);
    // الأسبوع يبدأ السبت وينتهي الجمعة (6 أيام)
    return weekStart.add(
        const Duration(days: 6, hours: 23, minutes: 59, seconds: 59)); // الجمعة
  }

  /// التحقق من وضع خطة أسبوعية في أسبوع محدد
  static bool isWeeklyPlanAddedInWeek(
      List<WeeklyPlanModel> plans, int weekNumber) {
    final weekStart = getWeekStartByNumber(weekNumber);
    final weekEnd = getWeekEndByNumber(weekNumber);

    return plans.any((plan) =>
        plan.createdAt
            .isAfter(weekStart.subtract(const Duration(seconds: 1))) &&
        plan.createdAt.isBefore(weekEnd.add(const Duration(seconds: 1))));
  }

  /// التحقق من اكتمال الخطة الأسبوعية بناءً على جدولة المعلم
  static bool isWeeklyPlanComplete(WeeklyPlanModel plan,
      {List<schedule.TeacherScheduleModel>? teacherSchedules}) {
    if (teacherSchedules == null || teacherSchedules.isEmpty) {
      // الطريقة القديمة - فحص عام
      return _isWeeklyPlanCompleteGeneral(plan);
    }

    // الطريقة الجديدة - فحص بناءً على جدولة المعلم
    return _isWeeklyPlanCompleteBySchedule(plan, teacherSchedules);
  }

  /// الفحص العام للخطة الأسبوعية (الطريقة القديمة)
  static bool _isWeeklyPlanCompleteGeneral(WeeklyPlanModel plan) {
    final workDays = [
      WeekDay.sunday,
      WeekDay.monday,
      WeekDay.tuesday,
      WeekDay.wednesday,
      WeekDay.thursday
    ];

    const expectedPeriodsPerDay = 6;

    for (final day in workDays) {
      final dayEntries =
          plan.entries.where((entry) => entry.day == day).toList();

      if (dayEntries.length < expectedPeriodsPerDay) {
        return false;
      }

      for (final entry in dayEntries) {
        if (entry.subject.trim().isEmpty || entry.lessonTopic.trim().isEmpty) {
          return false;
        }
      }
    }

    return true;
  }

  /// الفحص الذكي للخطة الأسبوعية بناءً على جدولة المعلم
  static bool _isWeeklyPlanCompleteBySchedule(WeeklyPlanModel plan,
      List<schedule.TeacherScheduleModel> teacherSchedules) {
    final requiredPeriods = getRequiredPeriodsFromSchedule(
        teacherSchedules, plan.grade, plan.section);

    for (final requiredPeriod in requiredPeriods) {
      final convertedDay =
          _convertScheduleWeekDayToPlanWeekDay(requiredPeriod.day);
      final planEntry = plan.entries
          .where((entry) =>
              entry.day == convertedDay &&
              entry.period == requiredPeriod.period)
          .firstOrNull;

      if (planEntry == null ||
          planEntry.subject.trim().isEmpty ||
          planEntry.lessonTopic.trim().isEmpty) {
        return false;
      }
    }

    return true;
  }

  /// استخراج الحصص المطلوبة من جدولة المعلم
  static List<schedule.SchedulePeriod> getRequiredPeriodsFromSchedule(
      List<schedule.TeacherScheduleModel> teacherSchedules,
      int planGrade,
      String planSection) {
    final requiredPeriods = <schedule.SchedulePeriod>[];

    for (final teacherSchedule in teacherSchedules) {
      // التحقق من تطابق الصف والفصل
      if (teacherSchedule.grade == planGrade &&
          teacherSchedule.section == planSection) {
        // إضافة جميع الحصص غير الفارغة من هذا الجدول
        for (final period in teacherSchedule.periods) {
          if (!period.isEmpty && period.subject.trim().isNotEmpty) {
            requiredPeriods.add(period);
          }
        }
      }
    }

    return requiredPeriods;
  }

  /// الحصول على الحصص المفقودة في الخطة الأسبوعية
  static List<String> getMissingLessonsInWeeklyPlan(WeeklyPlanModel plan,
      {List<schedule.TeacherScheduleModel>? teacherSchedules}) {
    if (teacherSchedules == null || teacherSchedules.isEmpty) {
      // الطريقة القديمة - فحص عام
      return _getMissingLessonsGeneral(plan);
    }

    // الطريقة الجديدة - فحص بناءً على جدولة المعلم
    return _getMissingLessonsBySchedule(plan, teacherSchedules);
  }

  /// تحويل WeekDay من teacher_schedule إلى weekly_plan
  static WeekDay _convertScheduleWeekDayToPlanWeekDay(
      schedule.WeekDay scheduleDay) {
    switch (scheduleDay) {
      case schedule.WeekDay.sunday:
        return WeekDay.sunday;
      case schedule.WeekDay.monday:
        return WeekDay.monday;
      case schedule.WeekDay.tuesday:
        return WeekDay.tuesday;
      case schedule.WeekDay.wednesday:
        return WeekDay.wednesday;
      case schedule.WeekDay.thursday:
        return WeekDay.thursday;
    }
  }

  /// تحويل WeekDay من weekly_plan إلى teacher_schedule
  static schedule.WeekDay _convertPlanWeekDayToScheduleWeekDay(
      WeekDay planDay) {
    switch (planDay) {
      case WeekDay.sunday:
        return schedule.WeekDay.sunday;
      case WeekDay.monday:
        return schedule.WeekDay.monday;
      case WeekDay.tuesday:
        return schedule.WeekDay.tuesday;
      case WeekDay.wednesday:
        return schedule.WeekDay.wednesday;
      case WeekDay.thursday:
        return schedule.WeekDay.thursday;
    }
  }

  /// الحصول على الحصص المفقودة - الطريقة العامة
  static List<String> _getMissingLessonsGeneral(WeeklyPlanModel plan) {
    final missingLessons = <String>[];

    final workDays = [
      WeekDay.sunday,
      WeekDay.monday,
      WeekDay.tuesday,
      WeekDay.wednesday,
      WeekDay.thursday
    ];

    const expectedPeriodsPerDay = 6;

    for (final day in workDays) {
      final dayEntries =
          plan.entries.where((entry) => entry.day == day).toList();
      final dayName = _getWeekDayArabicName(day);

      for (int period = 1; period <= expectedPeriodsPerDay; period++) {
        final periodEntry =
            dayEntries.where((entry) => entry.period == period).firstOrNull;

        if (periodEntry == null) {
          missingLessons.add('$dayName - الحصة $period: غير موجودة');
        } else if (periodEntry.subject.trim().isEmpty) {
          missingLessons.add('$dayName - الحصة $period: المادة فارغة');
        } else if (periodEntry.lessonTopic.trim().isEmpty) {
          missingLessons.add('$dayName - الحصة $period: موضوع الدرس فارغ');
        }
      }
    }

    return missingLessons;
  }

  /// الحصول على الحصص المفقودة - بناءً على جدولة المعلم
  static List<String> _getMissingLessonsBySchedule(WeeklyPlanModel plan,
      List<schedule.TeacherScheduleModel> teacherSchedules) {
    final missingLessons = <String>[];
    final requiredPeriods = getRequiredPeriodsFromSchedule(
        teacherSchedules, plan.grade, plan.section);

    for (final requiredPeriod in requiredPeriods) {
      final convertedDay =
          _convertScheduleWeekDayToPlanWeekDay(requiredPeriod.day);
      final dayName = _getWeekDayArabicName(convertedDay);
      final planEntry = plan.entries
          .where((entry) =>
              entry.day == convertedDay &&
              entry.period == requiredPeriod.period)
          .firstOrNull;

      if (planEntry == null) {
        missingLessons.add(
            '$dayName - الحصة ${requiredPeriod.period}: ${requiredPeriod.subject} - غير موجودة');
      } else if (planEntry.subject.trim().isEmpty) {
        missingLessons.add(
            '$dayName - الحصة ${requiredPeriod.period}: المادة فارغة (مطلوب: ${requiredPeriod.subject})');
      } else if (planEntry.lessonTopic.trim().isEmpty) {
        missingLessons.add(
            '$dayName - الحصة ${requiredPeriod.period}: ${planEntry.subject} - موضوع الدرس فارغ');
      }
    }

    return missingLessons;
  }

  /// الحصول على اسم اليوم بالعربية
  static String _getWeekDayArabicName(WeekDay day) {
    switch (day) {
      case WeekDay.sunday:
        return 'الأحد';
      case WeekDay.monday:
        return 'الاثنين';
      case WeekDay.tuesday:
        return 'الثلاثاء';
      case WeekDay.wednesday:
        return 'الأربعاء';
      case WeekDay.thursday:
        return 'الخميس';
    }
  }

  /// الحصول على آخر وقت لوضع خطة في أسبوع محدد
  static DateTime? getLastWeeklyPlanTimeInWeek(
      List<WeeklyPlanModel> plans, int weekNumber) {
    final weekStart = getWeekStartByNumber(weekNumber);
    final weekEnd = getWeekEndByNumber(weekNumber);

    final weekPlans = plans
        .where((plan) =>
            plan.createdAt
                .isAfter(weekStart.subtract(const Duration(seconds: 1))) &&
            plan.createdAt.isBefore(weekEnd.add(const Duration(seconds: 1))))
        .toList();

    if (weekPlans.isEmpty) return null;

    weekPlans.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return weekPlans.first.createdAt;
  }

  /// الحصول على حالة المعلم الأسبوعية لأسبوع محدد
  static WeeklyStatus getWeeklyStatusForWeek(
      List<WeeklyPlanModel> plans, int weekNumber) {
    final now = DateTime.now();
    final currentWeekNumber = getWeekNumber(now);
    final weekEnd = getWeekEndByNumber(weekNumber);

    final hasPlans = isWeeklyPlanAddedInWeek(plans, weekNumber);

    if (hasPlans) {
      return WeeklyStatus.completed;
    } else if (weekNumber < currentWeekNumber || now.isAfter(weekEnd)) {
      return WeeklyStatus.missed;
    } else {
      return WeeklyStatus.pending;
    }
  }

  /// الحصول على رسالة حالة المعلم لأسبوع محدد
  static String getWeeklyStatusMessageForWeek(
      List<WeeklyPlanModel> plans, int weekNumber) {
    final status = getWeeklyStatusForWeek(plans, weekNumber);
    final weekEnd = getWeekEndByNumber(weekNumber);

    switch (status) {
      case WeeklyStatus.completed:
        final lastTime = getLastWeeklyPlanTimeInWeek(plans, weekNumber);
        return 'أكمل - آخر خطة: ${lastTime != null ? formatDateTimeArabic(lastTime) : 'غير محدد'}';
      case WeeklyStatus.pending:
        return 'متبقي - حتى ${formatDateArabic(weekEnd)}';
      case WeeklyStatus.missed:
        return 'فاته الوقت - انتهى في ${formatDateArabic(weekEnd)}';
    }
  }

  /// الحصول على قائمة الأسابيع المتاحة للاختيار
  static List<int> getAvailableWeeks() {
    final now = DateTime.now();
    final currentWeek = getWeekNumber(now);

    // عرض آخر 8 أسابيع والأسبوع الحالي والأسبوعين القادمين
    final startWeek = currentWeek - 8;
    final endWeek = currentWeek + 2;

    return List.generate(endWeek - startWeek + 1, (index) => startWeek + index)
        .where((week) => week > 0)
        .toList();
  }

  /// تنسيق عرض الأسبوع
  static String formatWeekDisplay(int weekNumber) {
    final weekStart = getWeekStartByNumber(weekNumber);
    final weekEnd = getWeekEndByNumber(weekNumber);
    final now = DateTime.now();
    final currentWeek = getWeekNumber(now);

    String weekLabel;
    if (weekNumber == currentWeek) {
      weekLabel = 'الأسبوع الحالي';
    } else if (weekNumber == currentWeek - 1) {
      weekLabel = 'الأسبوع الماضي';
    } else if (weekNumber == currentWeek + 1) {
      weekLabel = 'الأسبوع القادم';
    } else {
      weekLabel = 'الأسبوع $weekNumber';
    }

    return '$weekLabel (${formatDateArabic(weekStart)} - ${formatDateArabic(weekEnd)})';
  }
}
