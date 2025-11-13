import '../services/week_calculation_service.dart';

/// مساعد التحقق من صحة الأسابيع
class WeekValidationHelper {
  static final WeekCalculationService _weekService =
      WeekCalculationService.instance;

  /// التحقق من صحة رقم الأسبوع للإنشاء
  static ValidationResult validateWeekForCreation(int weekNumber,
      [DateTime? currentDate]) {
    try {
      // التحقق من أن رقم الأسبوع صحيح
      if (weekNumber < 1) {
        return ValidationResult(
          isValid: false,
          errorMessage: 'رقم الأسبوع يجب أن يكون أكبر من صفر',
        );
      }

      // التحقق من إمكانية الإنشاء
      if (!_weekService.canCreatePlanForWeek(weekNumber, currentDate)) {
        return ValidationResult(
          isValid: false,
          errorMessage:
              _weekService.getErrorMessageForWeek(weekNumber, currentDate),
        );
      }

      return ValidationResult(
        isValid: true,
        errorMessage: null,
      );
    } catch (e) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'خطأ في التحقق من صحة الأسبوع: $e',
      );
    }
  }

  /// التحقق من صحة رقم الأسبوع للتعديل
  static ValidationResult validateWeekForEditing(int weekNumber,
      [DateTime? currentDate]) {
    try {
      // التحقق من أن رقم الأسبوع صحيح
      if (weekNumber < 1) {
        return ValidationResult(
          isValid: false,
          errorMessage: 'رقم الأسبوع يجب أن يكون أكبر من صفر',
        );
      }

      // التحقق من إمكانية التعديل
      if (!_weekService.canEditPlanForWeek(weekNumber, currentDate)) {
        return ValidationResult(
          isValid: false,
          errorMessage:
              _weekService.getErrorMessageForWeek(weekNumber, currentDate),
        );
      }

      return ValidationResult(
        isValid: true,
        errorMessage: null,
      );
    } catch (e) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'خطأ في التحقق من صحة الأسبوع: $e',
      );
    }
  }

  /// الحصول على رقم الأسبوع الافتراضي للإدخال
  static int getDefaultWeekNumber([DateTime? currentDate]) {
    return _weekService.getAllowedWeekForInput(currentDate);
  }

  /// الحصول على قائمة الأسابيع المتاحة مع معلوماتها
  static List<WeekOption> getAvailableWeekOptions(
      [DateTime? currentDate, int maxWeeks = 15]) {
    final availableWeeks =
        _weekService.getAvailableWeeksForInput(currentDate, maxWeeks);
    final options = <WeekOption>[];
    final defaultWeek = getDefaultWeekNumber(currentDate);

    for (final weekNumber in availableWeeks) {
      final weekInfo = _weekService.getWeekInfo(weekNumber, currentDate);

      // تحسين النص المعروض
      String displayText =
          _weekService.getWeekDisplayText(weekNumber, currentDate);
      if (weekNumber == defaultWeek) {
        displayText += ' (موصى به)';
      }

      options.add(WeekOption(
        weekNumber: weekNumber,
        displayText: displayText,
        weekInfo: weekInfo,
        isRecommended: weekNumber == defaultWeek,
      ));
    }

    return options;
  }

  /// التحقق من تعارض الأسابيع
  static bool hasWeekConflict(int weekNumber1, int weekNumber2) {
    return weekNumber1 == weekNumber2;
  }

  /// الحصول على رسالة تحذيرية للأسبوع
  static String? getWeekWarningMessage(int weekNumber,
      [DateTime? currentDate]) {
    final weekInfo = _weekService.getWeekInfo(weekNumber, currentDate);

    switch (weekInfo.status) {
      case WeekStatus.ended:
        return 'تحذير: هذا الأسبوع قد انتهى ولا يمكن تعديله';
      case WeekStatus.current:
        final endDate = weekInfo.endDate;
        final now = currentDate ?? DateTime.now();
        final hoursLeft = endDate.difference(now).inHours;

        if (hoursLeft < 24) {
          return 'تحذير: يتبقى أقل من 24 ساعة على انتهاء هذا الأسبوع';
        } else if (hoursLeft < 48) {
          return 'تحذير: يتبقى أقل من 48 ساعة على انتهاء هذا الأسبوع';
        }
        break;
      case WeekStatus.upcoming:
        // لا توجد تحذيرات للأسابيع القادمة
        break;
    }

    return null;
  }

  /// التحقق من إمكانية حذف خطة أسبوع معين
  static ValidationResult validateWeekForDeletion(int weekNumber,
      [DateTime? currentDate]) {
    try {
      final weekInfo = _weekService.getWeekInfo(weekNumber, currentDate);

      // يمكن حذف الخطط للأسابيع الحالية والقادمة فقط
      if (weekInfo.status == WeekStatus.ended) {
        return ValidationResult(
          isValid: false,
          errorMessage: 'لا يمكن حذف خطة أسبوع منتهي',
        );
      }

      return ValidationResult(
        isValid: true,
        errorMessage: null,
      );
    } catch (e) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'خطأ في التحقق من إمكانية الحذف: $e',
      );
    }
  }

  /// الحصول على معلومات مفصلة عن حالة الأسبوع
  static WeekStatusInfo getWeekStatusInfo(int weekNumber,
      [DateTime? currentDate]) {
    final weekInfo = _weekService.getWeekInfo(weekNumber, currentDate);
    final warningMessage = getWeekWarningMessage(weekNumber, currentDate);

    return WeekStatusInfo(
      weekInfo: weekInfo,
      warningMessage: warningMessage,
      canCreate: weekInfo.canCreate,
      canEdit: weekInfo.canEdit,
      canDelete: validateWeekForDeletion(weekNumber, currentDate).isValid,
    );
  }

  /// تنسيق رسالة خطأ مخصصة
  static String formatCustomErrorMessage({
    required int attemptedWeek,
    required int currentWeek,
    DateTime? currentDate,
  }) {
    if (attemptedWeek < currentWeek) {
      final weekInfo = _weekService.getWeekInfo(attemptedWeek, currentDate);
      return 'الأسبوع $attemptedWeek انتهى في ${_formatDateTime(weekInfo.endDate)}.\n'
          'الأسبوع الحالي المتاح للإدخال هو: $currentWeek';
    } else {
      return 'رقم الأسبوع $attemptedWeek غير صحيح';
    }
  }

  /// تنسيق التاريخ والوقت
  static String _formatDateTime(DateTime dateTime) {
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

    return '${weekdays[dateTime.weekday]} ${dateTime.day} ${months[dateTime.month]} ${dateTime.year} '
        'الساعة ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

/// نتيجة التحقق من الصحة
class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  ValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  @override
  String toString() {
    return 'ValidationResult(isValid: $isValid, errorMessage: $errorMessage)';
  }
}

/// خيار الأسبوع للعرض في القائمة
class WeekOption {
  final int weekNumber;
  final String displayText;
  final WeekInfo weekInfo;
  final bool isRecommended;

  WeekOption({
    required this.weekNumber,
    required this.displayText,
    required this.weekInfo,
    this.isRecommended = false,
  });

  @override
  String toString() {
    return 'WeekOption(weekNumber: $weekNumber, displayText: $displayText, isRecommended: $isRecommended)';
  }
}

/// معلومات حالة الأسبوع المفصلة
class WeekStatusInfo {
  final WeekInfo weekInfo;
  final String? warningMessage;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;

  WeekStatusInfo({
    required this.weekInfo,
    this.warningMessage,
    required this.canCreate,
    required this.canEdit,
    required this.canDelete,
  });

  @override
  String toString() {
    return 'WeekStatusInfo(weekNumber: ${weekInfo.weekNumber}, '
        'canCreate: $canCreate, canEdit: $canEdit, canDelete: $canDelete, '
        'warning: $warningMessage)';
  }
}
